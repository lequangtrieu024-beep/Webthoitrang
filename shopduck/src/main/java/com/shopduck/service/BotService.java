package com.shopduck.service;

import com.google.gson.Gson;
import com.google.gson.JsonArray;
import com.google.gson.JsonElement;
import com.google.gson.JsonObject;
import com.google.gson.JsonParser;
import com.shopduck.dao.CustomerMessageDAO;
import com.shopduck.model.CustomerMessage;
import jakarta.servlet.http.HttpServletRequest;

import java.io.BufferedReader;
import java.io.InputStreamReader;
import java.io.OutputStream;
import java.net.HttpURLConnection;
import java.net.URL;
import java.nio.charset.StandardCharsets;
import java.sql.Timestamp;
import java.util.ArrayList;
import java.util.List;

public class BotService {

    private final CustomerMessageDAO messageDAO = new CustomerMessageDAO();
    private final com.shopduck.dao.ProductDAO productDAO = new com.shopduck.dao.ProductDAO();
    private final com.shopduck.dao.OrderDAO orderDAO = new com.shopduck.dao.OrderDAO();
    private final com.shopduck.dao.OrderDetailDAO orderDetailDAO = new com.shopduck.dao.OrderDetailDAO();
    private final Gson gson = new Gson();

    private static final String OPENAI_URL = "https://api.openai.com/v1/responses";
    private static final int TIMEOUT_MS = 20000;
    private static final int CONTEXT_LIMIT = 8;
    private static final long HUMAN_TAKEOVER_MS = 10 * 60 * 1000L;

    private static final String INSTRUCTION = "Ban la tro ly ShopDuck - thuong hieu thoi trang nam hien dai tai TP.HCM. "
            + "Tra loi TIENG VIET co dau, than thien, chuyen nghiep, day du thong tin (kem link phu hop). "
            + "Thong tin ShopDuck: "
            + "- Dia chi: 123 Nguyen Trai, Q.1, TP.HCM. Hotline 24/7: 0123 456 789. Email: support@shopduck.com. "
            + "- Gio mo cua: T2-T7 8h-21h, CN 9h-18h. "
            + "- Chinh sach ship: Freeship toan quoc tu 50.000d (duoi 50k phi 15k). Giao HN/HCM 1-2 ngay, tinh 2-5 ngay. Duoc kiem tra hang (dong kiem) truoc khi thanh toan. "
            + "- Chinh sach doi tra: Doi tra 15 ngay tan tay mien phi (nguyen tag, chua giat/su dung). Hoan tien qua Vi ShopDuck hoac STK. "
            + "- Thanh toan: COD, Chuyen khoan VietQR MB Bank tu dong, Vi MoMo/ZaloPay/VNPAY, Vi ShopDuck. "
            + "- Bo suu tap moi: The Next Look. San pham: Ao thun, so mi, polo, khoac, quan jean, quan au, short, dep, giay, phu kien. "
            + "- Tu van size: form vua nguoi, huong dan theo chieu cao can nang, doi size 15 ngay.";

    public CustomerMessage replyToCustomerMessage(CustomerMessage customerMsg, HttpServletRequest request) {
        if (customerMsg == null || customerMsg.getMessage() == null) return null;
        String text = customerMsg.getMessage().trim();
        if (text.isEmpty()) return null;
        String convId = customerMsg.getConversationId();
        if (convId == null || convId.isBlank()) return null;
        try {
            List<CustomerMessage> history = loadRecent(convId, CONTEXT_LIMIT);
            if (isHumanTakeover(history)) return null;
            String normalizedText = normalizeUserText(text);
            String reply;
            if (isHandoverRequest(normalizedText)) {
                reply = "Dạ, em đã chuyển yêu cầu gặp nhân viên cho Shop rồi ạ. "
                        + "Nhân viên sẽ phản hồi sớm nhất. Trong lúc chờ, anh/chị cứ nhắn thêm giúp em nhé!";
            } else {
                // 1. Tra DB that truoc (don hang / ma giam gia / size / tim & tu van san pham) - khong phu thuoc OpenAI
                reply = lookupShopData(normalizedText, customerMsg);
                // 2. Con lai moi hoi OpenAI
                if (reply == null || reply.isBlank()) reply = fetchOpenAIReply(normalizedText, customerMsg, history);
                // 3. Cuoi cung moi fallback theo chu de
                if (reply == null || reply.isBlank()) reply = fallbackReply(normalizedText, customerMsg);
            }
            reply = reply.trim();
            if (reply.isEmpty()) return null;
            if (reply.length() > 1200) reply = reply.substring(0, 1200);
            CustomerMessage bot = new CustomerMessage();
            bot.setConversationId(convId);
            bot.setCustomerId(customerMsg.getCustomerId());
            String cName = (customerMsg.getCustomerName() != null && !customerMsg.getCustomerName().isBlank())
                    ? customerMsg.getCustomerName()
                    : "Khách hàng";
            bot.setCustomerName(cName);
            bot.setCustomerEmail(customerMsg.getCustomerEmail());
            bot.setCustomerPhone(customerMsg.getCustomerPhone());
            bot.setSenderType("bot");
            bot.setMessage(reply);
            bot.setStatus("read");
            bot.setCreatedAt(new Timestamp(System.currentTimeMillis()));
            if (!messageDAO.addMessage(bot)) return null;
            return bot;
        } catch (Exception e) {
            e.printStackTrace();
            return null;
        }
    }

    // ========================================================
    // CHUẨN HÓA TỪ VIẾT TẮT VÀ NGÔN NGỮ CHAT MUA SẮM TIẾNG VIỆT
    // ========================================================
    private String normalizeUserText(String input) {
        if (input == null || input.isBlank()) return "";
        String s = input.trim();

        // 1. Chuẩn hóa khoảng trắng
        s = s.replaceAll("\\s+", " ");

        // 2. Chuẩn hóa số kèm đơn vị tiền: "200 k" -> "200k", "1 tr" -> "1tr"
        s = s.replaceAll("(?i)(\\d+)\\s*(k|nghin|ngan|tr|trieu)\\b", "$1$2");

        // 3. Chuẩn hóa dấu so sánh giá: "<= 200k", "< 200k", ">= 300k", "> 300k"
        s = s.replaceAll("(?i)(<=|<)\\s*(\\d+)", "dưới $2");
        s = s.replaceAll("(?i)(>=|>)\\s*(\\d+)", "trên $2");

        // 4. Viết tắt sản phẩm: "sp", "s/p" -> "sản phẩm" (không đụng tới SP001)
        s = s.replaceAll("(?i)\\b(s/p|sp)\\b", "sản phẩm");

        // 5. Viết tắt trang phục phổ biến:
        s = s.replaceAll("(?i)\\ba thun\\b", "áo thun");
        s = s.replaceAll("(?i)\\ba polo\\b", "áo polo");
        s = s.replaceAll("(?i)\\ba so mi\\b|\\ba somi\\b|\\ba smi\\b", "áo sơ mi");
        s = s.replaceAll("(?i)\\ba khoac\\b|\\ba gio\\b|\\ba du\\b", "áo khoác");
        s = s.replaceAll("(?i)\\bq jean\\b|\\bq bo\\b", "quần jean");
        s = s.replaceAll("(?i)\\bq tay\\b|\\bq au\\b|\\bq kaki\\b", "quần tây");
        s = s.replaceAll("(?i)\\bq short\\b|\\bq dui\\b|\\bq sooc\\b", "quần short");

        // Đứng trước từ chỉ mức giá hoặc kiểu dáng: "a dưới 200k", "q trên 300k"
        s = s.replaceAll("(?i)\\ba\\s+(?=duoi|tren|tam|khoang|<|>|re|dep|moi)", "áo ");
        s = s.replaceAll("(?i)\\bq\\s+(?=duoi|tren|tam|khoang|<|>|re|dep|moi)", "quần ");

        // 6. Size: "sz" -> "size"
        s = s.replaceAll("(?i)\\bsz\\b", "size");

        // 7. Giá / bao nhiêu: "bn", "bnhieu", "bnh", "bao nhiu", "bn tien" -> "bao nhiêu"
        s = s.replaceAll("(?i)\\b(bnhieu|bnh|bn|bao nhiu)\\b", "bao nhiêu");

        // 8. Được: "dc", "đc" -> "được"
        s = s.replaceAll("(?i)\\b(dc|đc)\\b", "được");

        // 9. Không: "ko", "k0", "kh", "hok", "hong", "hông", "hem"
        s = s.replaceAll("(?i)\\b(ko|k0|kh|hok|hong|hông|hem)\\b", "không");
        // Riêng ký tự "k" độc lập (không đứng sau số để tránh 200k):
        s = s.replaceAll("(?i)(?<![0-9a-zA-Z])k(?![0-9a-zA-Z])", "không");

        // 10. Freeship: "fs", "free ship" -> "freeship"
        s = s.replaceAll("(?i)\\b(fs|free\\s*ship)\\b", "freeship");

        // 11. Chuyển khoản / số tài khoản: "ck", "stk"
        s = s.replaceAll("(?i)\\bck\\b", "chuyển khoản");
        s = s.replaceAll("(?i)\\bstk\\b", "số tài khoản");

        // 12. Với / mình: "vs", "mk", "mik"
        s = s.replaceAll("(?i)\\bvs\\b", "với");
        s = s.replaceAll("(?i)\\b(mk|mik)\\b", "mình");

        // 13. Đổi trả: "dt", "đt"
        if (s.toLowerCase().contains("doi") || s.toLowerCase().contains("tra")) {
            s = s.replaceAll("(?i)\\b(dt|đt)\\b", "đổi trả");
        }

        // 14. Đơn hàng: "dh", "đh" (nếu không phải DH123456)
        s = s.replaceAll("(?i)\\b(dh|đh)\\b(?![0-9])", "đơn hàng");

        // 15. Inbox: "ib", "inbox" -> "tư vấn"
        s = s.replaceAll("(?i)\\b(ib|inbox)\\b", "tư vấn");

        return s;
    }

    private List<CustomerMessage> loadRecent(String convId, int limit) {
        List<CustomerMessage> all = messageDAO.getMessagesByConversation(convId);
        if (all == null || all.isEmpty()) return new ArrayList<>();
        if (all.size() <= limit) return new ArrayList<>(all);
        return new ArrayList<>(all.subList(all.size() - limit, all.size()));
    }

    private boolean isHumanTakeover(List<CustomerMessage> history) {
        if (history == null || history.isEmpty()) return false;
        long now = System.currentTimeMillis();
        for (int i = history.size() - 1; i >= 0; i--) {
            CustomerMessage m = history.get(i);
            if ("admin".equalsIgnoreCase(m.getSenderType())) {
                if (m.getCreatedAt() != null && (now - m.getCreatedAt().getTime()) < HUMAN_TAKEOVER_MS) return true;
                return false;
            }
        }
        return false;
    }

    private boolean isHandoverRequest(String t) {
        String l = removeAccent(t.toLowerCase());
        return l.contains("gap nhan vien") || l.contains("nguoi that")
                || l.contains("gap admin") || l.contains("nhan vien that")
                || l.contains("tong dai") || l.contains("hotline") || l.contains("goi shop");
    }

    // Kiểm tra các câu hỏi về tra cứu / theo dõi đơn hàng
    private boolean isOrderInquiry(String l) {
        if (l == null) return false;
        String s = l.trim();
        if (s.contains("don hang") || s.contains("kiem tra don") || s.contains("tinh trang don")
                || s.contains("trang thai don") || s.contains("don cua toi") || s.contains("don cua em")
                || s.contains("don cua anh") || s.contains("don cua chi") || s.contains("don cua minh")
                || s.contains("don da dat") || s.contains("don toi dat") || s.contains("don minh dat")
                || s.contains("tra cuu don") || s.contains("check don") || s.contains("xem don")
                || s.contains("lich su don") || s.contains("lich su mua") || s.contains("theo doi don")
                || s.contains("hang cua toi") || s.contains("khi nao nhan duoc hang") || s.contains("don hang den dau")
                || s.contains("don toi mua") || s.contains("don mua cua toi")
                || s.contains("ma don") || s.contains("kiem tra ma") || s.contains("check ma")
                || s.contains("tra cuu ma") || s.contains("don so") || s.contains("ma dh")) {
            return true;
        }
        if (s.equals("kiem tra") || s.equals("tra cuu") || s.equals("don hang") || s.equals("check don") || s.equals("kiem tra hang")) {
            return true;
        }
        return false;
    }

    // Kiểm tra câu hỏi về hủy đơn hoặc đổi địa chỉ giao hàng
    private boolean isOrderModificationInquiry(String l) {
        if (l == null) return false;
        return l.contains("huy don") || l.contains("huy order") || l.contains("muon huy") || l.contains("lam sao huy")
                || l.contains("doi dia chi") || l.contains("sua dia chi") || l.contains("thay doi dia chi")
                || l.contains("doi sdt") || l.contains("sua sdt") || l.contains("doi so dien thoai")
                || l.contains("sua so dien thoai") || l.contains("thay doi thong tin");
    }

    // Kiểm tra câu hỏi về mã giảm giá / khuyến mãi
    private boolean isCouponInquiry(String l) {
        if (l == null) return false;
        return l.contains("ma giam") || l.contains("coupon") || l.contains("voucher")
                || l.contains("khuyen mai") || l.contains("sale") || l.contains("uu dai")
                || l.contains("ma nao");
    }

    // Kiểm tra câu hỏi về đổi trả & hoàn tiền
    private boolean isReturnPolicyInquiry(String l) {
        if (l == null) return false;
        if (l.contains("kiem tra hang") || l.contains("dong kiem") || l.contains("xem hang truoc")) {
            return false;
        }
        return l.contains("doi tra") || l.contains("tra hang") || l.contains("chinh sach doi")
                || l.contains("hoan tien") || l.contains("hang loi") || l.contains("doi size nhu the nao")
                || l.contains("doi hang") || l.contains("khong vua co doi duoc khong")
                || l.contains("dieu kien doi") || l.contains("doi trong bao lau")
                || (l.contains("doi") && l.contains("tra"));
    }

    // Kiểm tra câu hỏi về vận chuyển & phí ship
    private boolean isShippingPolicyInquiry(String l) {
        if (l == null) return false;
        return l.contains("phi ship") || l.contains("phi van chuyen") || l.contains("tien ship")
                || l.contains("freeship") || l.contains("mien phi van chuyen") || l.contains("bao lau nhan duoc")
                || l.contains("khi nao nhan duoc") || l.contains("giao hang mat bao lau") || l.contains("ship tinh")
                || l.contains("ship ha noi") || l.contains("ship hcm") || l.contains("kiem tra hang")
                || l.contains("dong kiem") || l.contains("xem hang truoc") || l.contains("don vi van chuyen")
                || (l.contains("giao hang") && !l.contains("dang giao hang"));
    }

    // Kiểm tra câu hỏi về thanh toán & ngân hàng & ví
    private boolean isPaymentPolicyInquiry(String l) {
        if (l == null) return false;
        return l.contains("phuong thuc thanh toan") || l.contains("hinh thuc thanh toan")
                || l.contains("chuyen khoan") || l.contains("vietqr") || l.contains("mb bank")
                || l.contains("momo") || l.contains("zalopay") || l.contains("vnpay")
                || l.contains("vi shopduck") || l.contains("nap tien vi") || l.contains("quet ma qr")
                || l.contains("co tra gop") || l.contains("thanh toan nhu the nao")
                || (l.contains("thanh toan") && !l.contains("tong thanh toan"));
    }

    // Kiểm tra câu hỏi về giới thiệu ShopDuck / giá trị cốt lõi / câu chuyện
    private boolean isAboutShopInquiry(String l) {
        if (l == null) return false;
        return l.contains("shopduck la gi") || l.contains("gioi thieu shop") || l.contains("gioi thieu ve shop")
                || l.contains("ve shopduck") || l.contains("cau chuyen") || l.contains("gia tri cot loi")
                || l.contains("thuong hieu") || l.contains("the next look") || l.contains("thong tin shop")
                || l.contains("shop ban gi") || l.contains("shop kinh doanh gi") || l.contains("tai sao nen mua");
    }

    // Kiểm tra câu hỏi về liên hệ / địa chỉ / hotline / giờ mở cửa
    private boolean isContactInquiry(String l) {
        if (l == null) return false;
        return l.contains("dia chi") || l.contains("shop o dau") || l.contains("cua hang o dau")
                || l.contains("dia chi cua shop") || l.contains("so dien thoai shop") || l.contains("sdt shop")
                || l.contains("hotline") || l.contains("email shop") || l.contains("gio mo cua")
                || l.contains("gio lam viec") || l.contains("thoi gian lam viec") || l.contains("may gio dong cua")
                || l.contains("facebook shop") || l.contains("thong tin lien he")
                || (l.contains("lien he") && !l.contains("da lien he"));
    }

    // Kiểm tra câu hỏi về hướng dẫn đặt hàng / tài khoản / giỏ hàng
    private boolean isShoppingGuideInquiry(String l) {
        if (l == null) return false;
        return l.contains("cach dat hang") || l.contains("huong dan dat hang") || l.contains("cach mua hang")
                || l.contains("huong dan mua hang") || l.contains("mua hang nhu the nao") || l.contains("them vao gio")
                || l.contains("dang ky tai khoan") || l.contains("tao tai khoan") || l.contains("quen mat khau")
                || l.contains("doi mat khau") || l.contains("dang nhap nhu the nao") || l.contains("dat hang nhu the nao")
                || l.contains("huong dan mua") || l.contains("cach mua") || l.contains("cach dat");
    }

    // Kiểm tra câu hỏi về chất liệu & giặt ủi, bảo quản
    private boolean isQualityAndCareInquiry(String l) {
        if (l == null) return false;
        return l.contains("chat lieu") || l.contains("vai gi") || l.contains("chat luong the nao")
                || l.contains("hang co tot khong") || l.contains("giat the nao") || l.contains("bao quan quan ao")
                || l.contains("co bi xu") || l.contains("co phai mau") || l.contains("vai kate")
                || l.contains("vai cotton") || l.contains("vai denim") || l.contains("huong dan giat");
    }

    // Kiểm tra câu hỏi về bảng size chung
    private boolean isSizeGuideInquiry(String l) {
        if (l == null) return false;
        if (l.contains("bang size") || l.contains("bang thong so") || l.contains("huong dan chon size")
                || l.contains("size the nao") || l.contains("cac size") || l.contains("tu van size")
                || l.contains("chon size") || l.contains("mac size gi") || l.contains("size gi")
                || l.contains("kich thuoc") || l.contains("thong so size") || l.contains("do size")
                || l.contains("cach chon size") || l.contains("cach do chan") || l.contains("size chuan")) {
            return true;
        }
        if (l.contains("size giay") || l.contains("size dep") || l.contains("size quan") || l.contains("size ao")
                || l.contains("chon size giay") || l.contains("di giay size") || l.contains("chieu dai chan")
                || l.contains("chan dai") || l.contains("do chan")) {
            return true;
        }
        if (l.contains("size") && (l.contains("kg") || l.contains("can") || l.contains("chieu cao") || l.contains("bao nhieu") || l.contains("bn") || l.contains("cho ai") || l.contains("vua khong") || l.contains("vua k") || l.contains("cm"))) {
            return true;
        }
        if (l.contains("size s") || l.contains("size m") || l.contains("size l") || l.contains("size xl") || l.contains("size xxl")
                || l.contains("size 28") || l.contains("size 29") || l.contains("size 30") || l.contains("size 31") || l.contains("size 32") || l.contains("size 33") || l.contains("size 34") || l.contains("size 35")
                || l.contains("size 38") || l.contains("size 39") || l.contains("size 40") || l.contains("size 41") || l.contains("size 42") || l.contains("size 43") || l.contains("size 44")) {
            return true;
        }
        return false;
    }

    // Kiểm tra chào hỏi hoặc cảm ơn
    private boolean isGreetingOrThanks(String l) {
        if (l == null) return false;
        return l.contains("xin chao") || l.contains("hello") || l.contains("hi shop") || l.equals("chao")
                || l.equals("hi") || l.equals("alo") || l.contains("cam on") || l.contains("thank")
                || l.contains("tuyet voi") || l.contains("tam biet") || l.contains("bye");
    }

    // Trích xuất số điện thoại nếu khách gửi kèm trong tin nhắn
    private String extractPhoneNumber(String t) {
        if (t == null) return null;
        java.util.regex.Matcher m = java.util.regex.Pattern.compile("\\b(0[35789]\\d{8})\\b").matcher(t.replaceAll("[\\s.-]", ""));
        if (m.find()) return m.group(1);
        java.util.regex.Matcher m2 = java.util.regex.Pattern.compile("\\b(0[35789]\\d{2}[\\s.-]?\\d{3}[\\s.-]?\\d{3})\\b").matcher(t);
        if (m2.find()) return m2.group(1).replaceAll("[\\s.-]", "");
        return null;
    }

    // Định dạng trạng thái đơn hàng sang tiếng Việt kèm emoji
    private String formatOrderStatusVi(String status) {
        if (status == null) return "Chờ xác nhận";
        return switch (status.toLowerCase()) {
            case "pending" -> "⏳ Chờ xác nhận";
            case "processing" -> "📦 Chờ lấy hàng / Shop đang đóng gói";
            case "shipping", "confirmed" -> "🚚 Chờ giao hàng";
            case "delivered", "completed", "done" -> "⭐ Đã giao / Đánh giá";
            case "cancelled", "canceled" -> "❌ Đã hủy";
            case "returning" -> "🔄 Chờ đơn hoàn về";
            case "returned" -> "🔄 Đã hoàn đơn thành công";
            default -> status;
        };
    }

    // Tra cứu danh sách đơn hàng của khách hàng (theo tài khoản hoặc SĐT hoặc mã đơn)
    private String replyCustomerOrders(CustomerMessage cm, String text) {
        try {
            String code = extractOrderCode(text);
            if (code != null) {
                return replyOrderStatus(code, cm);
            }

            String phone = extractPhoneNumber(text);
            if (phone != null) {
                String byPhone = replyOrdersByPhone(phone, cm);
                if (byPhone != null) return byPhone;
            }

            Integer customerId = cm != null ? cm.getCustomerId() : null;
            if (customerId != null && customerId > 0) {
                List<com.shopduck.model.Order> orders = orderDAO.getOrdersByCustomerId(customerId);
                String custName = (cm.getCustomerName() != null && !cm.getCustomerName().isBlank())
                        ? cm.getCustomerName() : "mình";

                if (orders == null || orders.isEmpty()) {
                    return "Dạ ShopDuck kiểm tra trên hệ thống thì tài khoản của **" + custName + "** hiện tại chưa có đơn hàng nào ạ. 😊\n\n"
                            + "Anh/chị có thể dạo xem các mẫu thời trang nam bán chạy tại [Sản phẩm](products) nhé! "
                            + "Nếu anh/chị từng đặt hàng với số điện thoại khác, vui lòng gửi số điện thoại hoặc mã đơn (VD: DH174907) để em tra cứu giúp mình ạ.";
                }

                StringBuilder sb = new StringBuilder();
                sb.append("Dạ ShopDuck kiểm tra tài khoản của **").append(custName).append("** thấy thông tin đơn hàng gần nhất như sau ạ:\n\n");

                int showCount = Math.min(orders.size(), 3);
                for (int i = 0; i < showCount; i++) {
                    com.shopduck.model.Order o = orders.get(i);
                    String stVi = formatOrderStatusVi(o.getStatus());
                    String total = o.getTotalAmount() != null
                            ? String.format("%,.0f", o.getTotalAmount()).replace(',', '.') + "đ"
                            : "0đ";
                    String payMethod = o.getPaymentMethod() != null ? " (" + o.getPaymentMethod() + ")" : "";
                    String dateStr = o.getCreatedAt() != null
                            ? new java.text.SimpleDateFormat("dd/MM/yyyy HH:mm").format(o.getCreatedAt())
                            : "";

                    sb.append("📦 **Đơn hàng #").append(o.getCode()).append("**");
                    if (!dateStr.isEmpty()) sb.append(" _(").append(dateStr).append(")_");
                    sb.append("\n");
                    sb.append("- Trạng thái: **").append(stVi).append("**\n");
                    sb.append("- Tổng thanh toán: **").append(total).append("**").append(payMethod).append("\n");

                    if (o.getOrderDetails() != null && !o.getOrderDetails().isEmpty()) {
                        sb.append("- Sản phẩm: ");
                        List<String> itemNames = new ArrayList<>();
                        for (com.shopduck.model.OrderDetail d : o.getOrderDetails()) {
                            String name = d.getProductName() != null ? d.getProductName() : "Sản phẩm";
                            itemNames.add(name + " x" + d.getQuantity());
                        }
                        sb.append(String.join(", ", itemNames)).append("\n");
                    }

                    if (o.getShippingAddress() != null && !o.getShippingAddress().isBlank()) {
                        sb.append("- Giao tới: ").append(o.getShippingAddress()).append("\n");
                    }
                    sb.append("\n");
                }

                sb.append("👉 Anh/chị có thể bấm xem chi tiết toàn bộ lịch sử đơn và trạng thái giao hàng tại: [Xem mục Đơn mua](my-orders)\n\n");

                com.shopduck.model.Order latest = orders.get(0);
                String st = latest.getStatus() != null ? latest.getStatus().toLowerCase() : "";
                if ("pending".equals(st)) {
                    sb.append("💡 Đơn hàng **").append(latest.getCode()).append("** đang chờ Shop duyệt đóng gói. Anh/chị có thể cập nhật địa chỉ hoặc hủy đơn trên trang Đơn mua nếu cần nhé!");
                } else if ("shipping".equals(st)) {
                    sb.append("🚚 Đơn hàng **").append(latest.getCode()).append("** đang trên đường giao tới anh/chị, dự kiến nhận hàng sau 1-3 ngày làm việc ạ!");
                } else if ("completed".equals(st)) {
                    sb.append("✨ Đơn hàng gần nhất đã giao thành công. ShopDuck hỗ trợ đổi size/mẫu trong vòng 15 ngày miễn phí nếu sản phẩm chưa vừa ý ạ!");
                } else {
                    sb.append("Nếu cần hỗ trợ thêm thông tin về đơn hàng, anh/chị cứ nhắn em nhé!");
                }

                return sb.toString();
            }

            // Khách vãng lai chưa đăng nhập
            return "Dạ để em kiểm tra đơn hàng giúp mình nhanh và chính xác nhất, anh/chị gửi giúp em **Mã đơn hàng** (VD: DH174907) hoặc **Số điện thoại** đã dùng khi đặt hàng nhé ạ! 📦\n\n"
                    + "Nếu anh/chị đã có tài khoản tại ShopDuck, có thể [Đăng nhập](login.jsp) và xem trực tiếp tất cả đơn hàng tại mục [Đơn mua của tôi](my-orders) ạ.";
        } catch (Exception e) {
            System.err.println("[Bot] replyCustomerOrders loi: " + e.getMessage());
            return "Dạ để em kiểm tra đơn cho mình, anh/chị gửi giúp em mã đơn hàng (VD: DH174907) hoặc SĐT đặt hàng nhé ạ!";
        }
    }

    // Tra cứu đơn hàng theo số điện thoại
    private String replyOrdersByPhone(String phone, CustomerMessage cm) {
        try {
            List<com.shopduck.model.Order> orders = orderDAO.getOrdersByPhone(phone);
            if (orders == null || orders.isEmpty()) {
                return "Dạ em kiểm tra theo số điện thoại *" + phone + "* thì chưa thấy đơn hàng nào tại ShopDuck ạ. "
                        + "Anh/chị kiểm tra lại số điện thoại hoặc gửi mã đơn hàng (VD: DH174907) để em tra cứu lại nhé!";
            }
            StringBuilder sb = new StringBuilder();
            sb.append("Dạ ShopDuck tìm thấy các đơn hàng theo SĐT *").append(phone).append("* như sau ạ:\n\n");
            int showCount = Math.min(orders.size(), 3);
            for (int i = 0; i < showCount; i++) {
                com.shopduck.model.Order o = orders.get(i);
                String stVi = formatOrderStatusVi(o.getStatus());
                String total = o.getTotalAmount() != null
                        ? String.format("%,.0f", o.getTotalAmount()).replace(',', '.') + "đ"
                        : "0đ";
                String dateStr = o.getCreatedAt() != null
                        ? new java.text.SimpleDateFormat("dd/MM/yyyy HH:mm").format(o.getCreatedAt())
                        : "";

                sb.append("📦 **Đơn hàng #").append(o.getCode()).append("**");
                if (!dateStr.isEmpty()) sb.append(" _(").append(dateStr).append(")_");
                sb.append("\n");
                sb.append("- Trạng thái: **").append(stVi).append("**\n");
                sb.append("- Tổng tiền: **").append(total).append("**\n");

                if (o.getOrderDetails() != null && !o.getOrderDetails().isEmpty()) {
                    sb.append("- Sản phẩm: ");
                    List<String> itemNames = new ArrayList<>();
                    for (com.shopduck.model.OrderDetail d : o.getOrderDetails()) {
                        String name = d.getProductName() != null ? d.getProductName() : "Sản phẩm";
                        itemNames.add(name + " x" + d.getQuantity());
                    }
                    sb.append(String.join(", ", itemNames)).append("\n");
                }
                sb.append("\n");
            }
            sb.append("👉 Anh/chị có thể đăng nhập tài khoản để theo dõi chi tiết và cập nhật đơn tại: [Xem mục Đơn mua](my-orders)");
            return sb.toString();
        } catch (Exception e) {
            return "Dạ em tra cứu theo SĐT " + phone + " đang gặp lỗi một chút, nhân viên sẽ kiểm tra lại ngay giúp mình nhé!";
        }
    }

    // 1. Phản hồi về Hủy đơn / Sửa thông tin giao hàng
    private String replyOrderModification() {
        return "Dạ về việc **Hủy đơn hoặc Thay đổi thông tin nhận hàng** tại ShopDuck:\n\n"
                + "1. **Khi đơn ở trạng thái ⏳ \"Đang chờ xác nhận\":**\n"
                + "- Anh/chị vào mục [Đơn mua của tôi](my-orders).\n"
                + "- Chọn đơn hàng cần thao tác, anh/chị có thể bấm **\"Hủy đơn hàng\"** trực tiếp, hoặc chọn **\"Chỉnh sửa thông tin nhận hàng\"** để đổi địa chỉ/SĐT nhận nhanh chóng.\n\n"
                + "2. **Khi đơn đã chuyển sang 🚚 \"Đang giao hàng\":**\n"
                + "- Đơn đã bàn giao cho shipper nên không thể chỉnh sửa trên web.\n"
                + "- Anh/chị vui lòng gọi ngay Hotline: **0123 456 789** (24/7) hoặc nhắn mã đơn tại đây để nhân viên hỗ trợ chuyển hướng giao hàng nhé!";
    }

    // 2. Phản hồi về Chính sách đổi trả & Hoàn tiền
    private String replyReturnPolicy() {
        return "Dạ ShopDuck áp dụng **Chính sách đổi trả 15 ngày tận tay** cực kỳ linh hoạt ạ: ✨\n\n"
                + "1. **Điều kiện đổi trả:**\n"
                + "- Trong vòng **15 ngày** kể từ khi nhận hàng thành công.\n"
                + "- Sản phẩm còn nguyên tag mác, chưa qua giặt ủi và chưa qua sử dụng.\n"
                + "- Hỗ trợ đổi size miễn phí nếu mặc không vừa, hoặc đổi mẫu khác nếu chưa ưng ý.\n"
                + "- Đổi mới 100% nếu có lỗi từ nhà sản xuất hoặc giao sai mẫu/size.\n\n"
                + "2. **Cách thức đổi trả:**\n"
                + "- Anh/chị vào mục [Đơn mua của tôi](my-orders) -> Chọn đơn hàng -> Bấm **\"Yêu cầu đổi/trả\"**.\n"
                + "- Hoặc nhắn trực tiếp mã đơn + ảnh sản phẩm tại khung chat này, nhân viên ShopDuck sẽ hỗ trợ thu hồi và đổi hàng tận nơi cho mình ạ.\n\n"
                + "3. **Hoàn tiền:**\n"
                + "- Hoàn tiền ngay vào **Ví ShopDuck** (sử dụng ngay) hoặc chuyển khoản ngân hàng trong 3 – 5 ngày làm việc.\n\n"
                + "👉 Chi tiết xem tại: [Chính sách đổi trả ShopDuck](policy?topic=returns)";
    }

    // 3. Phản hồi về Chính sách vận chuyển & Phí ship
    private String replyShippingPolicy() {
        return "Dạ thông tin về **Vận chuyển & Phí ship** tại ShopDuck như sau ạ: 🚚✨\n\n"
                + "1. **Chính sách Freeship:**\n"
                + "- **MIỄN PHÍ VẬN CHUYỂN TOÀN QUỐC** cho mọi đơn hàng từ **50.000₫** trở lên!\n"
                + "- Đơn dưới 50.000₫: Phí ship ưu đãi chỉ **15.000₫**.\n\n"
                + "2. **Thời gian giao hàng dự kiến:**\n"
                + "- Nội thành Hà Nội & TP. Hồ Chí Minh: **1 – 2 ngày** làm việc.\n"
                + "- Các tỉnh thành khác: **2 – 5 ngày** làm việc.\n"
                + "- Vùng sâu, vùng xa, hải đảo: **3 – 7 ngày**.\n\n"
                + "3. **Kiểm tra khi nhận hàng (Đồng kiểm):**\n"
                + "- Anh/chị được quyền **mở gói hàng kiểm tra trước khi thanh toán** (với đơn COD). Nếu sản phẩm không đúng mẫu hoặc bị lỗi, anh/chị có thể từ chối nhận ngay mà không mất bất kỳ chi phí nào ạ.\n\n"
                + "4. **Đối tác vận chuyển uy tín:** GHN, GHTK, Viettel Post kèm mã vận đơn theo dõi 24/7.\n\n"
                + "👉 Chi tiết xem tại: [Chính sách vận chuyển](policy?topic=shipping)";
    }

    // 4. Phản hồi về Phương thức thanh toán & MB Bank & Ví điện tử
    private String replyPaymentPolicy() {
        return "Dạ ShopDuck hỗ trợ **4 phương thức thanh toán** an toàn và tiện lợi: 💳✨\n\n"
                + "1. **Thanh toán tiền mặt khi nhận hàng (COD):**\n"
                + "- Nhận hàng tận tay, kiểm tra hàng thoải mái rồi mới thanh toán cho shipper.\n\n"
                + "2. **Chuyển khoản ngân hàng tự động (VietQR MB Bank):**\n"
                + "- Quét mã QR ngân hàng quân đội MB Bank trên trang thanh toán.\n"
                + "- Hệ thống tự động kiểm tra giao dịch và xác nhận đơn hàng thành công trong **5 - 30 giây**!\n\n"
                + "3. **Ví điện tử liên kết (MoMo / ZaloPay / VNPAY):**\n"
                + "- Thanh toán một chạm nhanh chóng qua ví điện tử liên kết an toàn.\n\n"
                + "4. **Số dư Ví ShopDuck:**\n"
                + "- Thanh toán trực tiếp bằng số dư ví, nhận hoàn tiền đổi trả tức thì và nhiều ưu đãi thành viên.\n\n"
                + "👉 Anh/chị có thể xem và nạp ví tại: [Ví của tôi](customer/wallet)";
    }

    // 5. Phản hồi về Giới thiệu ShopDuck / Giá trị cốt lõi / Bộ sưu tập
    private String replyAboutShop() {
        return "Dạ em xin giới thiệu về thương hiệu **ShopDuck** ạ: 🦆✨\n\n"
                + "**ShopDuck** là thương hiệu thời trang nam hiện đại, tập trung vào phong cách tối giản, trẻ trung và dễ phối đồ hằng ngày. Từng sản phẩm đều được chọn lọc kỹ về chất liệu, đường may và form dáng chỉn chu.\n\n"
                + "🌟 **3 Giá trị cốt lõi:**\n"
                + "1. **Chất lượng thật:** Kiểm định nghiêm ngặt từng đường kim mũi chỉ trước khi đến tay khách hàng.\n"
                + "2. **Giao nhanh:** Xử lý đơn trong vòng 24 giờ, giao hàng toàn quốc 63 tỉnh thành.\n"
                + "3. **Tận tâm:** CSKH 24/7, chính sách đổi trả 15 ngày miễn phí tận tay để khách hàng luôn an tâm.\n\n"
                + "📊 **ShopDuck tự hào đạt:**\n"
                + "- Hơn **10.000+** khách hàng hài lòng.\n"
                + "- Hơn **500+** mẫu thiết kế độc quyền.\n"
                + "- Bộ sưu tập mới nhất: **The Next Look** đã chính thức có mặt!\n\n"
                + "👉 Tìm hiểu thêm tại: [Trang Giới thiệu ShopDuck](about) | [Xem Bộ sưu tập](products)";
    }

    // 6. Phản hồi về Địa chỉ, Hotline, Giờ mở cửa, Liên hệ
    private String replyContactInfo() {
        return "Dạ thông tin liên hệ và cửa hàng **ShopDuck** đây ạ: 📍✨\n\n"
                + "- 🏢 **Địa chỉ cửa hàng:** 123 Nguyễn Trãi, Phường Bến Thành, Quận 1, TP. Hồ Chí Minh\n"
                + "- 📞 **Hotline hỗ trợ 24/7:** **0123 456 789**\n"
                + "- ✉️ **Email CSKH:** support@shopduck.com (phản hồi trong 24 giờ)\n"
                + "- ⏰ **Giờ mở cửa:**\n"
                + "  • Thứ 2 – Thứ 7: **8:00 – 21:00**\n"
                + "  • Chủ nhật: **9:00 – 18:00**\n"
                + "- 🌐 **Facebook:** ShopDuck - Thời trang nam hiện đại\n\n"
                + "👉 Anh/chị có thể gửi phản hồi tại: [Trang Liên hệ](contact) hoặc nhắn trực tiếp tại đây, em luôn sẵn sàng hỗ trợ ạ!";
    }

    // 7. Phản hồi về Hướng dẫn đặt hàng / Tài khoản / Giỏ hàng
    private String replyShoppingGuide() {
        return "Dạ quy trình mua sắm tại **ShopDuck** cực kỳ nhanh chóng và tiện lợi: 🛍️✨\n\n"
                + "1. **Chọn sản phẩm:** Khám phá các mẫu áo thun, sơ mi, quần jean, giày dép... tại mục [Sản phẩm](products).\n"
                + "2. **Chọn Size & Thêm vào giỏ:** Chọn size phù hợp (nhắn em chiều cao & cân nặng để em tư vấn nhé) rồi bấm **\"Thêm vào giỏ\"**.\n"
                + "3. **Vào Giỏ hàng:** Bấm biểu tượng 🛒 góc trên để vào [Giỏ hàng](cart), kiểm tra sản phẩm và áp dụng mã giảm giá.\n"
                + "4. **Thanh toán:** Bấm **\"Thanh toán\"**, điền địa chỉ nhận hàng, chọn hình thức thanh toán (COD / Chuyển khoản VietQR / Ví điện tử) và bấm **\"Đặt hàng\"**.\n\n"
                + "💡 *Mẹo nhỏ:* Anh/chị nên [Đăng ký tài khoản](register.jsp) để tích điểm thành viên, quản lý đơn hàng và nhận thông báo khuyến mãi sớm nhất ạ!";
    }

    // 8. Phản hồi về Chất liệu & Hướng dẫn giặt ủi, bảo quản
    private String replyQualityAndCare() {
        return "Dạ về **Chất liệu & Cách bảo quản** sản phẩm tại ShopDuck: 👕✨\n\n"
                + "1. **Chất liệu vải cao cấp:**\n"
                + "- **Áo thun & Polo:** 100% Cotton Compact hoặc CVC dệt mịn, thoáng mát, thấm hút mồ hôi tối đa và co giãn 4 chiều.\n"
                + "- **Áo sơ mi:** Vải Kate Silk / Bamboo sợi tre mềm mượt, chống nhăn tự nhiên, đứng form sang trọng.\n"
                + "- **Quần jean & Quần âu:** Vải Denim dệt sợi cao cấp không bai dão; vải Tuyết Mưa / Kaki co giãn nhẹ, giữ ly phẳng phiu.\n\n"
                + "2. **Hướng dẫn giặt & bảo quản:**\n"
                + "- Giặt ở nhiệt độ thường (dưới 30°C), lộn trái áo/quần khi giặt và khi phơi.\n"
                + "- Không dùng chất tẩy rửa clo mạnh, không ngâm lâu trong xà phòng.\n"
                + "- Phơi ở nơi thoáng gió, tránh ánh nắng mặt trời chiếu trực tiếp quá gắt để giữ màu sắc bền lâu.\n\n"
                + "ShopDuck cam kết sản phẩm y hình 100% và bảo hành đổi trả trong vòng 15 ngày ạ!";
    }

    // 9. Phản hồi về Bảng Size chuẩn
    private String replySizeGuide() {
        return "Dạ bảng size chuẩn form nam Việt Nam tại **ShopDuck** đây ạ: 📏✨\n\n"
                + "👕 **1. BẢNG SIZE ÁO NAM (Áo thun, Sơ mi, Polo, Áo khoác):**\n"
                + "• **Size S:** Chiều cao 1m55 – 1m64 | Cân nặng 45 – 54kg | Rộng vai ~42cm\n"
                + "• **Size M:** Chiều cao 1m65 – 1m72 | Cân nặng 55 – 65kg | Rộng vai ~44cm\n"
                + "• **Size L:** Chiều cao 1m70 – 1m78 | Cân nặng 66 – 75kg | Rộng vai ~46cm\n"
                + "• **Size XL:** Chiều cao 1m75 – 1m84 | Cân nặng 76 – 85kg | Rộng vai ~48cm\n"
                + "• **Size XXL:** Chiều cao 1m80 – 1m90 | Cân nặng 86 – 95kg | Rộng vai ~50cm\n\n"
                + "👖 **2. BẢNG SIZE QUẦN NAM (Jean, Tây, Kaki, Short):**\n"
                + "• **Size 28 – 29 (S):** Cân nặng 45 – 54kg | Vòng eo 70 – 74cm | Dài quần ~96cm\n"
                + "• **Size 30 – 31 (M):** Cân nặng 55 – 65kg | Vòng eo 75 – 79cm | Dài quần ~98cm\n"
                + "• **Size 32 – 33 (L):** Cân nặng 66 – 75kg | Vòng eo 80 – 85cm | Dài quần ~100cm\n"
                + "• **Size 34 – 35 (XL):** Cân nặng 76 – 85kg | Vòng eo 86 – 92cm | Dài quần ~103cm\n\n"
                + "👟 **3. BẢNG SIZE GIÀY / SNEAKER NAM (Chuẩn EU/VN):**\n"
                + "• **Size 38:** Chiều dài chân 23.5 – 24.0cm\n"
                + "• **Size 39:** Chiều dài chân 24.0 – 24.5cm\n"
                + "• **Size 40:** Chiều dài chân 24.5 – 25.0cm *(Bán chạy)*\n"
                + "• **Size 41:** Chiều dài chân 25.0 – 25.5cm *(Bán chạy)*\n"
                + "• **Size 42:** Chiều dài chân 25.5 – 26.0cm *(Bán chạy)*\n"
                + "• **Size 43:** Chiều dài chân 26.0 – 26.5cm\n"
                + "• **Size 44:** Chiều dài chân 26.5 – 27.5cm\n\n"
                + "💡 *Tư vấn size thông minh:* Anh/chị chỉ cần nhắn cho em **chiều cao + cân nặng** (VD: *\"1m72 65kg\"*) hoặc **chiều dài bàn chân** (VD: *\"chân 25.5cm\"*), em sẽ chốt size vừa in ngay ạ!\n"
                + "🛡️ Mua về mặc hoặc đi không vừa, ShopDuck hỗ trợ **đổi size miễn phí tận nhà trong 15 ngày** nhé! 😊";
    }

    // 10. Phản hồi Chào hỏi, Cảm ơn, Khen ngợi
    private String replyGreetingOrThanks(String l) {
        if (l.contains("cam on") || l.contains("thank") || l.contains("tuyet voi") || l.contains("tot qua")) {
            return "Dạ không có gì ạ! Rất vui được hỗ trợ anh/chị. Chúc anh/chị có trải nghiệm mua sắm thật ưng ý tại ShopDuck! Cần thêm thông tin gì anh/chị cứ nhắn em nhé! 🥰✨";
        }
        if (l.contains("tam biet") || l.contains("bye")) {
            return "Dạ chào tạm biệt anh/chị! Chúc anh/chị một ngày thật nhiều niềm vui. Hẹn gặp lại anh/chị tại ShopDuck nhé! 👋✨";
        }
        return "Dạ em chào anh/chị ạ! Em là trợ lý ảo của **ShopDuck** 🦆✨\n\n"
                + "Em có thể hỗ trợ anh/chị tất cả thông tin về:\n"
                + "📦 **Tra cứu đơn hàng** & Trạng thái giao hàng\n"
                + "👕 **Tìm kiếm & Gợi ý sản phẩm** (áo thun, sơ mi, polo, khoác, quần jean, âu, giày dép...)\n"
                + "🌴 **Gợi ý trang phục theo dịp** (đi du lịch, đi chơi, công sở, dự tiệc...)\n"
                + "📏 **Tư vấn chọn size chuẩn** theo chiều cao & cân nặng\n"
                + "🏷️ **Mã giảm giá** & Ưu đãi Freeship từ 50.000₫\n"
                + "🔄 **Chính sách đổi trả 15 ngày** & Bảo hành\n"
                + "📍 **Địa chỉ shop, Hotline, Giờ mở cửa** & Hỗ trợ kỹ thuật\n\n"
                + "Anh/chị đang quan tâm nội dung nào, nhắn em hỗ trợ ngay nhé! 😊";
    }

    // Tra dữ liệu thật của Shop: tất cả các câu hỏi liên quan đến ShopDuck
    private String lookupShopData(String text, CustomerMessage cm) {
        try {
            String t = text == null ? "" : normalizeUserText(text.trim());
            if (t.isEmpty()) return null;
            String code = extractOrderCode(t);
            String l = removeAccent(t.toLowerCase());

            // 1. Kiểm tra yêu cầu hủy đơn hoặc đổi địa chỉ giao hàng
            if (isOrderModificationInquiry(l)) {
                return replyOrderModification();
            }

            // 2. Tra cứu đơn hàng (nếu có mã đơn HOẶC khách hỏi về đơn hàng)
            if (code != null || isOrderInquiry(l)) {
                return replyCustomerOrders(cm, t);
            }

            // 2.1. Khách hỏi về sản phẩm cụ thể (có mã SP hoặc trong ngữ cảnh vừa xem SP và hỏi chi tiết)
            String spCode = extractProductCode(t);
            if (spCode == null && cm != null) {
                if (l.contains("mau") || l.contains("chat lieu") || l.contains("vai") || l.contains("form") || l.contains("size") || l.contains("phoi") || l.contains("mua") || l.contains("mau nay") || l.contains("ao nay") || l.contains("quan nay") || l.contains("cai nay") || l.contains("chiec nay") || l.contains("sp nay") || l.contains("mon nay")) {
                    spCode = findRecentProductCode(cm.getConversationId());
                }
            }
            if (spCode != null) {
                String byCode = replyProductByCode(spCode, l);
                if (byCode != null) return byCode;
            }

            // 3. Khách hỏi mã giảm giá / khuyến mãi -> tra DB thật
            if (isCouponInquiry(l)) {
                return replyCoupons();
            }

            // 4. Chính sách đổi trả & hoàn tiền
            if (isReturnPolicyInquiry(l)) {
                return replyReturnPolicy();
            }

            // 5. Chính sách vận chuyển & phí ship
            if (isShippingPolicyInquiry(l)) {
                return replyShippingPolicy();
            }

            // 6. Phương thức thanh toán & MB Bank & Ví điện tử
            if (isPaymentPolicyInquiry(l)) {
                return replyPaymentPolicy();
            }

            // 7. Địa chỉ, hotline, giờ mở cửa, liên hệ
            if (isContactInquiry(l)) {
                return replyContactInfo();
            }

            // 8. Giới thiệu ShopDuck / Giá trị cốt lõi / Thương hiệu
            if (isAboutShopInquiry(l)) {
                return replyAboutShop();
            }

            // 9. Hướng dẫn đặt hàng / Giỏ hàng / Tài khoản
            if (isShoppingGuideInquiry(l)) {
                return replyShoppingGuide();
            }

            // 10. Chất liệu & Hướng dẫn giặt ủi, bảo quản
            if (isQualityAndCareInquiry(l)) {
                return replyQualityAndCare();
            }

            // 11. Tư vấn phối đồ / Outfit Mix & Match
            if (isOutfitMatchingInquiry(l)) {
                return replyOutfitMatching(t, l);
            }

            // 12. Kiểm tra tư vấn size cụ thể khi khách gửi chiều cao/cân nặng
            String sizeAdvice = adviceSizeFromText(t);

            // 13. Kiểm tra tìm kiếm & tư vấn sản phẩm DB thật
            String productAdvice = replyProductAdvice(t, cm);

            // Nếu khách vừa gửi chiều cao/cân nặng vừa hỏi sản phẩm -> kết hợp cả 2!
            if (sizeAdvice != null && productAdvice != null) {
                return sizeAdvice + "\n\n" + productAdvice;
            }
            if (sizeAdvice != null) {
                return sizeAdvice;
            }

            // 13. Bảng size tổng quan (khi khách hỏi size nhưng chưa cung cấp số đo)
            if (isSizeGuideInquiry(l)) {
                return replySizeGuide();
            }

            if (productAdvice != null) {
                return productAdvice;
            }

            // 14. Chào hỏi, cảm ơn, khen ngợi
            if (isGreetingOrThanks(l)) {
                return replyGreetingOrThanks(l);
            }
        } catch (Exception e) {
            System.err.println("[Bot] lookup loi: " + e.getMessage());
        }
        return null;
    }

    // ========================================================
    // TỰ ĐỘNG TÌM KIẾM & TƯ VẤN SẢN PHẨM TỪ DATABASE THẬT
    // ========================================================
    private String extractProductCode(String t) {
        if (t == null) return null;
        java.util.regex.Matcher m = java.util.regex.Pattern.compile("(?i)#?\\b(SP\\d{2,})\\b").matcher(t);
        if (m.find()) return m.group(1).toUpperCase();
        return null;
    }

    // Tra cứu mã SP vừa thảo luận gần nhất trong phiên chat (bộ nhớ ngữ cảnh)
    private String findRecentProductCode(String convId) {
        if (convId == null || convId.isBlank()) return null;
        try {
            List<CustomerMessage> msgs = messageDAO.getMessagesByConversation(convId);
            if (msgs == null || msgs.isEmpty()) return null;
            for (int i = msgs.size() - 1; i >= 0; i--) {
                CustomerMessage m = msgs.get(i);
                if (m != null && m.getMessage() != null) {
                    java.util.regex.Matcher mat = java.util.regex.Pattern.compile("(?i)#?\\b(SP\\d{2,})\\b").matcher(m.getMessage());
                    if (mat.find()) {
                        return mat.group(1).toUpperCase();
                    }
                }
            }
        } catch (Exception ignored) {}
        return null;
    }

    // Lấy tóm tắt màu sắc thực tế từ bảng product_images
    private String getProductColorSummary(int productId, String categoryName) {
        try {
            List<com.shopduck.model.ProductImage> imgs = productDAO.getProductImages(productId);
            if (imgs != null && !imgs.isEmpty()) {
                java.util.LinkedHashSet<String> colors = new java.util.LinkedHashSet<>();
                for (com.shopduck.model.ProductImage img : imgs) {
                    if (img.getColorName() != null && !img.getColorName().isBlank() && !img.getColorName().equalsIgnoreCase("Mặc định")) {
                        colors.add(img.getColorName().trim());
                    }
                }
                if (!colors.isEmpty()) {
                    return String.join(", ", colors);
                }
            }
        } catch (Exception ignored) {}

        String cat = removeAccent((categoryName == null ? "" : categoryName).toLowerCase());
        if (cat.contains("ao")) return "Đen, Trắng, Xám tiêu, Xanh Navy";
        if (cat.contains("quan")) return "Đen tuyền, Xanh wash, Xanh đậm, Xám khói";
        if (cat.contains("giay") || cat.contains("dep")) return "Trắng phối xanh, Đen, Xám, Trắng xám";
        return "Đen, Trắng, Xám, Be";
    }

    // Tóm tắt chất liệu và cảm giác vải/da
    private String getProductMaterialSummary(com.shopduck.model.Product p) {
        String name = removeAccent((p.getName() == null ? "" : p.getName()).toLowerCase());
        String cat = removeAccent((p.getCategoryName() == null ? "" : p.getCategoryName()).toLowerCase());
        String desc = removeAccent((p.getDescription() == null ? "" : p.getDescription()).toLowerCase());
        String full = name + " " + cat + " " + desc;

        if (full.contains("so mi")) {
            return "Vải Kate Silk / Bamboo sợi tre tự nhiên cao cấp, bề mặt mềm mịn, chống nhăn tự nhiên (Easy Iron), thoáng mát và đứng cổ sang trọng.";
        }
        if (full.contains("polo")) {
            return "Cotton Pique dệt mắt chim cao cấp, co giãn 4 chiều, cổ áo bo dệt sợi dẻo dai không bai dão, thấm hút mồ hôi tối đa.";
        }
        if (full.contains("khoac") || full.contains("du")) {
            return "Vải dù gió 2 lớp tráng Poly chống thấm nước nhẹ, cản gió giữ nhiệt tốt, lót trong mềm mại thoáng khí, khóa kéo kim loại mượt mà.";
        }
        if (full.contains("cardigan") || full.contains("sweatshirt") || full.contains("hoodie") || full.contains("mlb")) {
            return "Chất nỉ cotton da cá cao cấp định lượng dày dặn, giữ ấm êm ái, bề mặt không xù lông và họa tiết in thêu sắc nét sắc sảo.";
        }
        if (full.contains("thun") || full.contains("phong") || full.contains("tee")) {
            return "100% Cotton Compact sợi dài cao cấp, co giãn 4 chiều, mềm mịn thoáng mát, không bai dão hay xù lông sau khi giặt.";
        }
        if (full.contains("jean") || full.contains("bo")) {
            return "Denim dệt sợi cotton 98% pha 2% spandex co giãn nhẹ, giữ form ôm dáng chuẩn, không phai màu khi giặt.";
        }
        if (full.contains("tay") || full.contains("au") || full.contains("kaki")) {
            return "Vải Tuyết Mưa / Kaki co giãn nhẹ êm ái, giữ nếp ly phẳng phiu suốt cả ngày, chống nhăn và chống bám bụi hiệu quả.";
        }
        if (full.contains("short") || full.contains("dui")) {
            return "Kaki cotton / Dù gió mỏng nhẹ, thoáng khí, siêu nhanh khô, dễ dàng vận động dạo phố hoặc đi biển.";
        }
        if (full.contains("giay") || full.contains("sneaker") || full.contains("dep")) {
            return "Đế cao su đúc nguyên khối chống trơn trượt, lót đệm êm chân Memory Foam giảm áp lực gót, bề mặt da/mesh thoáng khí.";
        }
        return "Chất liệu cao cấp chọn lọc kỹ lưỡng, đường may kép chắc chắn, thoáng mát và bền màu theo thời gian.";
    }

    // Tóm tắt form dáng
    private String getProductFormSummary(com.shopduck.model.Product p) {
        String full = removeAccent(((p.getName() == null ? "" : p.getName()) + " " + (p.getCategoryName() == null ? "" : p.getCategoryName())).toLowerCase());
        if (full.contains("so mi")) {
            return "Regular Fit chỉn chu, ôm vừa vặn ngực vai, suông nhẹ ở eo tôn dáng thanh lịch.";
        }
        if (full.contains("khoac") || full.contains("sweatshirt") || full.contains("cardigan")) {
            return "Form Regular thoải mái, dễ mặc layer khoác ngoài áo thun hay sơ mi bên trong.";
        }
        if (full.contains("polo") || full.contains("thun")) {
            return "Form nam vừa người tôn dáng, che khuyết điểm bụng hiệu quả, cử động tay vai thoải mái.";
        }
        if (full.contains("jean") || full.contains("tay") || full.contains("au")) {
            return "Form Slim-crop / Regular gọn gàng, độ dài chạm mắt cá chân hiện đại giúp 'hack' chiều cao.";
        }
        if (full.contains("giay")) {
            return "Form ôm chân gọn gàng, tôn dáng cổ chân và dễ xỏ.";
        }
        return "Form chuẩn nam Việt Nam, vừa vặn dễ mặc và tôn dáng.";
    }

    // Gợi ý phối đồ (Mix & Match)
    private String getProductMixMatchSummary(com.shopduck.model.Product p) {
        String full = removeAccent(((p.getName() == null ? "" : p.getName()) + " " + (p.getCategoryName() == null ? "" : p.getCategoryName())).toLowerCase());
        if (full.contains("so mi")) {
            return "Phối cùng **Quần tây âu** + Giày da/Loafer hoặc sơ vin với thắt lưng da -> Diện đi làm, gặp đối tác, dự tiệc toát lên vẻ lịch lãm.";
        }
        if (full.contains("polo")) {
            return "Phối cùng **Quần tây** đi làm hoặc **Quần short kaki** đi cafe cuối tuần -> Phong cách smart casual thanh lịch, đa năng.";
        }
        if (full.contains("khoac") || full.contains("cardigan") || full.contains("sweatshirt")) {
            return "Khoác ngoài **Áo thun basic trắng/đen** + Quần jean + Giày sneaker -> Set đồ trẻ trung, năng động và cản gió tốt.";
        }
        if (full.contains("thun")) {
            return "Phối cùng **Quần jean** hoặc **Quần short** + Sneaker dạo phố, du lịch cực kỳ trẻ trung và cuốn hút.";
        }
        if (full.contains("jean")) {
            return "Dễ dàng mix cùng mọi kiểu **Áo phông**, **Áo polo** hoặc **Áo khoác dù**; đi kèm sneaker cho diện mạo khỏe khoắn.";
        }
        if (full.contains("tay") || full.contains("au")) {
            return "Mix cùng **Áo sơ mi trơn** hoặc **Áo polo**; kết hợp giày tây hoặc sneaker trắng đơn giản đều rất đẹp.";
        }
        if (full.contains("giay") || full.contains("dep")) {
            return "Cân mọi set đồ từ quần jean, quần âu đến quần short; tạo điểm nhấn nổi bật cho tổng thể trang phục.";
        }
        return "Dễ phối đồ hằng ngày, kết hợp cùng áo thun, sơ mi, quần jean hoặc quần tây đều rất hài hòa.";
    }

    // Dịp sử dụng phù hợp
    private String getProductOccasionsSummary(com.shopduck.model.Product p) {
        String full = removeAccent(((p.getName() == null ? "" : p.getName()) + " " + (p.getCategoryName() == null ? "" : p.getCategoryName())).toLowerCase());
        if (full.contains("so mi") || full.contains("tay") || full.contains("au")) {
            return "Đi làm công sở, gặp gỡ khách hàng/đối tác, dự tiệc, sự kiện trang trọng.";
        }
        if (full.contains("khoac") || full.contains("du") || full.contains("cardigan")) {
            return "Đi đường cản gió che mưa nắng, du lịch vùng cao/biển, dạo phố buổi tối.";
        }
        if (full.contains("short")) {
            return "Dạo phố cuối tuần, du lịch biển, ở nhà, dã ngoại thoải mái.";
        }
        return "Đi làm, đi học, cafe cuối tuần, dạo phố cùng bạn bè, hẹn hò, du lịch.";
    }

    // Bảng size nhanh phù hợp cho sản phẩm
    private String getProductSizeGuideSummary(com.shopduck.model.Product p) {
        String sizeType = com.shopduck.controller.ProductDetailServlet.resolveSizeType(p);
        if ("pants".equals(sizeType)) {
            return "Size 28-29 (45-54kg) | Size 30-31 (55-65kg) | Size 32-33 (66-75kg) | Size 34-35 (76-85kg)";
        }
        if ("shoes".equals(sizeType)) {
            return "Size 39 (chân 24.5cm) | 40 (25cm) | 41 (25.5cm) | 42 (26cm) | 43 (26.5cm)";
        }
        return "Size S (45-54kg, 1m55-1m64) | Size M (55-65kg, 1m65-1m72) | Size L (66-75kg, 1m70-1m78) | Size XL (76-85kg, 1m75-1m85)";
    }

    // Phản hồi chi tiết chuyên sâu cho 1 sản phẩm cụ thể
    private String buildRichProductDetail(com.shopduck.model.Product p, String l) {
        String priceStr = String.format("%,.0f", p.getPrice()).replace(',', '.') + "đ";
        String colors = getProductColorSummary(p.getId(), p.getCategoryName());
        String material = getProductMaterialSummary(p);
        String form = getProductFormSummary(p);
        String mixMatch = getProductMixMatchSummary(p);
        String occasions = getProductOccasionsSummary(p);
        String sizeGuide = getProductSizeGuideSummary(p);

        String stockText = p.getStock() > 0 
                ? (p.getStock() <= 10 ? "🔥 Chỉ còn " + p.getStock() + " sp sẵn kho!" : "✅ Còn hàng (" + p.getStock() + " sp)")
                : "⏳ Tạm hết hàng (đang về thêm)";

        String displayName = (p.getName() != null && !p.getName().isBlank()) ? p.getName().trim() : "Sản phẩm";
        if (displayName.length() <= 5) {
            if (displayName.equalsIgnoreCase("Quần")) displayName = "Quần nam thời trang cao cấp";
            else if (displayName.equalsIgnoreCase("Áo")) displayName = "Áo nam thời trang cao cấp";
            else if (displayName.equalsIgnoreCase("Giày")) displayName = "Giày thời trang nam cao cấp";
            else if (p.getDescription() != null && !p.getDescription().isBlank() && p.getDescription().trim().length() > 5) {
                String d = p.getDescription().trim();
                displayName = d.contains(".") ? d.split("\\.")[0].trim() : d;
            }
        }

        StringBuilder sb = new StringBuilder();
        if (l != null && (l.contains("mau") && !l.contains("mau ma") && !l.contains("kieu mau"))) {
            sb.append("Dạ về **Màu sắc**, mẫu **").append(displayName).append("** (Mã: **").append(p.getCode()).append("**) hiện có sẵn các màu: **").append(colors).append("** ạ! 🎨✨\n\n");
            sb.append("Em gửi anh/chị thông tin chi tiết đầy đủ của sản phẩm bên dưới để mình dễ chọn nhé:\n\n");
        } else if (l != null && (l.contains("chat lieu") || l.contains("vai gi") || l.contains("vai co"))) {
            sb.append("Dạ về **Chất liệu**, mẫu **").append(displayName).append("** (Mã: **").append(p.getCode()).append("**) được may từ: **").append(material).append("** 🧵✨\n\n");
            sb.append("Em gửi anh/chị thông tin chi tiết đầy đủ của sản phẩm bên dưới để mình dễ tham khảo:\n\n");
        } else if (l != null && (l.contains("form") || l.contains("dang ao") || l.contains("dang quan"))) {
            sb.append("Dạ về **Form dáng**, mẫu **").append(displayName).append("** (Mã: **").append(p.getCode()).append("**) có form: **").append(form).append("** 👕✨\n\n");
            sb.append("Em gửi anh/chị thông tin chi tiết đầy đủ của sản phẩm bên dưới để mình dễ tham khảo:\n\n");
        } else if (l != null && (l.contains("phoi") || l.contains("mix") || l.contains("mac voi"))) {
            sb.append("Dạ về **Gợi ý phối đồ**, mẫu **").append(displayName).append("** (Mã: **").append(p.getCode()).append("**) phối đẹp nhất khi: **").append(mixMatch).append("** 💡✨\n\n");
            sb.append("Em gửi anh/chị thông tin chi tiết đầy đủ của sản phẩm bên dưới để mình dễ tham khảo:\n\n");
        } else {
            sb.append("Dạ thông tin tư vấn chi tiết về sản phẩm **").append(displayName).append("** (Mã: **").append(p.getCode()).append("**) tại ShopDuck đây ạ: ✨\n\n");
        }

        sb.append("🛍️ **").append(displayName).append("**\n");
        sb.append("- 💰 **Giá bán ưu đãi:** **").append(priceStr).append("** | Trạng thái: **").append(stockText).append("**\n");
        if (p.getCategoryName() != null && !p.getCategoryName().isBlank()) {
            sb.append("- 🏷️ **Danh mục:** ").append(p.getCategoryName()).append("\n");
        }
        sb.append("- 🎨 **Màu sắc có sẵn:** ").append(colors).append("\n");
        sb.append("- 🧵 **Chất liệu & Đặc tính:** ").append(material).append("\n");
        sb.append("- 👕 **Form dáng:** ").append(form).append("\n");
        sb.append("- 💡 **Gợi ý phối đồ (Mix & Match):** ").append(mixMatch).append("\n");
        sb.append("- 📍 **Dịp phù hợp:** ").append(occasions).append("\n");
        sb.append("- 📏 **Bảng size khuyến nghị:** ").append(sizeGuide).append("\n\n");

        if (p.getDescription() != null && !p.getDescription().isBlank() && p.getDescription().trim().length() > 5) {
            sb.append("📝 *Mô tả từ shop:* ").append(p.getDescription().trim()).append("\n\n");
        }

        sb.append("🛡️ **Chính sách an tâm mua sắm:**\n");
        sb.append("• 🚚 **Freeship toàn quốc** đơn từ 50.000₫\n");
        sb.append("• 📦 **Đồng kiểm:** Kiểm tra hàng thoải mái trước khi nhận\n");
        sb.append("• 🔄 **Đổi trả 15 ngày:** Đổi size hoặc đổi mẫu miễn phí tận tay nếu mặc không vừa\n\n");

        sb.append("👉 [Xem ảnh chi tiết & Chọn màu / Size tại đây](product-detail?id=").append(p.getId()).append(")\n\n");
        sb.append("💡 *Mẹo chọn size:* Anh/chị chỉ cần gửi cho em **chiều cao + cân nặng** (VD: \"1m70 65kg\"), em sẽ chốt size vừa vặn nhất cho mình ngay trong tích tắc ạ! 😊");
        return sb.toString();
    }

    // Thẻ hiển thị sản phẩm chi tiết trong danh sách gợi ý
    private String buildRichProductCard(com.shopduck.model.Product p) {
        String priceStr = String.format("%,.0f", p.getPrice()).replace(',', '.') + "đ";
        String displayName = (p.getName() != null && !p.getName().isBlank()) ? p.getName().trim() : "Sản phẩm";
        if (displayName.length() <= 5) {
            if (displayName.equalsIgnoreCase("Quần")) displayName = "Quần nam thời trang cao cấp";
            else if (displayName.equalsIgnoreCase("Áo")) displayName = "Áo nam thời trang cao cấp";
            else if (displayName.equalsIgnoreCase("Giày")) displayName = "Giày thời trang nam cao cấp";
            else if (p.getDescription() != null && !p.getDescription().isBlank()) {
                String shortDesc = p.getDescription().trim();
                if (shortDesc.contains(".") || shortDesc.contains(",")) {
                    shortDesc = shortDesc.split("[.,]")[0].trim();
                }
                if (shortDesc.length() >= 5) displayName = shortDesc;
            }
        }

        String colors = getProductColorSummary(p.getId(), p.getCategoryName());
        String material = getProductMaterialSummary(p);
        String form = getProductFormSummary(p);
        String mixMatch = getProductMixMatchSummary(p);

        String matShort = material.contains(".") ? material.split("\\.")[0] : material;
        if (matShort.length() > 80) matShort = matShort.substring(0, 80) + "...";

        StringBuilder sb = new StringBuilder();
        sb.append("🛍️ **").append(displayName).append("** (Mã: **").append(p.getCode()).append("**)\n");
        sb.append("- 💰 **Giá bán:** **").append(priceStr).append("**");
        if (p.getStock() > 0) {
            sb.append(" *(Còn ").append(p.getStock()).append(" sp)*");
        }
        sb.append("\n");
        sb.append("- 🎨 **Màu sắc:** ").append(colors).append("\n");
        sb.append("- 🧵 **Chất liệu:** ").append(matShort).append("\n");
        sb.append("- 👕 **Form dáng:** ").append(form).append("\n");
        sb.append("- 💡 **Gợi ý phối:** ").append(mixMatch).append("\n");
        sb.append("👉 [Xem ảnh chi tiết & Chọn size ").append(p.getCode()).append("](product-detail?id=").append(p.getId()).append(")\n\n");
        return sb.toString();
    }

    // Kiểm tra câu hỏi tư vấn phối đồ (Mix & Match)
    private boolean isOutfitMatchingInquiry(String l) {
        if (l == null) return false;
        return l.contains("phoi do") || l.contains("mix do") || l.contains("mix match") || l.contains("ket hop do")
                || l.contains("phoi voi") || l.contains("mac voi") || l.contains("set do") || l.contains("combo do")
                || l.contains("mac gi di") || l.contains("cach phoi") || l.contains("goi y outfit")
                || l.contains("phoi gi dep") || l.contains("mac sao cho dep");
    }

    // Tư vấn phối đồ hoàn chỉnh
    private String replyOutfitMatching(String t, String l) {
        StringBuilder sb = new StringBuilder();
        sb.append("Dạ ShopDuck gợi ý cho anh/chị **3 công thức phối đồ cực chuẩn và tôn dáng** đang là xu hướng được yêu thích nhất đây ạ: 👔👖✨\n\n");

        sb.append("🔥 **1. Phong cách Lịch Lãm Công Sở / Dự Tiệc (Smart Casual):**\n");
        sb.append("• **Áo:** Áo sơ mi Kate Silk hoặc Áo polo cổ dệt sợi dẻo dai\n");
        sb.append("• **Quần:** Quần tây âu / Quần kaki đứng ly màu Đen hoặc Xám\n");
        sb.append("• **Giày:** Giày tây da hoặc Sneaker trắng tối giản\n");
        sb.append("👉 *Điểm cộng:* Tôn chiều cao, toát lên vẻ ngoài đĩnh đạc, chuyên nghiệp và phong độ.\n\n");

        sb.append("🔥 **2. Phong cách Trẻ Trung Dạo Phố / Du Lịch (Casual Daily):**\n");
        sb.append("• **Áo:** Áo thun 100% Cotton Compact thoáng mát (hoặc khoác thêm Áo khoác dù)\n");
        sb.append("• **Quần:** Quần jean co giãn nhẹ hoặc Quần short kaki năng động\n");
        sb.append("• **Giày:** Sneaker New Balance / Adidas / Cole Haan\n");
        sb.append("👉 *Điểm cộng:* Thoải mái vận động cả ngày, thoáng khí, chụp hình sống ảo cực ăn ảnh!\n\n");

        sb.append("🔥 **3. Phong cách Streetwear Cá Tính / Hiện Đại:**\n");
        sb.append("• **Áo:** Áo MLB Cardigan hoặc Sweatshirt form rộng\n");
        sb.append("• **Quần:** Quần jean ống suông cá tính\n");
        sb.append("• **Giày:** Sneaker cổ thấp hoặc Dép quai thời trang\n");
        sb.append("👉 *Điểm cộng:* Nổi bật, cá tính, bắt trend và cực kỳ tự tin khi đi chơi, cafe hay hẹn hò.\n\n");

        sb.append("💡 Anh/chị có thể dạo xem các mẫu có sẵn tại [Danh mục Sản phẩm](products) hoặc gửi em **chiều cao & cân nặng**, em sẽ chọn size và mix set đồ đẹp nhất cho mình nhé! ✨");
        return sb.toString();
    }

    private String replyProductByCode(String code, String l) {
        try {
            com.shopduck.model.Product p = productDAO.getProductByCode(code);
            if (p != null) {
                return buildRichProductDetail(p, l);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return null;
    }

    private boolean isProductQueryIntent(String l) {
        if (l == null || l.isBlank()) return false;
        // KHÔNG BAO GIỜ coi các câu hỏi về chính sách, liên hệ, giới thiệu, đơn hàng là tìm sản phẩm!
        if (isOrderInquiry(l) || isOrderModificationInquiry(l) || isCouponInquiry(l) || isHandoverRequest(l)
                || isReturnPolicyInquiry(l) || isShippingPolicyInquiry(l) || isPaymentPolicyInquiry(l)
                || isContactInquiry(l) || isAboutShopInquiry(l) || isShoppingGuideInquiry(l)
                || isQualityAndCareInquiry(l) || isSizeGuideInquiry(l) || isGreetingOrThanks(l)
                || isOutfitMatchingInquiry(l)) {
            return false;
        }

        // 1. Khách hỏi theo giá tiền (dưới, trên, tầm, khoảng, từ...đến, rẻ, bao nhiêu tiền...):
        if (extractMaxPrice(l) != null || extractMinPrice(l) != null) {
            return true;
        }
        if (l.contains("gia re") || l.contains("re nhat") || l.contains("gia tot") || l.contains("gia hop ly")
                || l.contains("gia bao nhieu") || l.contains("bao nhieu tien") || l.contains("bn tien") || l.contains("co gi re")) {
            return true;
        }

        // 2. Các từ khóa tìm kiếm, tư vấn, gợi ý, xem, mua
        if (l.contains("tim ") || l.contains("tim kiem") || l.contains("kiem do") || l.contains("kiem ao") || l.contains("kiem quan") || l.contains("kiem mau") || l.contains("tra cuu san pham") || l.startsWith("tim")) return true;
        if (l.contains("tu van") || l.contains("goi y") || l.contains("de xuat") || l.contains("recommend") || l.contains("nen chon") || l.contains("nen mua")) return true;
        if (l.contains("san pham") || l.contains("mat hang") || l.contains("mau nao") || l.contains("cai nao") || l.contains("hang nao")) return true;
        if (l.contains("ban chay") || l.contains("noi bat") || l.contains("hot") || l.contains("mau moi") || l.contains("hang moi")) return true;
        if (l.contains("shop co ban gi") || l.contains("co ban gi") || l.contains("ban gi the") || l.contains("danh sach san pham")) return true;
        if (l.contains("xem san pham") || l.contains("xem ao") || l.contains("xem quan") || l.contains("xem do") || l.contains("xem hang") || l.equals("xem")) return true;
        if (l.contains("muon mua") || l.contains("can mua") || l.contains("mua ao") || l.contains("mua quan") || l.contains("mua do")) return true;

        // 3. Ngữ cảnh & dịp sử dụng (du lịch, đi chơi, đi biển, dã ngoại, công sở, đi làm, dự tiệc...)
        if (l.contains("du lich") || l.contains("di choi") || l.contains("di bien") || l.contains("da ngoai") || l.contains("di phuot")
                || l.contains("di lam") || l.contains("cong so") || l.contains("di tiec") || l.contains("hen ho") || l.contains("mua he") || l.contains("mua dong")) {
            return true;
        }

        // 4. Các từ khóa sản phẩm / trang phục / phụ kiện (áo, quần, đồ nam, dép, giày, sneaker...)
        if (l.matches(".*\\b(ao|quan|set do|do nam|do dep|do di choi|do di lam|dep|giay|sneaker|sandal|phu kien|that lung|vi da|non|mu)\\b.*")) {
            return true;
        }

        // 5. Câu hỏi ngắn: "có áo nào", "có quần nào", "có đồ nào", "có mẫu nào"
        if (l.contains("co ao") || l.contains("co quan") || l.contains("co mau") || l.contains("co do") || l.contains("co gi")) {
            return true;
        }

        return false;
    }

    private String formatPrice(Double price) {
        if (price == null) return "0đ";
        return String.format("%,.0f", price).replace(',', '.') + "đ";
    }

    private Double parsePriceValue(String numStr, String unitStr) {
        if (numStr == null || numStr.isBlank()) return null;
        try {
            double v = Double.parseDouble(numStr.replace(".", "").replace(",", "."));
            String u = unitStr == null ? "" : unitStr.trim().toLowerCase();
            if (u.contains("tr") || u.contains("trieu")) {
                return v * 1000000.0;
            } else if (u.contains("k") || u.contains("nghin") || u.contains("ngan") || u.contains("ng") || v < 1000) {
                return v * 1000.0;
            } else {
                return v;
            }
        } catch (Exception e) {
            return null;
        }
    }

    private Double extractMaxPrice(String l) {
        if (l == null) return null;

        // Nếu câu chứa "trở lên" hoặc "đổ lên" (VD: "200k tro len") mà không phải khoảng giá "từ X đến Y" thì không lấy max price:
        if ((l.contains("tro len") || l.contains("do len")) && !l.contains("den") && !l.contains("toi") && !l.contains("-")) {
            return null;
        }

        // 1. Khoảng giá: "từ 100k đến 300k", "100k - 300k", "tầm 100k tới 300k"
        java.util.regex.Matcher mRange = java.util.regex.Pattern.compile("(?:tu\\s*)?(\\d+[\\.,]?\\d*)\\s*(k|nghin|ngan|tr|trieu)?\\s*(?:den|toi|-|\\band\\b)\\s*(\\d+[\\.,]?\\d*)\\s*(k|nghin|ngan|tr|trieu)?").matcher(l);
        if (mRange.find()) {
            Double max = parsePriceValue(mRange.group(3), mRange.group(4) != null ? mRange.group(4) : mRange.group(2));
            if (max != null) return max;
        }

        // 2. Dạng "200k tro xuong", "200k do lai", "200k quay dau"
        java.util.regex.Matcher mBack = java.util.regex.Pattern.compile("(\\d+[\\.,]?\\d*)\\s*(k|nghin|ngan|tr|trieu)?\\s*(?:tro xuong|do lai|quay dau)").matcher(l);
        if (mBack.find()) {
            Double val = parsePriceValue(mBack.group(1), mBack.group(2));
            if (val != null) return val;
        }

        // 3. Dạng "dưới 200k", "< 200k", "<= 200k", "it hon 200k", "re hon 200k", "tam 200k", "khoang 200k"
        java.util.regex.Matcher m = java.util.regex.Pattern.compile("(?:duoi|it hon|re hon|thap hon|nho hon|tam|khoang|<|<=)\\s*(\\d+[\\.,]?\\d*)\\s*(k|nghin|ngan|tr|trieu)?").matcher(l);
        if (m.find()) {
            Double val = parsePriceValue(m.group(1), m.group(2));
            if (val != null) return val;
        }

        if (l.contains("gia re") || l.contains("re nhat")) {
            return 300000.0;
        }
        return null;
    }

    private Double extractMinPrice(String l) {
        if (l == null) return null;

        // Nếu câu chứa "trở xuống", "đổ lại", "quay đầu" mà không phải khoảng giá:
        if ((l.contains("tro xuong") || l.contains("do lai") || l.contains("quay dau")) && !l.contains("den") && !l.contains("toi") && !l.contains("-")) {
            return null;
        }

        // 1. Khoảng giá: "từ 100k đến 300k", "100k - 300k" -> min là 100k
        java.util.regex.Matcher mRange = java.util.regex.Pattern.compile("(?:tu\\s*)?(\\d+[\\.,]?\\d*)\\s*(k|nghin|ngan|tr|trieu)?\\s*(?:den|toi|-|\\band\\b)\\s*(\\d+[\\.,]?\\d*)\\s*(k|nghin|ngan|tr|trieu)?").matcher(l);
        if (mRange.find()) {
            Double min = parsePriceValue(mRange.group(1), mRange.group(2) != null ? mRange.group(2) : mRange.group(4));
            if (min != null) return min;
        }

        // 2. Dạng "200k tro len", "200k do len", "tu 200k tro len"
        java.util.regex.Matcher mUp = java.util.regex.Pattern.compile("(?:tu\\s*)?(\\d+[\\.,]?\\d*)\\s*(k|nghin|ngan|tr|trieu)?\\s*(?:tro len|do len)").matcher(l);
        if (mUp.find()) {
            Double val = parsePriceValue(mUp.group(1), mUp.group(2));
            if (val != null) return val;
        }

        // 3. Dạng "trên 200k", "> 200k", ">= 200k", "hon 200k", "nhieu hon 200k", "cao hon 200k", "lon hon 200k"
        java.util.regex.Matcher m = java.util.regex.Pattern.compile("(?:tren|hon|nhieu hon|cao hon|lon hon|>|>=)\\s*(\\d+[\\.,]?\\d*)\\s*(k|nghin|ngan|tr|trieu)?").matcher(l);
        if (m.find()) {
            Double val = parsePriceValue(m.group(1), m.group(2));
            if (val != null) return val;
        }

        return null;
    }

    private String extractProductKeyword(String l) {
        // Ngữ cảnh du lịch, dạo phố, đi biển, mùa hè
        if (l.contains("du lich") || l.contains("di choi") || l.contains("di bien") || l.contains("da ngoai") || l.contains("di phuot") || l.contains("mua he")) {
            if (l.contains("quan")) return "quần";
            if (l.contains("dep") || l.contains("sandal")) return "dép";
            if (l.contains("giay") || l.contains("sneaker")) return "giày";
            return "áo thun"; // Đi du lịch / đi chơi thì áo thun / polo thoáng mát là ưu tiên số 1
        }
        // Ngữ cảnh công sở, lịch sự, đi tiệc
        if (l.contains("cong so") || l.contains("di lam") || l.contains("di tiec") || l.contains("lich su") || l.contains("tiec")) {
            if (l.contains("quan")) return "quần tây";
            return "áo sơ mi";
        }

        if (l.contains("mlb") || l.contains("cardigan") || l.contains("sweatshirt") || l.contains("hoodie")) return "mlb";
        if (l.contains("ao thun") || l.contains("ao phong") || l.contains("t-shirt") || l.contains("tee")) return "áo thun";
        if (l.contains("ao so mi") || l.contains("so mi") || l.contains("somi")) return "áo sơ mi";
        if (l.contains("ao dai")) return "áo dài";
        if (l.contains("ao khoac") || l.contains("khoac") || l.contains("bomber") || l.contains("blazer") || l.contains("vest")) return "áo khoác";
        if (l.contains("ao polo") || l.contains("polo")) return "áo polo";
        if (l.contains("ao nu")) return "áo nữ";
        if (l.contains("ao nam")) return "áo nam";
        if (l.contains("quan jean") || l.contains("quan bo")) return "quần jean";
        if (l.contains("quan tay") || l.contains("quan au") || l.contains("quan kaki")) return "quần tây";
        if (l.contains("quan short") || l.contains("quan dui") || l.contains("sooc") || l.contains("lung")) return "quần short";
        if (l.contains("quan nam")) return "quần nam";
        if (l.matches(".*\\bquan\\b.*")) return "quần";
        if (l.matches(".*\\bao\\b.*")) return "áo";
        if (l.contains("sneaker") || l.contains("giay")) return "giày";
        if (l.contains("dep") || l.contains("sandal")) return "dép";
        if (l.contains("that lung") || l.contains("day nit")) return "thắt lưng";
        if (l.contains("vi da") || l.contains("bop")) return "ví";
        if (l.contains("non") || l.contains("mu")) return "nón";
        if (l.contains("phu kien")) return "phụ kiện";
        if (l.contains("basic")) return "basic";
        if (l.contains("tre trung")) return "trẻ trung";
        if (l.contains("lich lam")) return "lịch lãm";

        java.util.regex.Matcher m = java.util.regex.Pattern.compile("(?:tim kiem|tim|tu van|goi y|kiem do|kiem mau|muon mua|can mua)\\s+([^?,.!]+)").matcher(l);
        if (m.find()) {
            String kw = m.group(1).trim();
            kw = kw.replaceAll("(?:duoi|tam|khoang|<|<=|re hon|it hon|tren|hon|nhieu hon|cao hon|>|>=|tu)?\\s*\\d+\\s*(?:k|nghin|ngan|tr|trieu|d|vnd)?", "").trim();
            kw = kw.replaceAll("\\b(gia re|re nhat|gia tot|re|tien|tro len|tro xuong|do lai|quay dau)\\b", "").trim();
            kw = kw.replaceAll("\\b(san pham|mau|do|cho minh|giup minh|giup em|shop|voi|nhe|a|di|cai|chiec|vai|nhung|hang)\\b", "").trim();
            kw = kw.replaceAll("\\s+", " ").trim();
            if (kw.length() >= 2 && !kw.contains("don hang") && !kw.contains("kiem tra") && !kw.contains("tra cuu") && !kw.contains("tinh trang") && !kw.contains("ma giam") && !kw.matches("^(size|don hang|ma giam|ship|doi tra).*")) {
                return kw;
            }
        }
        return "";
    }

    private String replyProductAdvice(String text, CustomerMessage cm) {
        try {
            String t = text == null ? "" : text.trim();
            if (t.isEmpty()) return null;

            String spCode = extractProductCode(t);
            String l = removeAccent(t.toLowerCase());

            if (spCode == null && cm != null) {
                // Nếu khách hỏi về màu sắc, chất liệu, form dáng mà không nhắc lại mã SP nhưng trong hội thoại vừa xem sản phẩm nào đó:
                if (l.contains("mau") || l.contains("chat lieu") || l.contains("vai") || l.contains("form") || l.contains("size") || l.contains("phoi") || l.contains("mua")) {
                    spCode = findRecentProductCode(cm.getConversationId());
                }
            }

            if (spCode != null) {
                String byCode = replyProductByCode(spCode, l);
                if (byCode != null) return byCode;
            }

            if (!isProductQueryIntent(l)) {
                return null;
            }

            Double maxPrice = extractMaxPrice(l);
            Double minPrice = extractMinPrice(l);
            String keyword = extractProductKeyword(l);

            List<com.shopduck.model.Product> products = new ArrayList<>();
            boolean keywordPriceMiss = false;

            if (keyword != null && !keyword.isBlank()) {
                products = productDAO.searchProductsForBot(keyword, maxPrice, minPrice, null, 4);
                if (products.isEmpty() && keyword.contains(" ")) {
                    String firstWord = keyword.split("\\s+")[0];
                    products = productDAO.searchProductsForBot(firstWord, maxPrice, minPrice, null, 4);
                }
                // Nếu khách tìm kiếm loại sản phẩm cụ thể kèm khoảng giá nhưng không có hàng đúng khoảng giá đó:
                if (products.isEmpty() && (maxPrice != null || minPrice != null)) {
                    keywordPriceMiss = true;
                    // Lấy các sản phẩm cùng loại (keyword) đang có sẵn tại shop:
                    products = productDAO.searchProductsForBot(keyword, null, null, null, 4);
                }
            } else if (maxPrice != null || minPrice != null) {
                // Khách chỉ hỏi theo giá (VD: "sp duoi 200k", "tren 300k", "do < 150k"):
                products = productDAO.searchProductsForBot("", maxPrice, minPrice, null, 4);
            }

            if (products.isEmpty()) {
                // Nếu chưa tìm thấy thì lấy các sản phẩm đang bán để gợi ý cho khách
                products = productDAO.getSellableProducts(4);
            }

            // Nếu khách tìm kiếm đích danh 1 sản phẩm cụ thể (VD: "chi tiết áo khoác dù", "tư vấn áo mlb") và kết quả có 1 hoặc khách hỏi chi tiết:
            boolean isSpecificSingleRequest = (l.contains("chi tiet") || l.contains("tu van") || l.contains("xem ") || l.contains("gia bao nhieu") || l.contains("co tot khong")) && !products.isEmpty();
            if (isSpecificSingleRequest && products.size() <= 2) {
                return buildRichProductDetail(products.get(0), l);
            }

            boolean isTravelContext = l.contains("du lich") || l.contains("di choi") || l.contains("di bien") || l.contains("da ngoai") || l.contains("di phuot") || l.contains("mua he");
            boolean isWorkContext = l.contains("cong so") || l.contains("di lam") || l.contains("di tiec") || l.contains("lich su") || l.contains("tiec");

            StringBuilder sb = new StringBuilder();
            if (!products.isEmpty()) {
                if (keywordPriceMiss) {
                    sb.append("Dạ hiện tại ShopDuck tạm chưa có mẫu *").append(keyword).append("* ");
                    if (minPrice != null && maxPrice != null) {
                        sb.append("trong khoảng giá từ *").append(formatPrice(minPrice)).append("* đến *").append(formatPrice(maxPrice)).append("* ạ.\n");
                    } else if (minPrice != null) {
                        sb.append("ở mức giá từ *").append(formatPrice(minPrice)).append("* trở lên ạ.\n");
                    } else if (maxPrice != null) {
                        sb.append("ở mức giá dưới *").append(formatPrice(maxPrice)).append("* ạ.\n");
                    }
                    sb.append("Tuy nhiên Shop đang có sẵn mẫu *").append(keyword).append("* với mức giá cực tốt dưới đây, anh/chị tham khảo nhé: ✨\n\n");
                } else if (isTravelContext) {
                    sb.append("Dạ đi du lịch, dạo phố thì các mẫu **áo thun thoáng mát, co giãn tốt** hoặc **phong cách trẻ trung** tại ShopDuck là lựa chọn tuyệt vời nhất để anh/chị thoải mái di chuyển và chụp ảnh cực đẹp ạ! 🌴✨\n\n");
                    sb.append("ShopDuck gợi ý các mẫu cực hot cho chuyến đi của mình đây ạ:\n\n");
                } else if (isWorkContext) {
                    sb.append("Dạ để đi làm, công sở hoặc dự tiệc cần vẻ ngoài chỉn chu, lịch lãm thì ShopDuck gợi ý các mẫu **áo sơ mi, áo polo, quần âu** chuẩn form cho mình đây ạ: 👔✨\n\n");
                } else if (minPrice != null && maxPrice != null) {
                    sb.append("Dạ các mẫu ").append(keyword != null && !keyword.isBlank() ? "*" + keyword + "* " : "thời trang nam ")
                      .append("trong khoảng giá từ *").append(formatPrice(minPrice)).append("* đến *").append(formatPrice(maxPrice)).append("* tại ShopDuck đây ạ:\n\n");
                } else if (minPrice != null) {
                    sb.append("Dạ các mẫu ").append(keyword != null && !keyword.isBlank() ? "*" + keyword + "* " : "thời trang nam ")
                      .append("giá từ *").append(formatPrice(minPrice)).append("* trở lên tại ShopDuck đây ạ:\n\n");
                } else if (maxPrice != null) {
                    sb.append("Dạ các mẫu ").append(keyword != null && !keyword.isBlank() ? "*" + keyword + "* " : "thời trang nam ")
                      .append("giá tốt dưới *").append(formatPrice(maxPrice)).append("* tại ShopDuck đây ạ:\n\n");
                } else if (keyword != null && !keyword.isBlank()) {
                    sb.append("Dạ ShopDuck tìm thấy các mẫu *").append(keyword).append("* phù hợp cho mình đây ạ:\n\n");
                } else {
                    sb.append("Dạ ShopDuck xin gợi ý các mẫu thời trang nam nổi bật và bán chạy nhất tại Shop ạ:\n\n");
                }

                for (com.shopduck.model.Product p : products) {
                    sb.append(buildRichProductCard(p));
                }

                sb.append("🛡️ **Ưu đãi & Chính sách an tâm 100%:**\n");
                sb.append("• 🚚 **Freeship toàn quốc** cho đơn từ 50.000₫\n");
                sb.append("• 📦 **Đồng kiểm:** Kiểm tra hàng thoải mái trước khi nhận\n");
                sb.append("• 🔄 **Đổi trả 15 ngày:** Đổi size và đổi mẫu tận nơi miễn phí nếu không vừa\n\n");
                sb.append("💡 *Tư vấn size:* Anh/chị ưng mẫu nào, chỉ cần nhắn cho em **chiều cao + cân nặng** (VD: \"1m70 65kg\"), em sẽ chốt size vừa vặn chuẩn đẹp cho mình ngay nhé! 😊");
                return sb.toString();
            } else {
                List<com.shopduck.model.Product> featured = productDAO.getSellableProducts(3);
                if (minPrice != null && maxPrice != null) {
                    sb.append("Dạ hiện tại phân khúc từ *").append(formatPrice(minPrice)).append("* đến *").append(formatPrice(maxPrice)).append("* ShopDuck đang tạm chưa có mẫu sẵn kho ạ.\n");
                } else if (minPrice != null) {
                    sb.append("Dạ hiện tại phân khúc trên *").append(formatPrice(minPrice)).append("* ShopDuck đang tạm chưa có mẫu sẵn kho ạ.\n");
                } else if (maxPrice != null) {
                    sb.append("Dạ hiện tại phân khúc dưới *").append(formatPrice(maxPrice)).append("* ShopDuck đang tạm chưa có mẫu sẵn kho ạ.\n");
                } else if (keyword != null && !keyword.isBlank()) {
                    sb.append("Dạ hiện tại mẫu *").append(keyword).append("* ShopDuck đang tạm chưa có hoặc tạm hết hàng ạ.\n");
                } else {
                    sb.append("Dạ ShopDuck gửi anh/chị tham khảo các mẫu thời trang nam nổi bật đang có sẵn ạ:\n\n");
                }
                sb.append("Tuy nhiên Shop đang có các mẫu thời trang nam rất được yêu thích dưới đây, anh/chị tham khảo thử nhé:\n\n");

                for (com.shopduck.model.Product p : featured) {
                    sb.append(buildRichProductCard(p));
                }
                sb.append("Anh/chị cần em hỗ trợ tìm kiếm mẫu nào khác hoặc báo em chiều cao/cân nặng để em gợi ý chuẩn nhất nhé!");
                return sb.toString();
            }
        } catch (Exception e) {
            System.err.println("[Bot] loi replyProductAdvice: " + e.getMessage());
        }
        return null;
    }

    private String extractOrderCode(String t) {
        java.util.regex.Matcher m = java.util.regex.Pattern.compile("(?i)#?\\b(DH\\d{2,})\\b").matcher(t);
        if (m.find()) return m.group(1).toUpperCase();
        java.util.regex.Matcher m2 = java.util.regex.Pattern.compile("(?i)#?\\b(OD-?\\d+\\b|HD\\d{2,}\\b)").matcher(t);
        if (m2.find()) return m2.group(1).toUpperCase();
        return null;
    }

    private String replyOrderStatus(String code, CustomerMessage cm) {
        try {
            com.shopduck.model.Order o = orderDAO.getOrderByCode(code);
            if (o == null) {
                return "Dạ em kiểm tra mã đơn *" + code + "* thì chưa thấy trên hệ thống của ShopDuck ạ. "
                        + "Anh/chị kiểm tra lại mã giúp em (VD: DH174907) hoặc gửi Số điện thoại đặt hàng để em tra cứu nhé!";
            }
            if (cm.getCustomerId() != null && o.getCustomerId() != cm.getCustomerId() && o.getCustomerId() > 0) {
                return "Dạ đơn hàng *" + code + "* có trong hệ thống nhưng thuộc một tài khoản khác. "
                        + "Anh/chị vui lòng đăng nhập đúng tài khoản đặt hàng, hoặc gửi số điện thoại nhận hàng để nhân viên hỗ trợ xác minh nhé!";
            }

            // Nạp chi tiết sản phẩm nếu chưa có
            List<com.shopduck.model.OrderDetail> details = o.getOrderDetails();
            if (details == null || details.isEmpty()) {
                details = orderDetailDAO.getByOrderId(o.getId());
                o.setOrderDetails(details);
            }

            String stVi = formatOrderStatusVi(o.getStatus());
            String total = o.getTotalAmount() != null
                    ? String.format("%,.0f", o.getTotalAmount()).replace(',', '.') + "đ"
                    : "0đ";
            String payMethod = o.getPaymentMethod() != null ? " (" + o.getPaymentMethod() + ")" : "";
            String dateStr = o.getCreatedAt() != null
                    ? new java.text.SimpleDateFormat("dd/MM/yyyy HH:mm").format(o.getCreatedAt())
                    : "";

            StringBuilder sb = new StringBuilder();
            sb.append("Dạ thông tin tra cứu đơn hàng *").append(o.getCode()).append("* tại ShopDuck đây ạ:\n\n");
            sb.append("📦 **Đơn hàng #").append(o.getCode()).append("**");
            if (!dateStr.isEmpty()) sb.append(" _(").append(dateStr).append(")_");
            sb.append("\n");
            sb.append("- Trạng thái: **").append(stVi).append("**\n");
            sb.append("- Tổng thanh toán: **").append(total).append("**").append(payMethod).append("\n");

            if (details != null && !details.isEmpty()) {
                sb.append("- Sản phẩm: ");
                List<String> itemNames = new ArrayList<>();
                for (com.shopduck.model.OrderDetail d : details) {
                    String name = d.getProductName() != null ? d.getProductName() : "Sản phẩm";
                    itemNames.add(name + " x" + d.getQuantity());
                }
                sb.append(String.join(", ", itemNames)).append("\n");
            }

            if (o.getShippingAddress() != null && !o.getShippingAddress().isBlank()) {
                sb.append("- Địa chỉ nhận: ").append(o.getShippingAddress()).append("\n");
            }
            sb.append("\n👉 [Xem chi tiết tại Đơn mua](my-orders)\n\n");

            String st = o.getStatus() != null ? o.getStatus().toLowerCase() : "";
            if ("pending".equals(st)) {
                sb.append("💡 Đơn hàng đang được bộ phận kho chuẩn bị đóng gói. Anh/chị có thể cập nhật thông tin giao hàng hoặc hủy đơn trên trang Đơn mua nếu cần nhé!");
            } else if ("shipping".equals(st)) {
                sb.append("🚚 Đơn hàng đang được shipper vận chuyển đến anh/chị, dự kiến nhận hàng trong 1-3 ngày làm việc ạ.");
            } else if ("completed".equals(st)) {
                sb.append("✨ Đơn hàng đã giao thành công! Nếu cần đổi size hoặc mẫu khác trong vòng 15 ngày, anh/chị cứ nhắn em hỗ trợ nhé!");
            } else {
                sb.append("Nếu cần thay đổi địa chỉ hoặc hỗ trợ thêm về đơn này, anh/chị nhắn em ngay nhé!");
            }

            return sb.toString();
        } catch (Exception e) {
            return "Dạ hiện tại hệ thống tra cứu đơn đang bận một chút, anh/chị đợi em ít phút hoặc để lại SĐT để nhân viên Shop hỗ trợ ngay nhé!";
        }
    }

    private String replyCoupons() {
        try {
            com.shopduck.dao.CouponDAO dao = new com.shopduck.dao.CouponDAO();
            java.util.List<com.shopduck.model.Coupon> list = dao.getActiveAvailable();
            if (list == null || list.isEmpty())
                return "Da hien Shop tam het ma giam gia con hieu luc a. Anh/chi theo doi muc Khuyen mai giup em, co ma moi em bao ngay nhe!";
            StringBuilder sb = new StringBuilder("Da ma giam gia con hieu luc cua Shop hien tai:\n");
            int n = Math.min(4, list.size());
            for (int i = 0; i < n; i++) {
                com.shopduck.model.Coupon c = list.get(i);
                sb.append("- ").append(c.getCode()).append(": ").append(c.getTitle() == null ? "" : c.getTitle());
                if (c.getMinOrderAmount() > 0) sb.append(" (don tu ").append(String.format("%,.0f", c.getMinOrderAmount())).append("d)");
                sb.append("\n");
            }
            sb.append("Anh/chi nhap ma o buoc thanh toan giup em nhe. Can em goi y mau dang sale khong a?");
            return sb.toString();
        } catch (Exception e) {
            return "Da hien Shop co ma SHOPDUCK10 khi thanh toan (neu con hieu luc) a. Anh/chi nhap ma o buoc thanh toan giup em nhe!";
        }
    }


    private String apiKey() {
        String k = System.getenv("OPENAI_API_KEY");
        if (k == null || k.isBlank()) k = System.getProperty("OPENAI_API_KEY", "");
        if (k == null || k.isBlank()) {
            try {
                java.io.InputStream in = getClass().getClassLoader().getResourceAsStream("openai.properties");
                if (in != null) {
                    java.util.Properties p = new java.util.Properties();
                    p.load(in);
                    k = p.getProperty("OPENAI_API_KEY", "");
                    in.close();
                }
            } catch (Exception ignored) {}
        }
        if (k == null) {
            return "";
        }
        String trimmed = k.trim();
        if ("your_openai_api_key_here".equalsIgnoreCase(trimmed) || trimmed.startsWith("YOUR_")) {
            return "";
        }
        return trimmed;
    }

    private String model() {
        String m = System.getenv("OPENAI_MODEL");
        if (m == null || m.isBlank()) m = System.getProperty("OPENAI_MODEL", "gpt-4o-mini");
        return m.trim();
    }

    private String buildBotInstructionWithCatalog() {
        StringBuilder sb = new StringBuilder(INSTRUCTION);
        try {
            List<com.shopduck.model.Product> products = productDAO.getSellableProducts(10);
            if (products != null && !products.isEmpty()) {
                sb.append("\n\nDANH SACH SAN PHAM THUC TE DANG CO SAN TAI SHOPDUCK:\n");
                for (com.shopduck.model.Product p : products) {
                    sb.append("- [").append(p.getCode()).append("] ").append(p.getName())
                      .append(" | Gia: ").append(String.format("%,.0f", p.getPrice()).replace(',', '.')).append("d")
                      .append(" | Con: ").append(p.getStock()).append(" sp")
                      .append(" | Link: product-detail?id=").append(p.getId())
                      .append(" | Danh muc: ").append(p.getCategoryName() == null ? "" : p.getCategoryName())
                      .append("\n");
                }
                sb.append("Luu y: Khi tu van san pham, hay tu van than thien, dung du lieu tren va kem link dang [Xem chi tiet](product-detail?id=ID) de khach xem.");
            }
        } catch (Exception ignored) {}
        return sb.toString();
    }

    private String fetchOpenAIReply(String text, CustomerMessage cm, List<CustomerMessage> history) {
        String key = apiKey();
        if (key.isEmpty()) {
            System.err.println("[BotService] OPENAI_API_KEY chua cau hinh.");
            return null;
        }
        try {
            StringBuilder input = new StringBuilder();
            input.append("Huong dan: ").append(buildBotInstructionWithCatalog()).append("\n\n");
            input.append("Ten khach: ").append(cm.getCustomerName() == null ? "Khach" : cm.getCustomerName()).append("\n");
            input.append("Lich su gan day:\n");
            for (CustomerMessage m : history) {
                String role = "customer".equalsIgnoreCase(m.getSenderType()) ? "Khach" : "Shop";
                String msg = m.getMessage() == null ? "" : m.getMessage().replaceAll("\\s+", " ").trim();
                if (msg.length() > 300) msg = msg.substring(0, 300);
                input.append("- ").append(role).append(": ").append(msg).append("\n");
            }
            input.append("Tin nhan moi nhat cua khach: ").append(text);
            String body = input.toString();
            if (body.length() > 6000) body = body.substring(body.length() - 6000);

            JsonObject payload = new JsonObject();
            payload.addProperty("model", model());
            payload.addProperty("input", body);

            URL url = new URL(OPENAI_URL);
            HttpURLConnection conn = (HttpURLConnection) url.openConnection();
            conn.setRequestMethod("POST");
            conn.setConnectTimeout(TIMEOUT_MS);
            conn.setReadTimeout(TIMEOUT_MS);
            conn.setRequestProperty("Content-Type", "application/json; charset=UTF-8");
            conn.setRequestProperty("Authorization", "Bearer " + key);
            conn.setDoOutput(true);
            byte[] bytes = gson.toJson(payload).getBytes(StandardCharsets.UTF_8);
            try (OutputStream os = conn.getOutputStream()) {
                os.write(bytes);
            }
            int status = conn.getResponseCode();
            String respBody = readAll(conn, status);
            conn.disconnect();
            if (status < 200 || status >= 300) {
                System.err.println("[BotService] OpenAI HTTP " + status + ": " + safeLog(respBody));
                return null;
            }
            String parsed = extractText(respBody);
            if (parsed == null || parsed.isBlank()) {
                System.err.println("[BotService] Khong parse duoc text: " + safeLog(respBody));
                return null;
            }
            return parsed.trim();
        } catch (Exception e) {
            System.err.println("[Bot] Loi: " + e.getMessage());
            return null;
        }
    }

    private String readAll(HttpURLConnection conn, int status) throws Exception {
        boolean err = status >= 400;
        try (BufferedReader br = new BufferedReader(new InputStreamReader(
                err ? conn.getErrorStream() : conn.getInputStream(), StandardCharsets.UTF_8))) {
            StringBuilder sb = new StringBuilder();
            String line;
            while ((line = br.readLine()) != null) sb.append(line);
            return sb.toString();
        }
    }

    private String safeLog(String s) {
        if (s == null) return "";
        return s.length() > 800 ? s.substring(0, 800) : s;
    }

    private String extractText(String json) {
        try {
            JsonObject root = JsonParser.parseString(json).getAsJsonObject();
            StringBuilder out = new StringBuilder();
            if (root.has("output") && root.get("output").isJsonArray()) {
                JsonArray output = root.getAsJsonArray("output");
                for (JsonElement itemEl : output) {
                    if (!itemEl.isJsonObject()) continue;
                    JsonObject item = itemEl.getAsJsonObject();
                    if (!item.has("content") || !item.get("content").isJsonArray()) continue;
                    JsonArray content = item.getAsJsonArray("content");
                    for (JsonElement cEl : content) {
                        if (!cEl.isJsonObject()) continue;
                        JsonObject c = cEl.getAsJsonObject();
                        String type = c.has("type") ? c.get("type").getAsString() : "";
                        if (("output_text".equalsIgnoreCase(type) || "text".equalsIgnoreCase(type)) && c.has("text")) {
                            JsonElement t = c.get("text");
                            if (t.isJsonPrimitive()) out.append(t.getAsString()).append("\n");
                            else if (t.isJsonObject() && t.getAsJsonObject().has("value"))
                                out.append(t.getAsJsonObject().get("value").getAsString()).append("\n");
                        }
                    }
                }
            }
            String s = out.toString().trim();
            if (!s.isEmpty()) return s;
            if (root.has("output_text") && root.get("output_text").isJsonPrimitive())
                return root.get("output_text").getAsString();
            return null;
        } catch (Exception e) {
            return null;
        }
    }

    private String fallbackReply(String text, CustomerMessage cm) {
        String t = text == null ? "" : normalizeUserText(text.trim());
        String l = removeAccent(t.toLowerCase());
        String digits = l.replaceAll("[^0-9]", "");
        if ((l.contains("dh") || l.contains("#")) && digits.length() >= 2) {
            return replyOrderStatus("DH" + digits, cm);
        }

        if (isOrderModificationInquiry(l)) return replyOrderModification();
        if (isOrderInquiry(l)) return replyCustomerOrders(cm, t);

        String spCode = extractProductCode(t);
        if (spCode == null && cm != null) {
            if (l.contains("mau") || l.contains("chat lieu") || l.contains("vai") || l.contains("form") || l.contains("size") || l.contains("phoi") || l.contains("mua") || l.contains("mau nay") || l.contains("ao nay") || l.contains("quan nay") || l.contains("cai nay") || l.contains("chiec nay") || l.contains("sp nay") || l.contains("mon nay")) {
                spCode = findRecentProductCode(cm.getConversationId());
            }
        }
        if (spCode != null) {
            String byCode = replyProductByCode(spCode, l);
            if (byCode != null) return byCode;
        }

        if (isCouponInquiry(l)) return replyCoupons();
        if (isReturnPolicyInquiry(l)) return replyReturnPolicy();
        if (isShippingPolicyInquiry(l)) return replyShippingPolicy();
        if (isPaymentPolicyInquiry(l)) return replyPaymentPolicy();
        if (isContactInquiry(l)) return replyContactInfo();
        if (isAboutShopInquiry(l)) return replyAboutShop();
        if (isShoppingGuideInquiry(l)) return replyShoppingGuide();
        if (isQualityAndCareInquiry(l)) return replyQualityAndCare();
        if (isOutfitMatchingInquiry(l)) return replyOutfitMatching(text, l);
        if (isSizeGuideInquiry(l)) return replySizeGuide();

        String sizeAdvice = adviceSizeFromText(text);
        if (sizeAdvice != null) return sizeAdvice;

        String pAdvice = replyProductAdvice(text, cm);
        if (pAdvice != null) return pAdvice;

        if (isGreetingOrThanks(l)) return replyGreetingOrThanks(l);

        return "Dạ cảm ơn anh/chị đã liên hệ ShopDuck ạ! Em có thể giải đáp cho mình về:\n"
                + "- 👕 Tìm sản phẩm, gợi ý đồ theo dịp (đi chơi, du lịch, công sở)\n"
                + "- 📏 Bảng size & tư vấn chọn size chuẩn form\n"
                + "- 📦 Tra cứu tình trạng đơn hàng & Hướng dẫn đổi trả 15 ngày\n"
                + "- 🏷️ Mã giảm giá & Freeship từ 50.000₫\n"
                + "- 📍 Địa chỉ shop, giờ mở cửa & Hotline hỗ trợ\n\n"
                + "Anh/chị đang quan tâm nội dung nào, nhắn em hỗ trợ ngay nhé! 😊";
    }

    // Tu van size truc tiep khi khach gui so do VD: 1m65 50kg, m65 50 kg, cao 165 nang 50, 1m7 65kg, chan 25.5cm...
    private String adviceSizeFromText(String text) {
        String t = removeAccent(text.toLowerCase()).replace(",", " ").replace(";", " ").replace("  ", " ");

        // 1. Kiem tra so do chieu dai ban chan cho giay (VD: chan 25cm, chan dai 25.5cm, chieu dai chan 26cm...)
        Double footCm = null;
        java.util.regex.Matcher mFoot = java.util.regex.Pattern.compile("(chan\\s*dai|chieu\\s*dai\\s*chan|dai\\s*chan|chan|ban\\s*chan)\\s*(la|tam|khoang|tam|duoc)?\\s*(\\d{2}([\\.,]\\d)?)(\\s*cm)?").matcher(t);
        if (mFoot.find()) {
            try {
                String valStr = mFoot.group(3).replace(",", ".");
                double v = Double.parseDouble(valStr);
                if (v >= 22.0 && v <= 30.0) {
                    footCm = v;
                }
            } catch (Exception ignored) {}
        }
        if (footCm != null) {
            int shoeSize;
            if (footCm <= 24.0) shoeSize = 38;
            else if (footCm <= 24.5) shoeSize = 39;
            else if (footCm <= 25.0) shoeSize = 40;
            else if (footCm <= 25.5) shoeSize = 41;
            else if (footCm <= 26.0) shoeSize = 42;
            else if (footCm <= 26.5) shoeSize = 43;
            else shoeSize = 44;

            return "Dạ với chiều dài bàn chân **" + footCm + "cm**, ShopDuck tư vấn mình đi **Size Giày " + shoeSize + " (Chuẩn EU/VN)** là vừa vặn, êm ái nhất ạ! 👟✨\n\n"
                    + "• **Lưu ý form chân:** Nếu mu bàn chân của mình dày hoặc bè ngang, anh/chị có thể tăng thêm 1 size (**Size " + (shoeSize < 44 ? (shoeSize + 1) : 44) + "**) để xỏ giày và bước đi thoải mái nhất ạ.\n"
                    + "• **Chính sách an tâm:** ShopDuck hỗ trợ **đổi size giày miễn phí trong vòng 15 ngày** tận nhà nếu nhận hàng đi không vừa chân, nên anh/chị hoàn toàn yên tâm nhé!\n\n"
                    + "Anh/chị đang thích mẫu Sneaker, giày thể thao hay giày da Cole HAAN để em gửi ảnh chi tiết nhé? 😊";
        }

        // 2. Kiem tra chieu cao & can nang cho trang phuc ao / quan
        Double heightCm = null;
        Double weightKg = null;
        // Case 1: dang 1m7, 1m70, 1m65, 1m 65, 1.65m, m65, 1m8...
        java.util.regex.Matcher m1 = java.util.regex.Pattern.compile("\\b(1\\s*m\\s*\\d{1,2}|1[\\.,]\\d{1,2}|m\\s*\\d{2})\\b").matcher(t);
        if (m1.find()) {
            try {
                String raw = m1.group(1).replace(".", "").replace(",", "").replace(" ", "").replace("m", "");
                if (raw.length() == 2) {
                    if (raw.startsWith("1")) {
                        heightCm = Double.parseDouble(raw) * 10.0; // "17" -> 170cm, "18" -> 180cm, "16" -> 160cm
                    } else {
                        heightCm = 100.0 + Double.parseDouble(raw); // "65" (m65) -> 165cm
                    }
                } else if (raw.length() == 3) {
                    heightCm = Double.parseDouble(raw);
                }
            } catch (Exception ignored) {}
        }
        if (heightCm == null) {
            // dang "cao 165", "chieu cao 165", "cao 1m65"
            java.util.regex.Matcher mH = java.util.regex.Pattern.compile("(cao|chieu cao|cc)\\s*(1?\\d{1,3})").matcher(t);
            if (mH.find()) {
                try {
                    double v = Double.parseDouble(mH.group(2));
                    if (v >= 140 && v <= 220) heightCm = v;
                    else if (v >= 14 && v <= 22) heightCm = v * 10.0; // 17 -> 170
                    else if (v >= 40 && v <= 99) heightCm = 100.0 + v; // 65 -> 165
                } catch (Exception ignored) {}
            }
        }
        if (heightCm == null) {
            java.util.regex.Matcher mH2 = java.util.regex.Pattern.compile("\\b(1\\d{2})\\s*(cm)?\\b").matcher(t);
            while (mH2.find()) {
                try {
                    double v = Double.parseDouble(mH2.group(1));
                    if (v >= 140 && v <= 200) { heightCm = v; break; }
                } catch (Exception ignored) {}
            }
        }
        java.util.regex.Matcher mW = java.util.regex.Pattern.compile("(\\d{2,3})\\s*kg").matcher(t);
        if (mW.find()) {
            try { weightKg = Double.parseDouble(mW.group(1)); } catch (Exception ignored) {}
        }
        if (weightKg == null) {
            java.util.regex.Matcher mN = java.util.regex.Pattern.compile("(nang|can nang|weight|can)\\s*(\\d{2,3})").matcher(t);
            if (mN.find()) {
                try { weightKg = Double.parseDouble(mN.group(2)); } catch (Exception ignored) {}
            }
        }
        if (heightCm == null || weightKg == null) return null;

        String shirtSize;
        String pantSize;
        if (weightKg < 54) {
            shirtSize = "Size S (45 – 54kg)";
            pantSize = "Size 28 – 29 (Vòng eo 70 – 74cm)";
        } else if (weightKg < 65) {
            shirtSize = heightCm >= 172 ? "Size M (form chuẩn) hoặc Size L (nếu thích rộng thoải mái)" : "Size M (55 – 65kg)";
            pantSize = "Size 30 – 31 (Vòng eo 75 – 79cm)";
        } else if (weightKg < 75) {
            shirtSize = heightCm >= 178 ? "Size L hoặc XL" : "Size L (66 – 75kg)";
            pantSize = "Size 32 – 33 (Vòng eo 80 – 85cm)";
        } else if (weightKg < 85) {
            shirtSize = "Size XL (76 – 85kg)";
            pantSize = "Size 34 – 35 (Vòng eo 86 – 92cm)";
        } else {
            shirtSize = "Size XXL (86 – 95kg)";
            pantSize = "Size 35 – 36 (Vòng eo trên 92cm)";
        }

        return "Dạ với chiều cao **" + Math.round(heightCm) + "cm** và cân nặng **" + Math.round(weightKg)
                + "kg**, ShopDuck gợi ý size chuẩn cho mình như sau ạ: 📏✨\n\n"
                + "👕 **Áo (Áo thun, Polo, Sơ mi, Áo khoác):** **" + shirtSize + "**\n"
                + "👖 **Quần (Jean, Quần Tây, Kaki, Short):** **" + pantSize + "**\n\n"
                + "💡 **Gợi ý chọn form:** Nếu anh/chị thích mặc ôm vừa vặn tôn dáng thì chọn theo size trên; còn thích phong cách trẻ trung năng động hoặc oversize thoải mái thì có thể chọn tăng 1 size ạ.\n"
                + "🛡️ **Đổi size miễn phí:** Mua về mặc chưa thật vừa ý, ShopDuck hỗ trợ đổi size miễn phí tận nhà trong vòng **15 ngày** nhé! 😊";
    }

    private String removeAccent(String s) {
        if (s == null) return "";
        String n = java.text.Normalizer.normalize(s, java.text.Normalizer.Form.NFD);
        return n.replaceAll("\\p{M}", "").replace("đ", "d").replace("Đ", "D");
    }

    public static String getBotSenderLabel() {
        return "ShopDuck Bot";
    }
}
