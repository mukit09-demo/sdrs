import { adminContent as content } from "@sdrs/shared/content";
import type {
  Article,
  ArticleCategory,
  CareerLevel,
  EmploymentType,
  JobOpeningDraft,
  JobStatus,
  Market,
  Project,
  ResearchProgramme,
  ResearchStatus,
  ResearchTheme,
  Service,
  ServiceCategory,
  TrainingCourse,
  TrainingFormat,
  TrainingLevel,
} from "@sdrs/shared/types/content";
import {
  type FieldSpec,
  type FieldValues,
  STAT_COLUMNS,
  group,
  list,
  num,
  type ScalarSpec,
  stats,
  statsToValues,
  str,
} from "./fields";
import { usersCollection } from "./users.collection";
import type { UserRole } from "@/types/user";

/**
 * The registry the whole admin is built from.
 *
 * Each entry says what an entity's form looks like, how to list it, how to load
 * it into that form and how to save it. The admin's list and form pages are
 * generic over this, so another collection is one descriptor here — the same
 * bargain `mappers.ts` strikes for cards.
 *
 * Domain types stay inside these descriptors on purpose: the pages deal only in
 * `AdminRow` and `FieldValues`, so nothing in `src/app` has to know what
 * a `Market` is.
 */

/**
 * A refusal the operator should read, as opposed to a bug.
 *
 * `admin.action.ts` surfaces the message verbatim; anything else that throws is
 * logged and reported as a generic failure. That split matters for accounts,
 * where "this is the only admin account" is the whole point of the error and a
 * generic "could not save" would be useless.
 */
export class SaveRejected extends Error {
  constructor(message: string) {
    super(message);
    this.name = "SaveRejected";
  }
}

/** One line in a collection's list table. */
export interface AdminRow {
  id: string;
  title: string;
  /** Secondary facts, rendered as a dot-separated row. */
  meta: string[];
  /**
   * An ISO-8601 instant to show beside the row, rendered in the operator's own
   * time zone.
   *
   * Separate from `meta` because `meta` is strings the server has already
   * formatted, and a zone-dependent string formatted on the server is the
   * container's zone rather than the reader's. This stays raw so `LocalTime`
   * can format it in the browser.
   */
  instant?: string;
  /**
   * A block of prose shown under the row, for a collection whose entries are
   * read in the list rather than opened. Only the inbox uses it: an enquiry has
   * no edit page to read the message on, so the list is the only place it can
   * appear.
   */
  body?: string;
}

interface AdminCollectionBase {
  /** URL segment and store key. */
  name: string;
  label: string;
  singular: string;
  /** One line explaining what the collection is, shown above its table. */
  description: string;
  /**
   * Restricted to `admin` accounts. Hides the collection from an editor's nav
   * and dashboard — but the methods below still call `requireAdmin()` themselves,
   * because hiding a link is not access control.
   */
  adminOnly?: boolean;

  list(): Promise<AdminRow[]>;
}

/** A collection with a form behind it — every content collection, and accounts. */
export interface EditableCollection extends AdminCollectionBase {
  readOnly?: false;
  fields: FieldSpec[];

  /** Form defaults for an existing entity, or `null` when there is no such id. */
  values(id: string): Promise<FieldValues | null>;
  /**
   * Upserts, returning the saved id. `previousId` is passed when editing, so
   * changing a slug moves the entity rather than leaving the old one behind.
   */
  save(values: FieldValues, previousId?: string): Promise<string>;
  remove(id: string): Promise<void>;
}

/**
 * A collection that can only be listed — the enquiry inbox.
 *
 * It has no `fields`, `values`, `save` or `remove` rather than stubs that
 * throw, which makes `AdminCollection` a discriminated union and turns every
 * write path into a compile error until it narrows on `readOnly`. That is the
 * point: the generic form and delete paths are shared by every collection, so
 * "this one cannot be written" has to be something the compiler enforces and
 * not a convention the next descriptor forgets.
 */
export interface ReadOnlyCollection extends AdminCollectionBase {
  readOnly: true;
}

export type AdminCollection = EditableCollection | ReadOnlyCollection;

// --- Shared field fragments ------------------------------------------------

const SLUG_PATTERN = /^[a-z0-9]+(?:-[a-z0-9]+)*$/;
const DATE_PATTERN = /^\d{4}-\d{2}-\d{2}$/;

/** The slug is the URL segment, so it is also the entity's id. */
function slugField(hint: string): ScalarSpec {
  return {
    name: "slug",
    label: "Slug",
    kind: "text",
    required: true,
    maxLength: 80,
    hint,
    refine: (value) =>
      SLUG_PATTERN.test(value)
        ? undefined
        : "Use lowercase letters, numbers and single hyphens, e.g. offshore-wind.",
  };
}

function dateField(
  name: string,
  label: string,
  { required = true, hint }: { required?: boolean; hint?: string } = {},
): ScalarSpec {
  return {
    name,
    label,
    kind: "text",
    required,
    hint: hint ?? "YYYY-MM-DD",
    // An optional date has to accept blank, or clearing it is impossible.
    refine: (value) =>
      (!required && value.trim() === "") ||
      (DATE_PATTERN.test(value) && !Number.isNaN(Date.parse(value)))
        ? undefined
        : "Enter a date as YYYY-MM-DD.",
  };
}

function selectField(
  name: string,
  label: string,
  options: readonly string[],
): ScalarSpec {
  return { name, label, kind: "select", required: true, options };
}

/** Services, projects and articles store only a URL; the UI derives the rest. */
function imageUrlField(): ScalarSpec {
  return {
    name: "imageUrl",
    label: "Image URL",
    kind: "text",
    maxLength: 600,
    hint: "The image on S3. Leave blank to use the generated gradient placeholder.",
  };
}

function statsField(): FieldSpec {
  return {
    kind: "rows",
    name: "stats",
    label: "Statistics",
    hint: "Headline figures. Value and label are required; unit is optional.",
    columns: STAT_COLUMNS,
  };
}

function linesField(
  name: string,
  label: string,
  hint: string,
  required = false,
): FieldSpec {
  return { kind: "lines", name, label, hint, required };
}

// These mirror the unions in `@sdrs/shared/types/content`. TypeScript checks they stay
// in step: each list is declared as the union's members, so adding a case to the
// type without adding it here fails to compile.
const SERVICE_CATEGORIES: readonly ServiceCategory[] = [
  "Advisory",
  "Design & Engineering",
  "Digital",
  "Planning & Sustainability",
  "Research & Innovation",
];

const ARTICLE_CATEGORIES: readonly ArticleCategory[] = [
  "Press release",
  "Insight",
  "Award",
  "Report",
  "Event",
];

const EMPLOYMENT_TYPES: readonly EmploymentType[] = [
  "Full time",
  "Part time",
  "Contract",
];

const CAREER_LEVELS: readonly CareerLevel[] = [
  "Graduate",
  "Experienced",
  "Senior",
  "Leadership",
];

/**
 * Order matters twice over: it is what a new vacancy's select defaults to, and
 * `asOption` falls back to the first entry for an unrecognised value. "Draft"
 * leads so that neither a fresh form nor a bad submission can publish a role by
 * accident — going live has to be a deliberate choice.
 */
const JOB_STATUSES: readonly JobStatus[] = ["Draft", "Open", "Closed"];

const RESEARCH_THEMES: readonly ResearchTheme[] = [
  "Climate and carbon",
  "Materials",
  "Resilience",
  "Mobility",
  "Digital and data",
];

const RESEARCH_STATUSES: readonly ResearchStatus[] = ["Active", "Field trial", "Published"];

const TRAINING_FORMATS: readonly TrainingFormat[] = ["In person", "Online", "Hybrid"];

const TRAINING_LEVELS: readonly TrainingLevel[] = ["Introductory", "Intermediate", "Advanced"];

/** Narrows a submitted select value back to its union, falling back to the first option. */
function asOption<T extends string>(value: string, options: readonly T[]): T {
  return options.includes(value as T) ? (value as T) : options[0];
}

// --- Markets ---------------------------------------------------------------

const markets: AdminCollection = {
  name: "markets",
  label: "Markets",
  singular: "market",
  description: "The sectors the practice works across, at /markets.",
  fields: [
    slugField("Becomes the URL: /markets/<slug>."),
    { name: "name", label: "Name", kind: "text", required: true, maxLength: 80 },
    {
      name: "tagline",
      label: "Tagline",
      kind: "text",
      required: true,
      maxLength: 200,
      hint: "One line, used on cards and under the hero.",
    },
    {
      name: "description",
      label: "Description",
      kind: "textarea",
      required: true,
      minLength: 40,
    },
    {
      name: "filmUrl",
      label: "Film URL",
      kind: "text",
      required: true,
      maxLength: 600,
      hint: "An MP4 or WebM, e.g. /video/markets/energy.webm. The market's only visual — there is no image.",
    },
    linesField(
      "capabilities",
      "Capabilities",
      "What the practice actually does in this market — one per line.",
      true,
    ),
    statsField(),
  ],

  async list() {
    const entities = await content.listMarkets();
    return entities.map((market) => ({
      id: market.slug,
      title: market.name,
      meta: [market.tagline, `${market.capabilities.length} capabilities`],
    }));
  },

  async values(id) {
    const market = await content.getMarket(id);
    if (!market) return null;

    return {
      slug: market.slug,
      name: market.name,
      tagline: market.tagline,
      description: market.description,
      filmUrl: market.filmUrl,
      capabilities: market.capabilities,
      stats: statsToValues(market.stats),
    };
  },

  async save(values, previousId) {
    const market: Market = {
      slug: str(values, "slug"),
      name: str(values, "name"),
      tagline: str(values, "tagline"),
      description: str(values, "description"),
      filmUrl: str(values, "filmUrl"),
      capabilities: list(values, "capabilities"),
      stats: stats(values, "stats"),
    };

    await content.saveMarket(market);
    await removeRenamed(previousId, market.slug, content.deleteMarket);
    return market.slug;
  },

  remove(id) {
    return content.deleteMarket(id);
  },
};

// --- Services --------------------------------------------------------------

const services: AdminCollection = {
  name: "services",
  label: "Services",
  singular: "service",
  description: "What the practice offers clients, at /services.",
  fields: [
    slugField("Becomes the URL: /services/<slug>."),
    { name: "name", label: "Name", kind: "text", required: true, maxLength: 80 },
    selectField("category", "Category", SERVICE_CATEGORIES),
    {
      name: "tagline",
      label: "Tagline",
      kind: "text",
      required: true,
      maxLength: 200,
    },
    {
      name: "description",
      label: "Description",
      kind: "textarea",
      required: true,
      minLength: 40,
    },
    imageUrlField(),
    linesField(
      "capabilities",
      "Capabilities",
      "The specialisms this service covers — one per line.",
      true,
    ),
    linesField(
      "relatedMarketSlugs",
      "Related market slugs",
      "One market slug per line. Decides which market pages list this service.",
    ),
  ],

  async list() {
    const entities = await content.listServices();
    return entities.map((service) => ({
      id: service.slug,
      title: service.name,
      meta: [service.category, `${service.capabilities.length} capabilities`],
    }));
  },

  async values(id) {
    const service = await content.getService(id);
    if (!service) return null;

    return {
      slug: service.slug,
      name: service.name,
      category: service.category,
      tagline: service.tagline,
      description: service.description,
      imageUrl: service.imageUrl ?? "",
      capabilities: service.capabilities,
      relatedMarketSlugs: service.relatedMarketSlugs,
    };
  },

  async save(values, previousId) {
    const imageUrl = str(values, "imageUrl");
    const service: Service = {
      slug: str(values, "slug"),
      name: str(values, "name"),
      category: asOption(str(values, "category"), SERVICE_CATEGORIES),
      tagline: str(values, "tagline"),
      description: str(values, "description"),
      ...(imageUrl ? { imageUrl } : {}),
      capabilities: list(values, "capabilities"),
      relatedMarketSlugs: list(values, "relatedMarketSlugs"),
    };

    await content.saveService(service);
    await removeRenamed(previousId, service.slug, content.deleteService);
    return service.slug;
  },

  remove(id) {
    return content.deleteService(id);
  },
};

// --- Projects --------------------------------------------------------------

const projects: AdminCollection = {
  name: "projects",
  label: "Projects",
  singular: "project",
  description: "Work delivered with clients, at /projects.",
  fields: [
    slugField("Becomes the URL: /projects/<slug>."),
    { name: "title", label: "Title", kind: "text", required: true, maxLength: 160 },
    {
      kind: "group",
      name: "location",
      label: "Location",
      fields: [
        { name: "city", label: "City", kind: "text", maxLength: 80 },
        {
          name: "country",
          label: "Country",
          kind: "text",
          required: true,
          maxLength: 80,
        },
      ],
    },
    {
      name: "year",
      label: "Year",
      kind: "number",
      required: true,
      hint: "Completion or delivery year. Also sorts the index.",
    },
    { name: "client", label: "Client", kind: "text", required: true, maxLength: 160 },
    linesField(
      "marketSlugs",
      "Market slugs",
      "One per line, each an existing market. Drives the market filter on /projects and the project list on each market page.",
      true,
    ),
    linesField("serviceSlugs", "Service slugs", "One per line."),
    {
      name: "summary",
      label: "Summary",
      kind: "textarea",
      required: true,
      maxLength: 400,
      hint: "Shown on cards.",
    },
    {
      name: "description",
      label: "Description",
      kind: "textarea",
      required: true,
      minLength: 40,
    },
    imageUrlField(),
    statsField(),
    linesField("highlights", "Highlights", "One per line."),
  ],

  async list() {
    const entities = await content.listProjects();
    return entities.map((project) => ({
      id: project.slug,
      title: project.title,
      meta: [
        [project.location.city, project.location.country].filter(Boolean).join(", "),
        String(project.year),
        project.client,
      ],
    }));
  },

  async values(id) {
    const project = await content.getProject(id);
    if (!project) return null;

    return {
      slug: project.slug,
      title: project.title,
      location: {
        city: project.location.city ?? "",
        country: project.location.country,
      },
      year: project.year,
      client: project.client,
      marketSlugs: project.marketSlugs,
      serviceSlugs: project.serviceSlugs,
      summary: project.summary,
      description: project.description,
      imageUrl: project.imageUrl ?? "",
      stats: statsToValues(project.stats),
      highlights: project.highlights,
    };
  },

  async save(values, previousId) {
    const location = group(values, "location");
    const imageUrl = str(values, "imageUrl");
    const project: Project = {
      slug: str(values, "slug"),
      title: str(values, "title"),
      location: {
        ...(location.city ? { city: location.city } : {}),
        country: location.country ?? "",
      },
      year: num(values, "year"),
      client: str(values, "client"),
      marketSlugs: list(values, "marketSlugs"),
      serviceSlugs: list(values, "serviceSlugs"),
      summary: str(values, "summary"),
      description: str(values, "description"),
      ...(imageUrl ? { imageUrl } : {}),
      stats: stats(values, "stats"),
      highlights: list(values, "highlights"),
    };

    // project_market references market by key, so the API refuses a slug that
    // names no market. Refuse it here too, with a message the editor can act on.
    const known = new Set((await content.listMarkets()).map((market) => market.slug));
    const unknown = project.marketSlugs.filter((slug) => !known.has(slug));
    if (unknown.length > 0) {
      throw new SaveRejected(`No market has the slug: ${unknown.join(", ")}.`);
    }

    await content.saveProject(project);
    await removeRenamed(previousId, project.slug, content.deleteProject);
    return project.slug;
  },

  remove(id) {
    return content.deleteProject(id);
  },
};

// --- Articles --------------------------------------------------------------

const articles: AdminCollection = {
  name: "articles",
  label: "News",
  singular: "article",
  description: "Articles at /news, newest first.",
  fields: [
    slugField("Becomes the URL: /news/<slug>."),
    { name: "title", label: "Title", kind: "text", required: true, maxLength: 200 },
    selectField("category", "Category", ARTICLE_CATEGORIES),
    dateField("publishedAt", "Published"),
    {
      name: "readingMinutes",
      label: "Reading time (minutes)",
      kind: "number",
      required: true,
    },
    {
      name: "excerpt",
      label: "Excerpt",
      kind: "textarea",
      required: true,
      maxLength: 400,
      hint: "Shown on cards and in the lead story.",
    },
    linesField(
      "body",
      "Body",
      "One paragraph per line. Blank lines are ignored.",
      true,
    ),
    imageUrlField(),
    {
      kind: "tags",
      name: "tags",
      label: "Tags",
      hint:
        "One per line. The first one picks the related stories under the article. " +
        "Saved lowercase, with spaces turned into hyphens.",
      async suggestions(exceptSlug) {
        const articles = await content.listArticles();
        return articles
          .filter((article) => article.slug !== exceptSlug)
          .flatMap((article) => article.tags);
      },
    },
  ],

  async list() {
    const entities = await content.listArticles();
    return entities.map((article) => ({
      id: article.slug,
      title: article.title,
      meta: [article.category, article.publishedAt],
      // `publishedAt` above is the editorial date and stays a plain string —
      // it reads the same in every zone on purpose. This is the audit instant,
      // and it is absent on the mock source, which has no audit trail.
      instant: article.updatedAt,
    }));
  },

  async values(id) {
    const article = await content.getArticle(id);
    if (!article) return null;

    return {
      slug: article.slug,
      title: article.title,
      category: article.category,
      publishedAt: article.publishedAt,
      readingMinutes: article.readingMinutes,
      excerpt: article.excerpt,
      body: article.body,
      imageUrl: article.imageUrl ?? "",
      tags: article.tags,
    };
  },

  async save(values, previousId) {
    const imageUrl = str(values, "imageUrl");
    const article: Article = {
      slug: str(values, "slug"),
      title: str(values, "title"),
      excerpt: str(values, "excerpt"),
      body: list(values, "body"),
      category: asOption(str(values, "category"), ARTICLE_CATEGORIES),
      publishedAt: str(values, "publishedAt"),
      readingMinutes: num(values, "readingMinutes"),
      ...(imageUrl ? { imageUrl } : {}),
      tags: list(values, "tags"),
    };

    await content.saveArticle(article);
    await removeRenamed(previousId, article.slug, content.deleteArticle);
    return article.slug;
  },

  remove(id) {
    return content.deleteArticle(id);
  },
};

// --- Research programmes ---------------------------------------------------

const programmes: AdminCollection = {
  name: "research-programmes",
  label: "Research",
  singular: "research programme",
  description:
    "The programmes on /research-and-training. The rest of that page is code-edited.",
  fields: [
    slugField("The programme's id. There is no programme page, so it is not a URL."),
    { name: "title", label: "Title", kind: "text", required: true, maxLength: 200 },
    selectField("theme", "Theme", RESEARCH_THEMES),
    selectField("status", "Status", RESEARCH_STATUSES),
    {
      name: "summary",
      label: "Summary",
      kind: "textarea",
      required: true,
      maxLength: 2000,
      hint: "Shown on the card.",
    },
    {
      name: "startedYear",
      label: "Year started",
      kind: "number",
      required: true,
      hint: "The year the programme was funded.",
      refine: (value) => {
        const year = Number(value);
        return Number.isInteger(year) && year >= 1900 && year <= 2100
          ? undefined
          : "Enter a four-digit year.";
      },
    },
    {
      kind: "group",
      name: "lead",
      label: "Lead",
      fields: [
        { name: "name", label: "Name", kind: "text", required: true, maxLength: 160 },
        { name: "role", label: "Role", kind: "text", required: true, maxLength: 160 },
      ],
    },
    linesField(
      "partners",
      "Partners",
      "Universities, institutes and clients working on it — one per line.",
    ),
    linesField("outputs", "Outputs", "What it has produced so far — one per line."),
    imageUrlField(),
  ],

  async list() {
    const entities = await content.listResearchProgrammes();
    return entities.map((programme) => ({
      id: programme.slug,
      title: programme.title,
      meta: [programme.status, programme.theme, `since ${programme.startedYear}`],
    }));
  },

  async values(id) {
    const programme = await content.getResearchProgramme(id);
    if (!programme) return null;

    return {
      slug: programme.slug,
      title: programme.title,
      theme: programme.theme,
      status: programme.status,
      summary: programme.summary,
      startedYear: programme.startedYear,
      lead: { name: programme.lead.name, role: programme.lead.role },
      partners: programme.partners,
      outputs: programme.outputs,
      imageUrl: programme.imageUrl ?? "",
    };
  },

  async save(values, previousId) {
    const lead = group(values, "lead");
    const imageUrl = str(values, "imageUrl");
    const programme: ResearchProgramme = {
      slug: str(values, "slug"),
      title: str(values, "title"),
      theme: asOption(str(values, "theme"), RESEARCH_THEMES),
      status: asOption(str(values, "status"), RESEARCH_STATUSES),
      summary: str(values, "summary"),
      startedYear: num(values, "startedYear"),
      lead: { name: lead.name ?? "", role: lead.role ?? "" },
      partners: list(values, "partners"),
      outputs: list(values, "outputs"),
      ...(imageUrl ? { imageUrl } : {}),
    };

    await content.saveResearchProgramme(programme);
    await removeRenamed(previousId, programme.slug, content.deleteResearchProgramme);
    return programme.slug;
  },

  remove(id) {
    return content.deleteResearchProgramme(id);
  },
};

// --- Training courses ------------------------------------------------------

const courses: AdminCollection = {
  name: "training-courses",
  label: "Training",
  singular: "training course",
  description:
    "The courses on /research-and-training. Each card links to the contact form.",
  fields: [
    slugField("The course's id. There is no course page, so it is not a URL."),
    { name: "title", label: "Title", kind: "text", required: true, maxLength: 200 },
    {
      name: "discipline",
      label: "Discipline",
      kind: "text",
      required: true,
      maxLength: 160,
    },
    selectField("format", "Format", TRAINING_FORMATS),
    selectField("level", "Level", TRAINING_LEVELS),
    {
      name: "duration",
      label: "Duration",
      kind: "text",
      required: true,
      maxLength: 80,
      hint: 'As a reader would say it, e.g. "2 days" or "6 weeks, part time".',
    },
    {
      name: "summary",
      label: "Summary",
      kind: "textarea",
      required: true,
      maxLength: 2000,
      hint: "Shown on the card.",
    },
    linesField(
      "outcomes",
      "Outcomes",
      "What a participant can do by the end of it — one per line.",
    ),
    dateField("nextStartsAt", "Next cohort starts"),
    imageUrlField(),
  ],

  async list() {
    const entities = await content.listTrainingCourses();
    return entities.map((course) => ({
      id: course.slug,
      title: course.title,
      meta: [course.level, course.format, course.duration, `starts ${course.nextStartsAt}`],
    }));
  },

  async values(id) {
    const course = await content.getTrainingCourse(id);
    if (!course) return null;

    return {
      slug: course.slug,
      title: course.title,
      discipline: course.discipline,
      format: course.format,
      level: course.level,
      duration: course.duration,
      summary: course.summary,
      outcomes: course.outcomes,
      nextStartsAt: course.nextStartsAt,
      imageUrl: course.imageUrl ?? "",
    };
  },

  async save(values, previousId) {
    const imageUrl = str(values, "imageUrl");
    const course: TrainingCourse = {
      slug: str(values, "slug"),
      title: str(values, "title"),
      discipline: str(values, "discipline"),
      format: asOption(str(values, "format"), TRAINING_FORMATS),
      level: asOption(str(values, "level"), TRAINING_LEVELS),
      duration: str(values, "duration"),
      summary: str(values, "summary"),
      outcomes: list(values, "outcomes"),
      nextStartsAt: str(values, "nextStartsAt"),
      ...(imageUrl ? { imageUrl } : {}),
    };

    await content.saveTrainingCourse(course);
    await removeRenamed(previousId, course.slug, content.deleteTrainingCourse);
    return course.slug;
  },

  remove(id) {
    return content.deleteTrainingCourse(id);
  },
};

// --- Enquiries -------------------------------------------------------------

/**
 * The contact-form inbox. The only read-only collection, and the only one not
 * seeded from `packages/shared/data` — it starts empty and fills up as the
 * public site is used.
 *
 * Not `adminOnly`. The role split in this app is accounts and nothing else, and
 * an editor answering enquiries is the ordinary case; gating it would be the
 * third capability split that the conventions say to add a role for instead.
 */
const enquiries: ReadOnlyCollection = {
  name: "enquiries",
  label: "Enquiries",
  singular: "enquiry",
  description:
    "Contact-form submissions, newest first. Received times are shown in your own time zone.",
  readOnly: true,

  async list() {
    const submitted = await content.listEnquiries();
    return submitted.map((enquiry) => ({
      id: enquiry.reference,
      title: `${enquiry.name} — ${enquiry.topic}`,
      meta: [enquiry.email, enquiry.organisation].filter(
        (value): value is string => Boolean(value),
      ),
      body: enquiry.message,
      // The one instant in the CMS that is not an audit field: it is the fact
      // the operator actually wants, so it is rendered in their own zone.
      instant: enquiry.receivedAt,
    }));
  },
};

// --- Vacancies -------------------------------------------------------------

const openings: AdminCollection = {
  name: "job-openings",
  label: "Vacancies",
  singular: "vacancy",
  description:
    'Roles on /careers. Only "Open" ones whose deadline has not passed are ' +
    "shown there — this list shows every job, including drafts.",
  fields: [
    // No id field. The backend assigns it, so there is nothing here for an
    // editor to type or to get wrong.
    { name: "title", label: "Title", kind: "text", required: true, maxLength: 200 },
    {
      name: "discipline",
      label: "Discipline",
      kind: "text",
      required: true,
      maxLength: 120,
      hint: "Drives the discipline filter, so reuse an existing spelling where one fits.",
    },
    {
      name: "location",
      label: "Location",
      kind: "text",
      required: true,
      maxLength: 120,
      hint: 'City and country, e.g. "Manchester, United Kingdom".',
    },
    selectField("employmentType", "Employment type", EMPLOYMENT_TYPES),
    selectField("level", "Level", CAREER_LEVELS),
    selectField("status", "Status", JOB_STATUSES),
    dateField("postedAt", "Posted"),
    dateField("deadline", "Deadline", {
      required: false,
      hint: 'YYYY-MM-DD. Leave blank for "open until filled" — a role with no '
        + "deadline stays advertised until you close it.",
    }),
  ],

  async list() {
    const entities = await content.listJobOpenings();
    return entities.map((opening) => ({
      id: String(opening.id),
      title: opening.title,
      // Status first: it is the one field that decides whether /careers shows
      // the role at all, so it is what an editor scans this list for.
      meta: [
        opening.status,
        opening.discipline,
        opening.location,
        opening.level,
        opening.deadline ? `closes ${opening.deadline}` : "open until filled",
      ],
    }));
  },

  async values(id) {
    // Route params are strings whatever the id's real type.
    const opening = await content.getJobOpening(Number(id));
    if (!opening) return null;

    return {
      title: opening.title,
      discipline: opening.discipline,
      location: opening.location,
      employmentType: opening.employmentType,
      level: opening.level,
      status: opening.status,
      postedAt: opening.postedAt,
      deadline: opening.deadline ?? "",
    };
  },

  async save(values, previousId) {
    const draft: JobOpeningDraft = {
      // Absent on a create — the backend assigns it. On an edit it comes from
      // the route, not the form, so it cannot be changed by hand.
      id: previousId ? Number(previousId) : undefined,
      title: str(values, "title"),
      discipline: str(values, "discipline"),
      location: str(values, "location"),
      employmentType: asOption(str(values, "employmentType"), EMPLOYMENT_TYPES),
      level: asOption(str(values, "level"), CAREER_LEVELS),
      status: asOption(str(values, "status"), JOB_STATUSES),
      postedAt: str(values, "postedAt"),
      // Blank means no deadline, which is a value rather than an omission —
      // `deadline?: string` so undefined, not "".
      deadline: str(values, "deadline") || undefined,
    };

    // No `removeRenamed`: a sequence id is immutable, so there is no rename to
    // chase. That dance exists for the slug-keyed collections.
    const saved = await content.saveJobOpening(draft);
    return String(saved.id);
  },

  remove(id) {
    return content.deleteJobOpening(Number(id));
  },
};

/**
 * Deletes the old entry when an edit changed the id, so renaming a slug moves
 * the entity instead of cloning it.
 */
async function removeRenamed(
  previousId: string | undefined,
  nextId: string,
  remove: (id: string) => Promise<void>,
): Promise<void> {
  if (previousId && previousId !== nextId) await remove(previousId);
}

/**
 * Registry order is the order the dashboard and the nav show.
 *
 * Accounts come last and live in their own module, because they are not content:
 * they are stored separately, guarded separately, and never visible to core-web.
 */
export const adminCollections: readonly AdminCollection[] = [
  markets,
  services,
  projects,
  articles,
  programmes,
  courses,
  openings,
  enquiries,
  usersCollection,
] as const;

/** The collections a given role may see. */
export function collectionsForRole(role: UserRole): readonly AdminCollection[] {
  if (role === "admin") return adminCollections;
  return adminCollections.filter((collection) => !collection.adminOnly);
}

export function findCollection(name: string): AdminCollection | undefined {
  return adminCollections.find((collection) => collection.name === name);
}

/**
 * The collection at `name`, but only if it has a form behind it.
 *
 * Every write path goes through this rather than narrowing `findCollection`
 * itself, so a read-only collection is indistinguishable from a missing one to
 * the form pages and the save and delete actions: they already handle "no such
 * collection" by 404ing or refusing, and that is exactly the right answer for
 * `/enquiries/new`.
 */
export function findEditableCollection(
  name: string,
): EditableCollection | undefined {
  const collection = findCollection(name);
  return collection && !collection.readOnly ? collection : undefined;
}
