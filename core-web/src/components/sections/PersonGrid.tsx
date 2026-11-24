import { Button } from "@/components/ui/Button";
import { Media } from "@/components/ui/Media";
import { Reveal } from "@/components/ui/Reveal";
import { cn } from "@/lib/utils/cn";
import type { Person } from "@sdrs/shared/types/content";

export interface PersonGridProps {
  people: Person[];
  columns?: 2 | 3;
  /** Hide the quote for a compact directory listing. */
  showQuote?: boolean;
  className?: string;
}

/** Profile cards for leadership and colleague stories. */
export function PersonGrid({
  people,
  columns = 3,
  showQuote = true,
  className,
}: PersonGridProps) {
  return (
    <ul
      className={cn(
        "grid gap-x-8 gap-y-12",
        columns === 2 ? "sm:grid-cols-2" : "sm:grid-cols-2 lg:grid-cols-3",
        className,
      )}
    >
      {people.map((person, index) => (
        <li key={person.id}>
          <Reveal delay={Math.min(index, 3) * 80} className="group h-full">
            <Media
              image={person.image}
              ratio="portrait"
              sizes="(min-width: 1024px) 30vw, (min-width: 640px) 45vw, 100vw"
            />
            <div className="pt-5">
              <h3 className="text-lg font-medium text-ink-900">{person.name}</h3>
              {person.postNominals && (
                <p className="mt-0.5 text-xs tracking-wide text-ink-500">
                  {person.postNominals}
                </p>
              )}
              <p className="mt-2 text-sm text-brand-600">{person.role}</p>
              <p className="mt-1 text-sm text-ink-500">{person.location}</p>
              {!!person.credentials?.length && (
                <ul className="mt-4 flex flex-col gap-2 border-t border-ink-200 pt-4 text-sm leading-relaxed text-ink-600">
                  {person.credentials.map((line) => (
                    <li key={line}>{line}</li>
                  ))}
                </ul>
              )}
              {showQuote && person.quote && (
                <blockquote className="mt-4 border-l-2 border-ink-200 pl-4 text-sm leading-relaxed text-ink-600">
                  {person.quote}
                </blockquote>
              )}
              {person.website && (
                <Button
                  href={person.website}
                  variant="link"
                  icon="external"
                  className="mt-4"
                  aria-label={`Personal website of ${person.name} (opens in a new tab)`}
                >
                  Personal website
                </Button>
              )}
            </div>
          </Reveal>
        </li>
      ))}
    </ul>
  );
}
