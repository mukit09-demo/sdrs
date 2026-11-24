package com.banyan.lab.sdrs.entity;

import jakarta.persistence.Column;
import jakarta.persistence.Embeddable;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;
import lombok.Getter;
import lombok.Setter;

@Embeddable
@Getter
@Setter
public class ResearchLead {

    @NotBlank
    @Size(max = 160)
    @Column(name = "lead_name", length = 160, nullable = false)
    private String name;

    @NotBlank
    @Size(max = 160)
    @Column(name = "lead_role", length = 160, nullable = false)
    private String role;
}
