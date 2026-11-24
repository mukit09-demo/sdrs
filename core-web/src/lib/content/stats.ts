import type { Market, Office, Project, Service, Stat } from "@sdrs/shared/types/content";

export interface HomeStatsInput {
  offices: Office[];
  markets: Market[];
  services: Service[];
  projects: Project[];
}

/**
 * The home page's headline figures, counted from the content itself rather than
 * typed in, so they cannot drift from what the site actually lists when an
 * editor adds a project or an office opens.
 *
 * A count of zero is dropped rather than shown: "0 projects" reads as a claim,
 * not an empty state, and a collection can be empty while the CMS is filled.
 */
export function homeStats({ offices, markets, services, projects }: HomeStatsInput): Stat[] {
  const countries = new Set(offices.map((office) => office.country));

  const counts: [number, string][] = [
    [countries.size, "Countries with an SDRS office"],
    [markets.length, "Markets we work across"],
    [services.length, "Services we offer"],
    [projects.length, "Projects in our portfolio"],
  ];

  return counts
    .filter(([count]) => count > 0)
    .map(([count, label]) => ({ value: String(count), label }));
}
