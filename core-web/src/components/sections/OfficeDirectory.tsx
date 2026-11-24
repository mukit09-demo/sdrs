import Link from "next/link";
import { ArrowRightIcon, MailIcon, PhoneIcon, PinIcon } from "@/components/ui/Icon";
import { Tag } from "@/components/ui/Tag";
import { routes } from "@/lib/config/routes";
import type { Office } from "@sdrs/shared/types/content";

export interface OfficeDirectoryProps {
  offices: Office[];
}

/** One card per country office, head office first. */
export function OfficeDirectory({ offices }: OfficeDirectoryProps) {
  const ordered = [...offices].sort(
    (a, b) => Number(!!b.isHeadquarters) - Number(!!a.isHeadquarters),
  );

  return (
    <ul className="grid gap-x-8 gap-y-12 sm:grid-cols-2 lg:grid-cols-3">
      {ordered.map((office) => (
        <li key={office.id}>
          <OfficeCard office={office} />
        </li>
      ))}
    </ul>
  );
}

function OfficeCard({ office }: { office: Office }) {
  const hasAddress = !!office.addressLines?.length;
  const hasDirectContact = !!(office.phone || office.email);

  return (
    <article className="flex h-full flex-col border-t-2 border-ink-900 pt-5">
      <div className="flex items-start justify-between gap-3">
        <h3 className="font-display text-lg font-medium text-ink-900">
          {office.country}
        </h3>
        {office.isHeadquarters ? (
          <Tag tone="brand">Head office</Tag>
        ) : (
          !hasAddress && <Tag tone="outline">Opening soon</Tag>
        )}
      </div>
      {office.city && <p className="mt-1 text-sm text-ink-500">{office.city}</p>}

      <address className="mt-4 flex flex-col gap-3 text-sm text-ink-600 not-italic">
        <span className="flex gap-2.5">
          <PinIcon className="mt-0.5 size-4 shrink-0 text-ink-400" />
          {hasAddress ? (
            <span>
              {office.addressLines!.map((line) => (
                <span key={line} className="block">
                  {line}
                </span>
              ))}
            </span>
          ) : (
            <span className="text-ink-500">Office address to be announced</span>
          )}
        </span>

        {office.phone && (
          <a
            href={`tel:${office.phone.replace(/[^+\d]/g, "")}`}
            className="flex items-center gap-2.5 underline-offset-4 transition-colors hover:text-brand-600 hover:underline"
          >
            <PhoneIcon className="size-4 shrink-0 text-ink-400" />
            {office.phone}
          </a>
        )}
        {office.email && (
          <a
            href={`mailto:${office.email}`}
            className="flex items-center gap-2.5 break-all underline-offset-4 transition-colors hover:text-brand-600 hover:underline"
          >
            <MailIcon className="size-4 shrink-0 text-ink-400" />
            {office.email}
          </a>
        )}
      </address>

      {!hasDirectContact && (
        <Link
          href={`${routes.contact}#enquiry`}
          className="mt-4 inline-flex items-center gap-2 text-sm font-medium text-brand-600 underline-offset-4 hover:underline"
        >
          Send us an enquiry
          <ArrowRightIcon className="size-4" />
        </Link>
      )}
    </article>
  );
}
