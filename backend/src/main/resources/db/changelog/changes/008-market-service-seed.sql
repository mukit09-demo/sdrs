--liquibase formatted sql

--  The ten markets from packages/shared/data/markets.ts and the ten services
--  from packages/shared/data/services.ts, so a fresh database serves the same
--  /markets and /services the mock repository does and the site renders
--  identically either side of NEXT_PUBLIC_CONTENT_SOURCE.
--
--  Inserted in array order: both services list with Sort.by("id"), and the
--  sequence hands ids out in insert order, so the display order survives.
--
--  Generated from those files rather than typed out, so the two cannot
--  disagree. Regenerating it changes the checksum of an applied changeSet,
--  which Liquibase treats as an error — add a new changeSet instead, or drop
--  the database.
--
--  Child rows resolve their owner by slug, and service_market resolves the
--  market by slug too, so no literal id has to stay in step with a sequence.
--  Services carry no image_url: the mock has none either, so the UI renders
--  the same gradient placeholder from both sources.
--
--  Seed data, not reference data: spring.liquibase.contexts=!seed skips it.

--changeset mukit09:008-01-seed-markets contextFilter:seed
--comment: Ten markets, their capabilities and their stats

insert into market (
    id, slug, name, tagline, description, film_url
) values (
    nextval('market_id_seq'),
    'buildings',
    'Buildings',
    'Buildings that earn their carbon and hold their value',
    'Offices, homes, mixed-use districts, campuses, venues and the retrofit of everything already standing. We design structures and building services together, so that embodied carbon, operational energy and commercial floor area are traded off deliberately instead of by accident.',
    '/video/markets/buildings.webm'
);
insert into market_capability (market_id, position, capability)
    select o.id, 0, 'Structural and façade engineering' from market o where o.slug = 'buildings'
    union all select o.id, 1, 'Building services and MEP design' from market o where o.slug = 'buildings'
    union all select o.id, 2, 'Retrofit and reuse strategy' from market o where o.slug = 'buildings'
    union all select o.id, 3, 'Whole-life carbon assessment' from market o where o.slug = 'buildings'
    union all select o.id, 4, 'Fire and life safety engineering' from market o where o.slug = 'buildings'
    union all select o.id, 5, 'Long-span roofs for venues and halls' from market o where o.slug = 'buildings'
    union all select o.id, 6, 'Room and building acoustics' from market o where o.slug = 'buildings';
insert into market_stat (market_id, position, stat_value, unit, label)
    select o.id, 0, '45', '%', 'Average embodied carbon saving on reuse schemes' from market o where o.slug = 'buildings'
    union all select o.id, 1, '900', '+', 'Certified sustainable buildings delivered' from market o where o.slug = 'buildings';

insert into market (
    id, slug, name, tagline, description, film_url
) values (
    nextval('market_id_seq'),
    'cities-and-communities',
    'Cities & Communities',
    'Planning growth that people actually want to live in',
    'We bring together planners, economists, transport modellers and climate specialists to help cities and the communities inside them decide what to build and in what order. Much of the work is unglamorous: governance, funding routes and delivery sequencing are what turn a masterplan into something real.',
    '/video/markets/cities-and-communities.webm'
);
insert into market_capability (market_id, position, capability)
    select o.id, 0, 'Masterplanning and urban design' from market o where o.slug = 'cities-and-communities'
    union all select o.id, 1, 'Climate adaptation and heat resilience' from market o where o.slug = 'cities-and-communities'
    union all select o.id, 2, 'Transport-oriented development' from market o where o.slug = 'cities-and-communities'
    union all select o.id, 3, 'Economics and business case development' from market o where o.slug = 'cities-and-communities'
    union all select o.id, 4, 'Net zero city roadmaps' from market o where o.slug = 'cities-and-communities'
    union all select o.id, 5, 'Post-disaster reconstruction programmes' from market o where o.slug = 'cities-and-communities';
insert into market_stat (market_id, position, stat_value, unit, label)
    select o.id, 0, '120', '+', 'City-scale climate strategies delivered' from market o where o.slug = 'cities-and-communities'
    union all select o.id, 1, '2050', NULL, 'Net zero target year we plan against' from market o where o.slug = 'cities-and-communities';

insert into market (
    id, slug, name, tagline, description, film_url
) values (
    nextval('market_id_seq'),
    'transport-and-mobility',
    'Transport & Mobility',
    'Moving people and goods with less carbon and less friction',
    'From metro systems and high-speed rail to ports, airports and active travel networks, we plan and engineer the connections that let cities grow without grinding to a halt. Our teams combine operational modelling, structural design and passenger experience work so that new capacity actually gets used.',
    '/video/markets/transport-and-mobility.webm'
);
insert into market_capability (market_id, position, capability)
    select o.id, 0, 'Rail and metro systems engineering' from market o where o.slug = 'transport-and-mobility'
    union all select o.id, 1, 'Aviation masterplanning and terminal design' from market o where o.slug = 'transport-and-mobility'
    union all select o.id, 2, 'Ports, harbours and marine structures' from market o where o.slug = 'transport-and-mobility'
    union all select o.id, 3, 'Highways, bridges and tunnels' from market o where o.slug = 'transport-and-mobility'
    union all select o.id, 4, 'Transport demand and operations modelling' from market o where o.slug = 'transport-and-mobility';
insert into market_stat (market_id, position, stat_value, unit, label)
    select o.id, 0, '70', '+', 'Metro systems advised on worldwide' from market o where o.slug = 'transport-and-mobility'
    union all select o.id, 1, '1.4', 'bn', 'Annual passenger journeys supported' from market o where o.slug = 'transport-and-mobility';

insert into market (
    id, slug, name, tagline, description, film_url
) values (
    nextval('market_id_seq'),
    'water-and-environment',
    'Water & Environment',
    'Securing supply, managing flood risk, restoring rivers',
    'Utilities face rising demand, ageing assets and a climate that no longer matches their design assumptions. We help them prioritise investment, design treatment and network upgrades, and build catchment-scale resilience that works with natural systems rather than against them.',
    '/video/markets/water-and-environment.webm'
);
insert into market_capability (market_id, position, capability)
    select o.id, 0, 'Water and wastewater treatment design' from market o where o.slug = 'water-and-environment'
    union all select o.id, 1, 'Flood risk and coastal resilience' from market o where o.slug = 'water-and-environment'
    union all select o.id, 2, 'Catchment and river restoration' from market o where o.slug = 'water-and-environment'
    union all select o.id, 3, 'Asset management and investment planning' from market o where o.slug = 'water-and-environment'
    union all select o.id, 4, 'Digital twins for utility networks' from market o where o.slug = 'water-and-environment';
insert into market_stat (market_id, position, stat_value, unit, label)
    select o.id, 0, '8', 'm', 'People served by networks we have upgraded' from market o where o.slug = 'water-and-environment'
    union all select o.id, 1, '30', '%', 'Typical leakage reduction after intervention' from market o where o.slug = 'water-and-environment';

insert into market (
    id, slug, name, tagline, description, film_url
) values (
    nextval('market_id_seq'),
    'energy',
    'Energy',
    'Engineering the grid and generation a net zero economy needs',
    'We work across offshore and onshore wind, solar, nuclear, hydrogen and the transmission networks that tie them together. The hard part is rarely the turbine — it is consenting, grid connection and making the economics stand up, which is where our advisory and engineering teams work side by side.',
    '/video/markets/energy.webm'
);
insert into market_capability (market_id, position, capability)
    select o.id, 0, 'Offshore and onshore wind development' from market o where o.slug = 'energy'
    union all select o.id, 1, 'Grid connection and transmission planning' from market o where o.slug = 'energy'
    union all select o.id, 2, 'Solar and battery storage design' from market o where o.slug = 'energy'
    union all select o.id, 3, 'Hydrogen and low-carbon fuels' from market o where o.slug = 'energy'
    union all select o.id, 4, 'Energy transition strategy and due diligence' from market o where o.slug = 'energy';
insert into market_stat (market_id, position, stat_value, unit, label)
    select o.id, 0, '714', 'MW', 'Offshore wind enabled at East Anglia One' from market o where o.slug = 'energy'
    union all select o.id, 1, '40', '+', 'Countries with energy commissions delivered' from market o where o.slug = 'energy';

insert into market (
    id, slug, name, tagline, description, film_url
) values (
    nextval('market_id_seq'),
    'industrial-and-manufacturing',
    'Industrial & Manufacturing',
    'Decarbonising production without losing throughput',
    'Manufacturers are electrifying process heat, rethinking supply chains and building new capacity at speed. We design the facilities and the utilities behind them, and advise on the sequencing that keeps existing lines running through the transition — including the mining and materials operations at the start of those chains.',
    '/video/markets/industrial-and-manufacturing.webm'
);
insert into market_capability (market_id, position, capability)
    select o.id, 0, 'Advanced manufacturing facility design' from market o where o.slug = 'industrial-and-manufacturing'
    union all select o.id, 1, 'Process utilities and electrification' from market o where o.slug = 'industrial-and-manufacturing'
    union all select o.id, 2, 'Industrial decarbonisation roadmaps' from market o where o.slug = 'industrial-and-manufacturing'
    union all select o.id, 3, 'Logistics and supply chain resilience' from market o where o.slug = 'industrial-and-manufacturing'
    union all select o.id, 4, 'Automation-ready building systems' from market o where o.slug = 'industrial-and-manufacturing'
    union all select o.id, 5, 'Bulk materials handling and tailings safety' from market o where o.slug = 'industrial-and-manufacturing';
insert into market_stat (market_id, position, stat_value, unit, label)
    select o.id, 0, '70', '%', 'Process emissions cut on flagship plants' from market o where o.slug = 'industrial-and-manufacturing'
    union all select o.id, 1, '24', NULL, 'Months from brief to operational handover' from market o where o.slug = 'industrial-and-manufacturing';

insert into market (
    id, slug, name, tagline, description, film_url
) values (
    nextval('market_id_seq'),
    'healthcare-and-science',
    'Healthcare & Science',
    'Clinical estates and laboratories that flex with demand',
    'Hospitals are among the most complex buildings there are, and research programmes outlive the buildings that house them. We plan and engineer clinical estates around patient flow, infection control and staff wellbeing, and design laboratories and cleanrooms with the servicing flexibility to be repurposed — while cutting the energy intensity of round-the-clock operation.',
    '/video/markets/healthcare-and-science.webm'
);
insert into market_capability (market_id, position, capability)
    select o.id, 0, 'Hospital planning and clinical flow' from market o where o.slug = 'healthcare-and-science'
    union all select o.id, 1, 'Ventilation and infection control' from market o where o.slug = 'healthcare-and-science'
    union all select o.id, 2, 'Laboratory and cleanroom design' from market o where o.slug = 'healthcare-and-science'
    union all select o.id, 3, 'Vibration and acoustics engineering' from market o where o.slug = 'healthcare-and-science'
    union all select o.id, 4, 'Containment and biosafety facilities' from market o where o.slug = 'healthcare-and-science'
    union all select o.id, 5, 'Decarbonising clinical estates' from market o where o.slug = 'healthcare-and-science'
    union all select o.id, 6, 'Phased delivery on live sites' from market o where o.slug = 'healthcare-and-science';
insert into market_stat (market_id, position, stat_value, unit, label)
    select o.id, 0, '250', '+', 'Research facilities delivered globally' from market o where o.slug = 'healthcare-and-science'
    union all select o.id, 1, '60', '%', 'Energy reduction on recent hospital retrofits' from market o where o.slug = 'healthcare-and-science';

insert into market (
    id, slug, name, tagline, description, film_url
) values (
    nextval('market_id_seq'),
    'data-centers-and-digital-infrastructure',
    'Data Centers & Digital Infrastructure',
    'Compute capacity without runaway water and power demand',
    'AI workloads have changed the brief. Rack densities, liquid cooling and grid constraints now drive site selection as much as land price. We advise hyperscalers, colocation providers and enterprises on where to build, how to cool it and how to stand up capacity on a credible schedule.',
    '/video/markets/data-centers-and-digital-infrastructure.webm'
);
insert into market_capability (market_id, position, capability)
    select o.id, 0, 'Site selection and feasibility' from market o where o.slug = 'data-centers-and-digital-infrastructure'
    union all select o.id, 1, 'Liquid and hybrid cooling design' from market o where o.slug = 'data-centers-and-digital-infrastructure'
    union all select o.id, 2, 'Power resilience and grid strategy' from market o where o.slug = 'data-centers-and-digital-infrastructure'
    union all select o.id, 3, 'Commissioning and reliability assurance' from market o where o.slug = 'data-centers-and-digital-infrastructure'
    union all select o.id, 4, 'Water stewardship and heat reuse' from market o where o.slug = 'data-centers-and-digital-infrastructure'
    union all select o.id, 5, 'Fixed and mobile network infrastructure' from market o where o.slug = 'data-centers-and-digital-infrastructure';
insert into market_stat (market_id, position, stat_value, unit, label)
    select o.id, 0, '3.2', 'GW', 'Data centre capacity advised on since 2020' from market o where o.slug = 'data-centers-and-digital-infrastructure'
    union all select o.id, 1, '1.15', NULL, 'Design PUE achieved on recent campuses' from market o where o.slug = 'data-centers-and-digital-infrastructure';

insert into market (
    id, slug, name, tagline, description, film_url
) values (
    nextval('market_id_seq'),
    'climate-and-sustainability',
    'Climate & Sustainability',
    'Getting from a carbon target to the work that meets it',
    'Most organisations now have a target and a gap. We measure what their assets and operations actually emit, model the routes to the commitment they have made, and stay on to engineer the interventions — adaptation as well as mitigation, because the climate the estate was designed for has already changed.',
    '/video/markets/climate-and-sustainability.webm'
);
insert into market_capability (market_id, position, capability)
    select o.id, 0, 'Whole-life carbon and emissions measurement' from market o where o.slug = 'climate-and-sustainability'
    union all select o.id, 1, 'Net zero pathways and transition planning' from market o where o.slug = 'climate-and-sustainability'
    union all select o.id, 2, 'Climate risk and adaptation strategy' from market o where o.slug = 'climate-and-sustainability'
    union all select o.id, 3, 'Circular economy and material reuse' from market o where o.slug = 'climate-and-sustainability'
    union all select o.id, 4, 'Nature-based solutions and biodiversity net gain' from market o where o.slug = 'climate-and-sustainability';
insert into market_stat (market_id, position, stat_value, unit, label)
    select o.id, 0, '3.5', '%', 'Of profit committed to climate research each year' from market o where o.slug = 'climate-and-sustainability'
    union all select o.id, 1, '2050', NULL, 'Net zero target year we plan against' from market o where o.slug = 'climate-and-sustainability';

insert into market (
    id, slug, name, tagline, description, film_url
) values (
    nextval('market_id_seq'),
    'research-and-emerging-technologies',
    'Research & Emerging Technologies',
    'Answering the questions our projects keep running into',
    'A fixed share of profit pays for research, and the questions come off live projects rather than out of a strategy document. We investigate materials, methods and emerging technology — automation, sensing, machine learning applied to design — then publish what we find and teach it back to our own teams and to our clients.',
    '/video/markets/research-and-emerging-technologies.webm'
);
insert into market_capability (market_id, position, capability)
    select o.id, 0, 'Applied materials and structural research' from market o where o.slug = 'research-and-emerging-technologies'
    union all select o.id, 1, 'Machine learning for design and survey' from market o where o.slug = 'research-and-emerging-technologies'
    union all select o.id, 2, 'Digital twins, sensing and monitoring' from market o where o.slug = 'research-and-emerging-technologies'
    union all select o.id, 3, 'Automation and advanced construction methods' from market o where o.slug = 'research-and-emerging-technologies'
    union all select o.id, 4, 'Technical publishing and training' from market o where o.slug = 'research-and-emerging-technologies';
insert into market_stat (market_id, position, stat_value, unit, label)
    select o.id, 0, '37', NULL, 'Papers published in the last three years' from market o where o.slug = 'research-and-emerging-technologies'
    union all select o.id, 1, '1,900', '+', 'Places on our courses last year' from market o where o.slug = 'research-and-emerging-technologies';

--rollback delete from market where slug in ('buildings', 'cities-and-communities', 'transport-and-mobility', 'water-and-environment', 'energy', 'industrial-and-manufacturing', 'healthcare-and-science', 'data-centers-and-digital-infrastructure', 'climate-and-sustainability', 'research-and-emerging-technologies');

--changeset mukit09:008-02-seed-services contextFilter:seed
--comment: Ten services, their capabilities and their related markets

insert into service (
    id, slug, name, category, tagline, description, image_url
) values (
    nextval('service_id_seq'),
    'structural-engineering',
    'Structural Engineering',
    'DESIGN_AND_ENGINEERING',
    'Frames that stand up to height, wind and the ground they sit on',
    'Tall and supertall buildings, long spans and the lateral systems that make them possible, in reinforced concrete, steel and composite construction. Seismic and wind behaviour drive the scheme on most of this work, so analysis runs alongside the design rather than after it.',
    NULL
);
insert into service_capability (service_id, position, capability)
    select o.id, 0, 'Tall and supertall buildings' from service o where o.slug = 'structural-engineering'
    union all select o.id, 1, 'Reinforced concrete, steel and composite structures' from service o where o.slug = 'structural-engineering'
    union all select o.id, 2, 'Seismic and wind engineering' from service o where o.slug = 'structural-engineering'
    union all select o.id, 3, 'Structural assessment' from service o where o.slug = 'structural-engineering'
    union all select o.id, 4, 'Strengthening and retrofitting' from service o where o.slug = 'structural-engineering'
    union all select o.id, 5, 'Foundations and structural rehabilitation' from service o where o.slug = 'structural-engineering';
insert into service_market (service_id, position, market_id)
    select o.id, 0, m.id from service o, market m where o.slug = 'structural-engineering' and m.slug = 'buildings'
    union all select o.id, 1, m.id from service o, market m where o.slug = 'structural-engineering' and m.slug = 'transport-and-mobility'
    union all select o.id, 2, m.id from service o, market m where o.slug = 'structural-engineering' and m.slug = 'healthcare-and-science'
    union all select o.id, 3, m.id from service o, market m where o.slug = 'structural-engineering' and m.slug = 'data-centers-and-digital-infrastructure';

insert into service (
    id, slug, name, category, tagline, description, image_url
) values (
    nextval('service_id_seq'),
    'civil-and-infrastructure-engineering',
    'Civil & Infrastructure Engineering',
    'DESIGN_AND_ENGINEERING',
    'The networks and site works everything else depends on',
    'Roads, rail and transit, bridges and special structures, and the utilities, drainage and site development that have to be resolved before any of it can be built. Much of the value is in sequencing: what gets diverted, when, and what stays in service while it happens.',
    NULL
);
insert into service_capability (service_id, position, capability)
    select o.id, 0, 'Roads and highways' from service o where o.slug = 'civil-and-infrastructure-engineering'
    union all select o.id, 1, 'Rail and transit infrastructure' from service o where o.slug = 'civil-and-infrastructure-engineering'
    union all select o.id, 2, 'Bridges and special structures' from service o where o.slug = 'civil-and-infrastructure-engineering'
    union all select o.id, 3, 'Utilities' from service o where o.slug = 'civil-and-infrastructure-engineering'
    union all select o.id, 4, 'Drainage and stormwater' from service o where o.slug = 'civil-and-infrastructure-engineering'
    union all select o.id, 5, 'Site development' from service o where o.slug = 'civil-and-infrastructure-engineering';
insert into service_market (service_id, position, market_id)
    select o.id, 0, m.id from service o, market m where o.slug = 'civil-and-infrastructure-engineering' and m.slug = 'transport-and-mobility'
    union all select o.id, 1, m.id from service o, market m where o.slug = 'civil-and-infrastructure-engineering' and m.slug = 'cities-and-communities'
    union all select o.id, 2, m.id from service o, market m where o.slug = 'civil-and-infrastructure-engineering' and m.slug = 'water-and-environment'
    union all select o.id, 3, m.id from service o, market m where o.slug = 'civil-and-infrastructure-engineering' and m.slug = 'industrial-and-manufacturing';

insert into service (
    id, slug, name, category, tagline, description, image_url
) values (
    nextval('service_id_seq'),
    'geotechnical-and-foundation-engineering',
    'Geotechnical & Foundation Engineering',
    'DESIGN_AND_ENGINEERING',
    'What the ground will actually carry, and how to prove it',
    'Ground investigation and the interpretation that turns it into a design basis, then the foundations, piling, improvement and temporary works that follow from it. Soil–structure interaction is modelled with the superstructure, because the two sets of assumptions have to agree.',
    NULL
);
insert into service_capability (service_id, position, capability)
    select o.id, 0, 'Ground investigation and interpretation' from service o where o.slug = 'geotechnical-and-foundation-engineering'
    union all select o.id, 1, 'Shallow and deep foundations' from service o where o.slug = 'geotechnical-and-foundation-engineering'
    union all select o.id, 2, 'Piling' from service o where o.slug = 'geotechnical-and-foundation-engineering'
    union all select o.id, 3, 'Ground improvement' from service o where o.slug = 'geotechnical-and-foundation-engineering'
    union all select o.id, 4, 'Excavation and shoring' from service o where o.slug = 'geotechnical-and-foundation-engineering'
    union all select o.id, 5, 'Soil–structure interaction' from service o where o.slug = 'geotechnical-and-foundation-engineering';
insert into service_market (service_id, position, market_id)
    select o.id, 0, m.id from service o, market m where o.slug = 'geotechnical-and-foundation-engineering' and m.slug = 'buildings'
    union all select o.id, 1, m.id from service o, market m where o.slug = 'geotechnical-and-foundation-engineering' and m.slug = 'transport-and-mobility'
    union all select o.id, 2, m.id from service o, market m where o.slug = 'geotechnical-and-foundation-engineering' and m.slug = 'energy'
    union all select o.id, 3, m.id from service o, market m where o.slug = 'geotechnical-and-foundation-engineering' and m.slug = 'industrial-and-manufacturing';

insert into service (
    id, slug, name, category, tagline, description, image_url
) values (
    nextval('service_id_seq'),
    'architecture-and-integrated-building-design',
    'Architecture & Integrated Building Design',
    'DESIGN_AND_ENGINEERING',
    'One design, coordinated across every discipline that touches it',
    'Architectural design carried out inside the engineering team rather than alongside it, so the façade, the envelope and the structure are settled together. The test is constructability: a detail that cannot be built on site is not a resolved detail.',
    NULL
);
insert into service_capability (service_id, position, capability)
    select o.id, 0, 'Architectural design' from service o where o.slug = 'architecture-and-integrated-building-design'
    union all select o.id, 1, 'Multidisciplinary coordination' from service o where o.slug = 'architecture-and-integrated-building-design'
    union all select o.id, 2, 'Façade engineering' from service o where o.slug = 'architecture-and-integrated-building-design'
    union all select o.id, 3, 'Building envelope' from service o where o.slug = 'architecture-and-integrated-building-design'
    union all select o.id, 4, 'Constructability and design integration' from service o where o.slug = 'architecture-and-integrated-building-design';
insert into service_market (service_id, position, market_id)
    select o.id, 0, m.id from service o, market m where o.slug = 'architecture-and-integrated-building-design' and m.slug = 'buildings'
    union all select o.id, 1, m.id from service o, market m where o.slug = 'architecture-and-integrated-building-design' and m.slug = 'healthcare-and-science'
    union all select o.id, 2, m.id from service o, market m where o.slug = 'architecture-and-integrated-building-design' and m.slug = 'cities-and-communities'
    union all select o.id, 3, m.id from service o, market m where o.slug = 'architecture-and-integrated-building-design' and m.slug = 'climate-and-sustainability';

insert into service (
    id, slug, name, category, tagline, description, image_url
) values (
    nextval('service_id_seq'),
    'building-services-mep',
    'Building Services — MEP',
    'DESIGN_AND_ENGINEERING',
    'The systems that decide what a building costs to run',
    'Mechanical, electrical, plumbing and public health design, with fire and life safety engineered as part of the same scheme. Energy performance is a design input here, not a report produced at the end to describe what was already drawn.',
    NULL
);
insert into service_capability (service_id, position, capability)
    select o.id, 0, 'Mechanical systems' from service o where o.slug = 'building-services-mep'
    union all select o.id, 1, 'Electrical engineering' from service o where o.slug = 'building-services-mep'
    union all select o.id, 2, 'Plumbing and public health' from service o where o.slug = 'building-services-mep'
    union all select o.id, 3, 'Fire and life safety' from service o where o.slug = 'building-services-mep'
    union all select o.id, 4, 'Energy-efficient building systems' from service o where o.slug = 'building-services-mep';
insert into service_market (service_id, position, market_id)
    select o.id, 0, m.id from service o, market m where o.slug = 'building-services-mep' and m.slug = 'buildings'
    union all select o.id, 1, m.id from service o, market m where o.slug = 'building-services-mep' and m.slug = 'healthcare-and-science'
    union all select o.id, 2, m.id from service o, market m where o.slug = 'building-services-mep' and m.slug = 'data-centers-and-digital-infrastructure'
    union all select o.id, 3, m.id from service o, market m where o.slug = 'building-services-mep' and m.slug = 'industrial-and-manufacturing';

insert into service (
    id, slug, name, category, tagline, description, image_url
) values (
    nextval('service_id_seq'),
    'structural-assessment-and-retrofitting',
    'Structural Assessment & Retrofitting',
    'DESIGN_AND_ENGINEERING',
    'Working out what a standing building can still be asked to do',
    'Assessment of existing structures, then the rehabilitation that follows: concrete and steel repair, RC and steel jacketing, CFRP strengthening and seismic upgrade. Change of use is the common trigger, and the answer is usually cheaper and lower-carbon than replacement.',
    NULL
);
insert into service_capability (service_id, position, capability)
    select o.id, 0, 'Existing-building assessment' from service o where o.slug = 'structural-assessment-and-retrofitting'
    union all select o.id, 1, 'Concrete and steel rehabilitation' from service o where o.slug = 'structural-assessment-and-retrofitting'
    union all select o.id, 2, 'RC and steel jacketing' from service o where o.slug = 'structural-assessment-and-retrofitting'
    union all select o.id, 3, 'CFRP strengthening' from service o where o.slug = 'structural-assessment-and-retrofitting'
    union all select o.id, 4, 'Seismic rehabilitation' from service o where o.slug = 'structural-assessment-and-retrofitting'
    union all select o.id, 5, 'Change-of-use and structural modification studies' from service o where o.slug = 'structural-assessment-and-retrofitting';
insert into service_market (service_id, position, market_id)
    select o.id, 0, m.id from service o, market m where o.slug = 'structural-assessment-and-retrofitting' and m.slug = 'buildings'
    union all select o.id, 1, m.id from service o, market m where o.slug = 'structural-assessment-and-retrofitting' and m.slug = 'climate-and-sustainability'
    union all select o.id, 2, m.id from service o, market m where o.slug = 'structural-assessment-and-retrofitting' and m.slug = 'healthcare-and-science'
    union all select o.id, 3, m.id from service o, market m where o.slug = 'structural-assessment-and-retrofitting' and m.slug = 'transport-and-mobility';

insert into service (
    id, slug, name, category, tagline, description, image_url
) values (
    nextval('service_id_seq'),
    'digital-engineering-and-bim',
    'Digital Engineering & BIM',
    'DIGITAL',
    'Models that coordinate the work, not just describe it',
    'BIM, computational design and structural modelling run as the delivery method for a project rather than a parallel exercise. Parametric and automated workflows are built where a decision has to be taken hundreds of times and the geometry is the only thing that changes.',
    NULL
);
insert into service_capability (service_id, position, capability)
    select o.id, 0, 'BIM' from service o where o.slug = 'digital-engineering-and-bim'
    union all select o.id, 1, 'Computational design' from service o where o.slug = 'digital-engineering-and-bim'
    union all select o.id, 2, 'Structural modelling and analysis' from service o where o.slug = 'digital-engineering-and-bim'
    union all select o.id, 3, 'Digital coordination' from service o where o.slug = 'digital-engineering-and-bim'
    union all select o.id, 4, 'Parametric engineering' from service o where o.slug = 'digital-engineering-and-bim'
    union all select o.id, 5, 'Automation and data-driven design' from service o where o.slug = 'digital-engineering-and-bim';
insert into service_market (service_id, position, market_id)
    select o.id, 0, m.id from service o, market m where o.slug = 'digital-engineering-and-bim' and m.slug = 'buildings'
    union all select o.id, 1, m.id from service o, market m where o.slug = 'digital-engineering-and-bim' and m.slug = 'data-centers-and-digital-infrastructure'
    union all select o.id, 2, m.id from service o, market m where o.slug = 'digital-engineering-and-bim' and m.slug = 'transport-and-mobility'
    union all select o.id, 3, m.id from service o, market m where o.slug = 'digital-engineering-and-bim' and m.slug = 'research-and-emerging-technologies';

insert into service (
    id, slug, name, category, tagline, description, image_url
) values (
    nextval('service_id_seq'),
    'sustainability-and-resilience',
    'Sustainability & Resilience',
    'PLANNING_AND_SUSTAINABILITY',
    'Lower carbon now, and still standing under the next climate',
    'Sustainable design and climate resilience treated as one brief: low-carbon structural schemes, material efficiency, energy and resource optimisation, and adaptation for the conditions an asset will actually see. Decisions are reported with the numbers behind them, including the ones that do not flatter the scheme.',
    NULL
);
insert into service_capability (service_id, position, capability)
    select o.id, 0, 'Sustainable design' from service o where o.slug = 'sustainability-and-resilience'
    union all select o.id, 1, 'Climate resilience' from service o where o.slug = 'sustainability-and-resilience'
    union all select o.id, 2, 'Low-carbon engineering' from service o where o.slug = 'sustainability-and-resilience'
    union all select o.id, 3, 'Material efficiency' from service o where o.slug = 'sustainability-and-resilience'
    union all select o.id, 4, 'Energy and resource optimisation' from service o where o.slug = 'sustainability-and-resilience'
    union all select o.id, 5, 'Lifecycle thinking' from service o where o.slug = 'sustainability-and-resilience';
insert into service_market (service_id, position, market_id)
    select o.id, 0, m.id from service o, market m where o.slug = 'sustainability-and-resilience' and m.slug = 'climate-and-sustainability'
    union all select o.id, 1, m.id from service o, market m where o.slug = 'sustainability-and-resilience' and m.slug = 'buildings'
    union all select o.id, 2, m.id from service o, market m where o.slug = 'sustainability-and-resilience' and m.slug = 'cities-and-communities'
    union all select o.id, 3, m.id from service o, market m where o.slug = 'sustainability-and-resilience' and m.slug = 'water-and-environment'
    union all select o.id, 4, m.id from service o, market m where o.slug = 'sustainability-and-resilience' and m.slug = 'energy';

insert into service (
    id, slug, name, category, tagline, description, image_url
) values (
    nextval('service_id_seq'),
    'project-and-construction-advisory',
    'Project & Construction Advisory',
    'ADVISORY',
    'A second opinion with the authority to change the scheme',
    'Design management, technical due diligence, value engineering, peer and constructability review, and the construction engineering support that keeps a site moving. We are explicit about which findings are risks to price and which are reasons to stop.',
    NULL
);
insert into service_capability (service_id, position, capability)
    select o.id, 0, 'Design management' from service o where o.slug = 'project-and-construction-advisory'
    union all select o.id, 1, 'Technical due diligence' from service o where o.slug = 'project-and-construction-advisory'
    union all select o.id, 2, 'Value engineering' from service o where o.slug = 'project-and-construction-advisory'
    union all select o.id, 3, 'Peer review' from service o where o.slug = 'project-and-construction-advisory'
    union all select o.id, 4, 'Constructability review' from service o where o.slug = 'project-and-construction-advisory'
    union all select o.id, 5, 'Construction engineering and site technical support' from service o where o.slug = 'project-and-construction-advisory';
insert into service_market (service_id, position, market_id)
    select o.id, 0, m.id from service o, market m where o.slug = 'project-and-construction-advisory' and m.slug = 'buildings'
    union all select o.id, 1, m.id from service o, market m where o.slug = 'project-and-construction-advisory' and m.slug = 'transport-and-mobility'
    union all select o.id, 2, m.id from service o, market m where o.slug = 'project-and-construction-advisory' and m.slug = 'energy'
    union all select o.id, 3, m.id from service o, market m where o.slug = 'project-and-construction-advisory' and m.slug = 'industrial-and-manufacturing'
    union all select o.id, 4, m.id from service o, market m where o.slug = 'project-and-construction-advisory' and m.slug = 'data-centers-and-digital-infrastructure';

insert into service (
    id, slug, name, category, tagline, description, image_url
) values (
    nextval('service_id_seq'),
    'research-innovation-and-training',
    'Research, Innovation & Training',
    'RESEARCH_AND_INNOVATION',
    'Answering the questions a project raises, then teaching the answer',
    'Applied engineering research and advanced structural studies, run with the universities and institutes we publish alongside. Emerging materials and methods are trialled on live work, written up, and taught back to our own teams and to our clients — including the attempts that failed.',
    NULL
);
insert into service_capability (service_id, position, capability)
    select o.id, 0, 'Applied engineering research' from service o where o.slug = 'research-innovation-and-training'
    union all select o.id, 1, 'Advanced structural studies' from service o where o.slug = 'research-innovation-and-training'
    union all select o.id, 2, 'Emerging materials and technologies' from service o where o.slug = 'research-innovation-and-training'
    union all select o.id, 3, 'Technical publications' from service o where o.slug = 'research-innovation-and-training'
    union all select o.id, 4, 'Professional training' from service o where o.slug = 'research-innovation-and-training'
    union all select o.id, 5, 'University and industry collaboration' from service o where o.slug = 'research-innovation-and-training';
insert into service_market (service_id, position, market_id)
    select o.id, 0, m.id from service o, market m where o.slug = 'research-innovation-and-training' and m.slug = 'research-and-emerging-technologies'
    union all select o.id, 1, m.id from service o, market m where o.slug = 'research-innovation-and-training' and m.slug = 'climate-and-sustainability'
    union all select o.id, 2, m.id from service o, market m where o.slug = 'research-innovation-and-training' and m.slug = 'healthcare-and-science'
    union all select o.id, 3, m.id from service o, market m where o.slug = 'research-innovation-and-training' and m.slug = 'buildings';

--rollback delete from service where slug in ('structural-engineering', 'civil-and-infrastructure-engineering', 'geotechnical-and-foundation-engineering', 'architecture-and-integrated-building-design', 'building-services-mep', 'structural-assessment-and-retrofitting', 'digital-engineering-and-bim', 'sustainability-and-resilience', 'project-and-construction-advisory', 'research-innovation-and-training');
