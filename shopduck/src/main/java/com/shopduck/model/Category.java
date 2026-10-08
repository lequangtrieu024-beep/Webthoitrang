package com.shopduck.model;

public class Category {

    private int id;
    private String code;
    private String name;
    private String description;
    private String status;
    private Integer parentId;       // ID danh mục cha (null nếu là danh mục lớn/gốc)
    private String parentName;     // Tên danh mục cha để hiển thị tiện lợi

    public Category() {
    }

    public Category(
            int id,
            String code,
            String name,
            String description,
            String status
    ) {
        this.id = id;
        this.code = code;
        this.name = name;
        this.description = description;
        this.status = status;
    }

    public Category(
            int id,
            String code,
            String name,
            String description,
            String status,
            Integer parentId,
            String parentName
    ) {
        this.id = id;
        this.code = code;
        this.name = name;
        this.description = description;
        this.status = status;
        this.parentId = parentId;
        this.parentName = parentName;
    }

    // =========================
    // GETTER
    // =========================

    public int getId() {
        return id;
    }

    public String getCode() {
        return code;
    }

    public String getName() {
        return name;
    }

    public String getDescription() {
        return description;
    }

    public String getStatus() {
        return status;
    }

    public Integer getParentId() {
        return parentId;
    }

    public String getParentName() {
        return parentName;
    }

    public boolean isParent() {
        return parentId == null || parentId == 0;
    }

    // =========================
    // SETTER
    // =========================

    public void setId(int id) {
        this.id = id;
    }

    public void setCode(String code) {
        this.code = code;
    }

    public void setName(String name) {
        this.name = name;
    }

    public void setDescription(String description) {
        this.description = description;
    }

    public void setStatus(String status) {
        this.status = status;
    }

    public void setParentId(Integer parentId) {
        this.parentId = parentId;
    }

    public void setParentName(String parentName) {
        this.parentName = parentName;
    }
}
