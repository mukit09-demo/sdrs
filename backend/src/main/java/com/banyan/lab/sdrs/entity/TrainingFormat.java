package com.banyan.lab.sdrs.entity;

import com.fasterxml.jackson.annotation.JsonCreator;
import com.fasterxml.jackson.annotation.JsonValue;

public enum TrainingFormat implements Labelled {
    IN_PERSON("In person"),
    ONLINE("Online"),
    HYBRID("Hybrid");

    private final String label;

    TrainingFormat(String label) {
        this.label = label;
    }

    @Override
    @JsonValue
    public String getLabel() {
        return label;
    }

    @JsonCreator
    public static TrainingFormat fromLabel(String raw) {
        return Labelled.fromLabel(TrainingFormat.class, raw);
    }
}
