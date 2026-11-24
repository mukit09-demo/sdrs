import type { AboutContent } from "../types/content";

/**
 * Drawn from the founders' own records. The stats on track record describe the
 * founder's career before SDRS — label them that way, not as the studio's.
 */
export const aboutContent: AboutContent = {
  // Opens with the practice's full name: this is the one page that spells out
  // what SDRS stands for, since the header and footer both set it as the mark.
  intro:
    "Shawkat Design and Research Studio is a structural engineering practice founded in 2026 by Eng. Shawkat Ali Khan and Engr. Shaheduzzaman, with its head office in Dhaka and a practice in Dubai. The studio is new; the experience behind it is not — its founders have spent their careers designing tall and super-tall towers across the Middle East and steel structures in Bangladesh.",

  stats: [
    { value: "2026", label: "Founded in Dhaka and Dubai" },
    { value: "18", unit: "+", label: "Years of our founder's structural design experience" },
    { value: "250", unit: "+", label: "Projects our founder has designed and delivered" },
    { value: "10", unit: "+", label: "Tall and super-tall towers in our founder's portfolio" },
  ],

  milestones: [
    {
      year: "2026",
      title: "Shawkat Design and Research Studio is founded",
      description:
        "Eng. Shawkat Ali Khan and Engr. Shaheduzzaman set up the studio, with a head office in Dhaka and a practice in Dubai, bringing tall-building structural design and steel expertise into one firm.",
    },
  ],

  leadership: [
    {
      id: "leader-shawkat-ali-khan",
      name: "Eng. Shawkat Ali Khan",
      postNominals: "MIET (UK), M.ASCE, M.SEI, MIEAust (Australia), MIEB, MSOE (UAE), PMP®",
      role: "Founder and CEO, Chief Structural Engineer",
      location: "Dubai, United Arab Emirates",
      credentials: [
        "Dubai and Ajman Municipality licensed structural design engineer (unlimited height)",
        "Trakhees accredited structural engineer (Grey, Green and Orange Codes)",
        "Tall to super-tall building design specialist",
      ],
      website: "https://www.shawkat-studio.design/",
      image: { alt: "Portrait of Eng. Shawkat Ali Khan", seed: "leader-shawkat-ali-khan" },
    },
    {
      id: "leader-shaheduzzaman",
      name: "Engr. Shaheduzzaman",
      postNominals: "MIEB",
      role: "Co-Founder and Country Head, Chief Structural Engineer (Steel Structure)",
      location: "Dhaka, Bangladesh",
      credentials: ["Steel expert in design and supervision"],
      image: { alt: "Portrait of Engr. Shaheduzzaman", seed: "leader-shaheduzzaman" },
    },
  ],

  initiatives: [
    {
      title: "Research and training",
      description:
        "Programmes and courses that pass on what our engineers have learned on tall buildings and steel structures, to students and practising engineers alike.",
      ctaLabel: "See the programmes",
      href: "/research-and-training",
    },
    {
      title: "Third-party review",
      description:
        "An independent check of another engineer's structural design, for safety, efficiency and compliance with the authority's requirements.",
      ctaLabel: "Ask about a review",
      href: "/contact-us",
    },
    {
      title: "Partnerships",
      description:
        "We work with architects, contractors and local partners, so a project outside our offices still gets a team that knows the ground.",
      ctaLabel: "Talk to us",
      href: "/contact-us",
    },
  ],

  values: [
    {
      title: "Dedication",
      description:
        "We stay with a structure from the first concept to the last site inspection, and answer for the design throughout.",
    },
    {
      title: "Expertise",
      description:
        "Licensed, accredited engineers doing the work themselves — tall-building and steel specialists, not generalists.",
    },
    {
      title: "Passion",
      description:
        "We like hard structural problems, and we would rather find the elegant answer than the merely adequate one.",
    },
    {
      title: "Safety first",
      description:
        "Every design is checked against the code and the authority's requirements before it is checked against the budget.",
    },
  ],

  founderQuote: {
    quote: "Dedication. Expertise. Passion.",
    attribution: "Eng. Shawkat Ali Khan, Founder and CEO",
  },
};
