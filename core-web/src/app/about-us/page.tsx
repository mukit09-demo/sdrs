import type { Metadata } from "next";
import { CtaBand } from "@/components/sections/CtaBand";
import { PageHero } from "@/components/sections/PageHero";
import { PersonGrid } from "@/components/sections/PersonGrid";
import { QuoteBlock } from "@/components/sections/QuoteBlock";
import { Section } from "@/components/sections/Section";
import { SectionHeader } from "@/components/sections/SectionHeader";
import { Timeline } from "@/components/sections/Timeline";
import { Button } from "@/components/ui/Button";
import { Reveal } from "@/components/ui/Reveal";
import { StatList } from "@/components/ui/StatList";
import { routes } from "@/lib/config/routes";
import { siteConfig } from "@/lib/config/site";
import { content } from "@/lib/content";

export const metadata: Metadata = {
  title: "About us",
  description:
    "Shawkat Design and Research Studio is a structural engineering practice in Dhaka and Dubai. Our founding, values, leadership and how we work.",
};

export default async function AboutPage() {
  const about = await content.getAboutContent();

  return (
    <>
      <PageHero
        title="A new studio, built on long experience"
        eyebrow="About us"
        intro={about.intro}
        image={{ alt: "Engineers in a structural design review", seed: "about-hero" }}
        crumbs={[{ label: "Home", href: routes.home }, { label: "About us" }]}
      />

      <Section tone="muted" spacing="sm">
        <StatList stats={about.stats} columns={4} />
      </Section>

      <Section tone="dark">
        <QuoteBlock
          quote={about.founderQuote.quote}
          attribution={about.founderQuote.attribution}
          tone="dark"
        />
      </Section>

      <Section>
        <SectionHeader
          eyebrow="Values"
          title="What we hold ourselves to"
          description="Four commitments that decide how we take on work, and occasionally how we turn it down."
        />
        <ul className="mt-14 grid gap-x-8 gap-y-12 sm:grid-cols-2">
          {about.values.map((value, index) => (
            <li key={value.title}>
              <Reveal delay={Math.min(index, 3) * 80}>
                <h3 className="border-t-2 border-ink-900 pt-5 text-xl font-medium text-ink-900">
                  {value.title}
                </h3>
                <p className="mt-4 leading-relaxed text-ink-600">
                  {value.description}
                </p>
              </Reveal>
            </li>
          ))}
        </ul>
      </Section>

      <Section tone="muted">
        <SectionHeader
          eyebrow="History"
          title={`Founded in ${siteConfig.foundedYear}`}
          description="Where the practice began, and the idea it was built on."
        />
        <div className="mt-14">
          <Timeline milestones={about.milestones} />
        </div>
      </Section>

      <Section>
        <SectionHeader
          eyebrow="Leadership"
          title="The people accountable for the firm"
        />
        <div className="mt-14">
          <PersonGrid people={about.leadership} columns={3} />
        </div>
      </Section>

      <Section tone="muted">
        <SectionHeader
          eyebrow="How we work"
          title="Beyond the design itself"
          description="What else the studio offers, alongside structural design and supervision."
        />
        <ul className="mt-14 grid gap-x-8 gap-y-12 sm:grid-cols-2 lg:grid-cols-3">
          {about.initiatives.map((initiative, index) => (
            <li key={initiative.title} className="flex">
              <Reveal delay={Math.min(index, 3) * 80} className="flex w-full">
                <article className="flex w-full flex-col border-t-2 border-brand-500 bg-white p-6">
                  <h3 className="text-lg font-medium text-ink-900">
                    {initiative.title}
                  </h3>
                  <p className="mt-3 flex-1 leading-relaxed text-ink-600">
                    {initiative.description}
                  </p>
                  <Button
                    href={initiative.href}
                    variant="link"
                    icon="arrow"
                    className="mt-6 self-start"
                  >
                    {initiative.ctaLabel}
                  </Button>
                </article>
              </Reveal>
            </li>
          ))}
        </ul>
      </Section>

      <CtaBand
        title="Have a structure that needs an engineer?"
        description="From a new tower to a repair or a second opinion on someone else's design, tell us what you are working on."
        primaryAction={{ label: "Contact us", href: routes.contact }}
      />
    </>
  );
}
