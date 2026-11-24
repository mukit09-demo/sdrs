--liquibase formatted sql

--  Takes the nine articles 002-news-seed.sql inserted back out. The newsroom
--  starts empty and is filled from the CMS; the bundled articles were dummy
--  copy, not content.
--
--  002 stays in the changelog, for reference and because an applied changeSet
--  is never edited or removed. So on a fresh database with the `seed` context
--  002 inserts them and this deletes them again; without it, this deletes
--  nothing. No contextFilter here on purpose, so either way the result is an
--  empty newsroom.
--
--  Matched by slug, so an article an editor has since created under a different
--  slug is left alone. Body paragraphs and tags go with each row through the
--  ON DELETE CASCADE foreign keys from 001.

--changeset mukit09:012-01-remove-news-seed
--comment: Delete the nine seeded news articles
delete from news_article where slug in (
    'kai-tak-sports-park-opens',
    'data-centre-water-use-report',
    'nusantara-spatial-framework',
    'porthcawl-scheme-wins-award',
    'retrofit-first-policy-briefing',
    'uheat-expands-to-fifty-cities',
    'grid-connection-queue-analysis',
    'sdrs-journal-2026-issue-one',
    'early-careers-intake-2027'
);
--rollback select 1;
