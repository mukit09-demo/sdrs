package com.banyan.lab.sdrs.entity;

import com.fasterxml.jackson.annotation.JsonCreator;
import com.fasterxml.jackson.annotation.JsonValue;

public enum ResearchTheme implements Labelled {
    CLIMATE_AND_CARBON("Climate and carbon"),
    MATERIALS("Materials"),
    RESILIENCE("Resilience"),
    MOBILITY("Mobility"),
    DIGITAL_AND_DATA("Digital and data");

    private final String label;

    ResearchTheme(String label) {
        this.label = label;
    }

    @Override
    @JsonValue
    public String getLabel() {
        return label;
    }

    @JsonCreator
    public static ResearchTheme fromLabel(String raw) {
        return Labelled.fromLabel(ResearchTheme.class, raw);
    }
}
