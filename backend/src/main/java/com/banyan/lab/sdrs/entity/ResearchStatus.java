package com.banyan.lab.sdrs.entity;

import com.fasterxml.jackson.annotation.JsonCreator;
import com.fasterxml.jackson.annotation.JsonValue;

public enum ResearchStatus implements Labelled {
    ACTIVE("Active"),
    FIELD_TRIAL("Field trial"),
    PUBLISHED("Published");

    private final String label;

    ResearchStatus(String label) {
        this.label = label;
    }

    @Override
    @JsonValue
    public String getLabel() {
        return label;
    }

    @JsonCreator
    public static ResearchStatus fromLabel(String raw) {
        return Labelled.fromLabel(ResearchStatus.class, raw);
    }
}
