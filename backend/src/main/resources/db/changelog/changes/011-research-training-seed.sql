--liquibase formatted sql

--  The research programmes and training courses from
--  packages/shared/data/research.ts, so a fresh database serves the same
--  /research-and-training the mock repository does and the page renders
--  identically either side of NEXT_PUBLIC_CONTENT_SOURCE.
--
--  Inserted in array order: both services list with Sort.by("id"), and the
--  sequence hands ids out in insert order, so the display order survives.
--
--  Generated from that file rather than typed out, so the two cannot disagree.
--  Regenerating it changes the checksum of an applied changeSet, which
--  Liquibase treats as an error — add a new changeSet instead, or drop the
--  database.
--
--  Child rows resolve their owner by slug, so no literal id has to stay in
--  step with a sequence. Neither carries an image_url: the mock has none
--  either, so the UI renders the same gradient placeholder from both sources.
--
--  Seed data, not reference data: spring.liquibase.contexts=!seed skips it.

--changeset mukit09:011-01-seed-research-programmes contextFilter:seed
--comment: 8 research programmes, their partners and their outputs

insert into research_programme (
    id, slug, title, theme, status, summary, started_year, lead_name, lead_role
) values (
    nextval('research_programme_id_seq'),
    'low-carbon-concrete-mixes',
    'Low-carbon concrete for structural frames',
    'MATERIALS',
    'FIELD_TRIAL',
    'Cement replacement rates above 60 per cent are achievable on paper and rarely accepted on site. We are building the test evidence that lets a specifier sign one off.',
    2023,
    'Dr Farhana Kabir',
    'Principal Materials Engineer'
);
insert into research_programme_partner (programme_id, position, partner)
    select o.id, 0, 'Bangladesh University of Engineering and Technology' from research_programme o where o.slug = 'low-carbon-concrete-mixes'
    union all select o.id, 1, 'Imperial College London' from research_programme o where o.slug = 'low-carbon-concrete-mixes'
    union all select o.id, 2, 'Two contractors, unnamed until publication' from research_programme o where o.slug = 'low-carbon-concrete-mixes';
insert into research_programme_output (programme_id, position, output)
    select o.id, 0, '412 cube tests across nine mix designs' from research_programme o where o.slug = 'low-carbon-concrete-mixes'
    union all select o.id, 1, 'A specification clause adopted on three live projects' from research_programme o where o.slug = 'low-carbon-concrete-mixes'
    union all select o.id, 2, 'Open dataset of 28- and 56-day strength results' from research_programme o where o.slug = 'low-carbon-concrete-mixes';

insert into research_programme (
    id, slug, title, theme, status, summary, started_year, lead_name, lead_role
) values (
    nextval('research_programme_id_seq'),
    'flood-resilient-housing',
    'Flood-resilient housing for delta settlements',
    'RESILIENCE',
    'ACTIVE',
    'What a household can afford and what a flood model recommends are usually different buildings. This programme looks for the overlap, at plot scale rather than city scale.',
    2024,
    'Tanvir Hossain',
    'Resilience Lead'
);
insert into research_programme_partner (programme_id, position, partner)
    select o.id, 0, 'Delta Coalition' from research_programme o where o.slug = 'flood-resilient-housing'
    union all select o.id, 1, 'Three municipal authorities' from research_programme o where o.slug = 'flood-resilient-housing';
insert into research_programme_output (programme_id, position, output)
    select o.id, 0, 'Field survey of 620 households after two monsoon seasons' from research_programme o where o.slug = 'flood-resilient-housing'
    union all select o.id, 1, 'A costed plinth-and-frame detail set, published free to use' from research_programme o where o.slug = 'flood-resilient-housing';

insert into research_programme (
    id, slug, title, theme, status, summary, started_year, lead_name, lead_role
) values (
    nextval('research_programme_id_seq'),
    'operational-carbon-in-use',
    'The gap between designed and measured energy use',
    'CLIMATE_AND_CARBON',
    'PUBLISHED',
    'We metered 48 buildings we designed ourselves. On average they used 34 per cent more energy than the model predicted, and we can now say which assumptions caused it.',
    2021,
    'Dr Meera Raghunathan',
    'Head of Building Performance'
);
insert into research_programme_partner (programme_id, position, partner)
    select o.id, 0, 'Chartered Institution of Building Services Engineers' from research_programme o where o.slug = 'operational-carbon-in-use';
insert into research_programme_output (programme_id, position, output)
    select o.id, 0, 'Peer-reviewed paper in Building Research and Information' from research_programme o where o.slug = 'operational-carbon-in-use'
    union all select o.id, 1, 'Revised internal modelling guidance, now mandatory on our projects' from research_programme o where o.slug = 'operational-carbon-in-use'
    union all select o.id, 2, 'Anonymised metering dataset for all 48 buildings' from research_programme o where o.slug = 'operational-carbon-in-use';

insert into research_programme (
    id, slug, title, theme, status, summary, started_year, lead_name, lead_role
) values (
    nextval('research_programme_id_seq'),
    'bamboo-as-a-structural-material',
    'Engineered bamboo as a structural material',
    'MATERIALS',
    'ACTIVE',
    'Bamboo has been built with for centuries and codified almost nowhere. We are producing the characteristic values a structural engineer needs to use it without a waiver.',
    2025,
    'Rezwana Alam',
    'Senior Structural Engineer'
);
insert into research_programme_partner (programme_id, position, partner)
    select o.id, 0, 'Asian Institute of Technology' from research_programme o where o.slug = 'bamboo-as-a-structural-material'
    union all select o.id, 1, 'INBAR' from research_programme o where o.slug = 'bamboo-as-a-structural-material';
insert into research_programme_output (programme_id, position, output)
    select o.id, 0, 'Bending and shear test programme, 180 specimens completed' from research_programme o where o.slug = 'bamboo-as-a-structural-material';

insert into research_programme (
    id, slug, title, theme, status, summary, started_year, lead_name, lead_role
) values (
    nextval('research_programme_id_seq'),
    'heat-in-informal-settlements',
    'Cooling informal settlements without air conditioning',
    'CLIMATE_AND_CARBON',
    'FIELD_TRIAL',
    'Indoor temperatures in corrugated-roof housing regularly pass 40°C. We are measuring which of the cheap interventions — coatings, ventilation, shading — actually move the number.',
    2024,
    'Dr Sadia Chowdhury',
    'Environmental Design Lead'
);
insert into research_programme_partner (programme_id, position, partner)
    select o.id, 0, 'Two community organisations' from research_programme o where o.slug = 'heat-in-informal-settlements'
    union all select o.id, 1, 'University of Melbourne' from research_programme o where o.slug = 'heat-in-informal-settlements';
insert into research_programme_output (programme_id, position, output)
    select o.id, 0, 'Continuous monitoring in 90 dwellings across two hot seasons' from research_programme o where o.slug = 'heat-in-informal-settlements'
    union all select o.id, 1, 'Interim finding: roof coatings alone under-perform their marketing by half' from research_programme o where o.slug = 'heat-in-informal-settlements';

insert into research_programme (
    id, slug, title, theme, status, summary, started_year, lead_name, lead_role
) values (
    nextval('research_programme_id_seq'),
    'pedestrian-first-street-design',
    'Pedestrian-first street design in dense cities',
    'MOBILITY',
    'ACTIVE',
    'Street capacity is still measured in vehicles. We are testing whether counting people instead changes which schemes get funded — using observed counts, not modelled ones.',
    2023,
    'Imran Siddique',
    'Transport Planning Lead'
);
insert into research_programme_partner (programme_id, position, partner)
    select o.id, 0, 'Institute for Transportation and Development Policy' from research_programme o where o.slug = 'pedestrian-first-street-design';
insert into research_programme_output (programme_id, position, output)
    select o.id, 0, 'Observed counts at 46 junctions across four cities' from research_programme o where o.slug = 'pedestrian-first-street-design'
    union all select o.id, 1, 'An open scoring method for comparing street schemes' from research_programme o where o.slug = 'pedestrian-first-street-design';

insert into research_programme (
    id, slug, title, theme, status, summary, started_year, lead_name, lead_role
) values (
    nextval('research_programme_id_seq'),
    'digital-twins-for-asset-maintenance',
    'What a digital twin is actually worth in maintenance',
    'DIGITAL_AND_DATA',
    'PUBLISHED',
    'Twins are sold on avoided downtime. We tracked six instrumented assets for three years to find out where the savings were real and where the sensors were the expense.',
    2022,
    'Nusrat Jahan',
    'Digital Engineering Lead'
);
insert into research_programme_partner (programme_id, position, partner)
    select o.id, 0, 'Two utility clients' from research_programme o where o.slug = 'digital-twins-for-asset-maintenance';
insert into research_programme_output (programme_id, position, output)
    select o.id, 0, 'Paper at the European Conference on Product and Process Modelling' from research_programme o where o.slug = 'digital-twins-for-asset-maintenance'
    union all select o.id, 1, 'A decision tool for deciding whether to instrument an asset at all' from research_programme o where o.slug = 'digital-twins-for-asset-maintenance';

insert into research_programme (
    id, slug, title, theme, status, summary, started_year, lead_name, lead_role
) values (
    nextval('research_programme_id_seq'),
    'reuse-of-structural-steel',
    'Reclaiming structural steel for reuse',
    'MATERIALS',
    'FIELD_TRIAL',
    'Reusing a steel section is cheaper in carbon than recycling it and harder in paperwork. The blocker is testing and traceability, so that is what this programme is building.',
    2024,
    'Dr Farhana Kabir',
    'Principal Materials Engineer'
);
insert into research_programme_partner (programme_id, position, partner)
    select o.id, 0, 'Steel Construction Institute' from research_programme o where o.slug = 'reuse-of-structural-steel'
    union all select o.id, 1, 'One demolition contractor' from research_programme o where o.slug = 'reuse-of-structural-steel';
insert into research_programme_output (programme_id, position, output)
    select o.id, 0, 'A reclaimed-steel testing protocol, trialled on two demolitions' from research_programme o where o.slug = 'reuse-of-structural-steel'
    union all select o.id, 1, 'First reuse of 41 tonnes of reclaimed sections on a live SDRS project' from research_programme o where o.slug = 'reuse-of-structural-steel';

--changeset mukit09:011-02-seed-training-courses contextFilter:seed
--comment: 8 training courses and their outcomes

insert into training_course (
    id, slug, title, discipline, format, level, duration, summary, next_starts_at
) values (
    nextval('training_course_id_seq'),
    'whole-life-carbon-assessment',
    'Whole life carbon assessment',
    'Sustainability',
    'HYBRID',
    'INTERMEDIATE',
    '3 days',
    'Build a whole life carbon assessment from a real project''s drawings and quantities, then defend the assumptions behind it.',
    date '2026-10-19'
);
insert into training_course_outcome (course_id, position, outcome)
    select o.id, 0, 'Set a study boundary you can justify to a verifier' from training_course o where o.slug = 'whole-life-carbon-assessment'
    union all select o.id, 1, 'Work from quantities rather than benchmarks where the data allows' from training_course o where o.slug = 'whole-life-carbon-assessment'
    union all select o.id, 2, 'Report results so that a client can act on them' from training_course o where o.slug = 'whole-life-carbon-assessment';

insert into training_course (
    id, slug, title, discipline, format, level, duration, summary, next_starts_at
) values (
    nextval('training_course_id_seq'),
    'structural-design-for-reuse',
    'Structural design for disassembly and reuse',
    'Structural engineering',
    'IN_PERSON',
    'ADVANCED',
    '2 days',
    'Design a frame that can be taken apart. Covers connection choice, tolerance, and the record-keeping that makes a second life possible.',
    date '2026-11-09'
);
insert into training_course_outcome (course_id, position, outcome)
    select o.id, 0, 'Choose connections that survive being undone' from training_course o where o.slug = 'structural-design-for-reuse'
    union all select o.id, 1, 'Specify the material passport a future engineer will need' from training_course o where o.slug = 'structural-design-for-reuse'
    union all select o.id, 2, 'Price the premium honestly against the carbon saved' from training_course o where o.slug = 'structural-design-for-reuse';

insert into training_course (
    id, slug, title, discipline, format, level, duration, summary, next_starts_at
) values (
    nextval('training_course_id_seq'),
    'flood-risk-fundamentals',
    'Flood risk fundamentals',
    'Water and resilience',
    'ONLINE',
    'INTRODUCTORY',
    '6 weeks, part time',
    'How flood risk is assessed, what the maps do and do not tell you, and which design responses are proportionate at each level of risk.',
    date '2026-10-05'
);
insert into training_course_outcome (course_id, position, outcome)
    select o.id, 0, 'Read a flood map without over-reading it' from training_course o where o.slug = 'flood-risk-fundamentals'
    union all select o.id, 1, 'Distinguish fluvial, pluvial and coastal mechanisms in a brief' from training_course o where o.slug = 'flood-risk-fundamentals'
    union all select o.id, 2, 'Select a resilience strategy suited to the return period' from training_course o where o.slug = 'flood-risk-fundamentals';

insert into training_course (
    id, slug, title, discipline, format, level, duration, summary, next_starts_at
) values (
    nextval('training_course_id_seq'),
    'computational-design-with-python',
    'Computational design with Python',
    'Digital',
    'ONLINE',
    'INTRODUCTORY',
    '8 weeks, part time',
    'For engineers with no programming background. Automate the parts of your own workflow that are currently done by hand in a spreadsheet.',
    date '2026-10-12'
);
insert into training_course_outcome (course_id, position, outcome)
    select o.id, 0, 'Read and modify an existing analysis script' from training_course o where o.slug = 'computational-design-with-python'
    union all select o.id, 1, 'Automate a repetitive checking task end to end' from training_course o where o.slug = 'computational-design-with-python'
    union all select o.id, 2, 'Know when a script is the wrong answer' from training_course o where o.slug = 'computational-design-with-python';

insert into training_course (
    id, slug, title, discipline, format, level, duration, summary, next_starts_at
) values (
    nextval('training_course_id_seq'),
    'passive-cooling-in-hot-humid-climates',
    'Passive cooling in hot and humid climates',
    'Environmental design',
    'HYBRID',
    'INTERMEDIATE',
    '4 days',
    'Orientation, mass, shading and air movement, tested against measured data from our own monitoring programmes rather than textbook cases.',
    date '2026-11-23'
);
insert into training_course_outcome (course_id, position, outcome)
    select o.id, 0, 'Sequence passive measures before reaching for plant' from training_course o where o.slug = 'passive-cooling-in-hot-humid-climates'
    union all select o.id, 1, 'Model comfort in humidity, not just dry-bulb temperature' from training_course o where o.slug = 'passive-cooling-in-hot-humid-climates'
    union all select o.id, 2, 'Explain the limits of passive design to a client' from training_course o where o.slug = 'passive-cooling-in-hot-humid-climates';

insert into training_course (
    id, slug, title, discipline, format, level, duration, summary, next_starts_at
) values (
    nextval('training_course_id_seq'),
    'leading-multidisciplinary-teams',
    'Leading multidisciplinary design teams',
    'Leadership',
    'IN_PERSON',
    'ADVANCED',
    '2 days',
    'Running a team where you are not the expert in most of the room. Written for engineers moving into project leadership.',
    date '2026-12-07'
);
insert into training_course_outcome (course_id, position, outcome)
    select o.id, 0, 'Chair a design review that surfaces disagreement early' from training_course o where o.slug = 'leading-multidisciplinary-teams'
    union all select o.id, 1, 'Sequence decisions so late changes stay affordable' from training_course o where o.slug = 'leading-multidisciplinary-teams'
    union all select o.id, 2, 'Give technical feedback across a discipline you do not practise' from training_course o where o.slug = 'leading-multidisciplinary-teams';

insert into training_course (
    id, slug, title, discipline, format, level, duration, summary, next_starts_at
) values (
    nextval('training_course_id_seq'),
    'geotechnical-site-investigation',
    'Reading a site investigation report',
    'Geotechnics',
    'ONLINE',
    'INTRODUCTORY',
    '2 weeks, part time',
    'What a ground investigation actually establishes, how to spot the gaps in one, and what to ask for before you design a foundation on it.',
    date '2026-10-26'
);
insert into training_course_outcome (course_id, position, outcome)
    select o.id, 0, 'Interpret borehole logs and in-situ test results' from training_course o where o.slug = 'geotechnical-site-investigation'
    union all select o.id, 1, 'Identify the ground risk a report has left open' from training_course o where o.slug = 'geotechnical-site-investigation'
    union all select o.id, 2, 'Scope a supplementary investigation proportionately' from training_course o where o.slug = 'geotechnical-site-investigation';

insert into training_course (
    id, slug, title, discipline, format, level, duration, summary, next_starts_at
) values (
    nextval('training_course_id_seq'),
    'post-occupancy-evaluation',
    'Post-occupancy evaluation in practice',
    'Building performance',
    'HYBRID',
    'INTERMEDIATE',
    '3 days',
    'How to go back to a finished building and find out what it really does — metering, surveys, and telling a client something they did not want to hear.',
    date '2027-01-18'
);
insert into training_course_outcome (course_id, position, outcome)
    select o.id, 0, 'Design a metering strategy before handover, not after' from training_course o where o.slug = 'post-occupancy-evaluation'
    union all select o.id, 1, 'Run occupant surveys that produce usable data' from training_course o where o.slug = 'post-occupancy-evaluation'
    union all select o.id, 2, 'Close the loop into the next project''s brief' from training_course o where o.slug = 'post-occupancy-evaluation';
