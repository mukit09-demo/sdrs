package com.banyan.lab.sdrs.entity;

import com.fasterxml.jackson.annotation.JsonCreator;
import com.fasterxml.jackson.annotation.JsonValue;

public enum TrainingLevel implements Labelled {
    INTRODUCTORY("Introductory"),
    INTERMEDIATE("Intermediate"),
    ADVANCED("Advanced");

    private final String label;

    TrainingLevel(String label) {
        this.label = label;
    }

    @Override
    @JsonValue
    public String getLabel() {
        return label;
    }

    @JsonCreator
    public static TrainingLevel fromLabel(String raw) {
        return Labelled.fromLabel(TrainingLevel.class, raw);
    }
}
