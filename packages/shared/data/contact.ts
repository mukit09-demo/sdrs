import type { ContactContent } from "../types/content";

/** Dummy content. Replace with the Spring Boot `/api/contact` response. */
export const contactContent: ContactContent = {
  intro:
    "Tell us what you are trying to do and we will point you at the people who have done it before. For project enquiries, the more specific you can be about the constraint you are up against, the more useful our first reply will be.",

  offices: [
    {
      id: "office-bangladesh",
      country: "Bangladesh",
      city: "Dhaka",
      addressLines: ["House H-20, Road 8, Block H", "Sector 3, Aftabnagar, Dhaka"],
      phone: "+880 1712 345 678",
      email: "shaheduzzaman@sdrs.com",
      isHeadquarters: true,
    },
    {
      id: "office-uae",
      country: "United Arab Emirates",
      city: "Dubai",
      phone: "+971 54 381 7885",
      email: "shawkat@sdrs.com",
    },
    {
      id: "office-nigeria",
      country: "Nigeria",
    },
  ],

  enquiryTopics: [
    { value: "project", label: "A project or commission" },
    { value: "careers", label: "Careers and recruitment" },
    { value: "media", label: "Media and press" },
    { value: "supplier", label: "Supplier or partnership" },
    { value: "other", label: "Something else" },
  ],

  faqs: [
    {
      question: "How quickly will I hear back?",
      answer:
        "Project enquiries are routed to the relevant market team and answered within two working days. Media enquiries are handled same-day where the deadline allows — say so in your message if it is tight.",
    },
    {
      question: "I am applying for a job. Should I use this form?",
      answer:
        "No. Applications go through the careers site so that they reach the hiring team and are tracked properly. This form will only slow you down.",
    },
    {
      question: "Do you take on small projects?",
      answer:
        "Yes, regularly — including short advisory pieces and single-discipline reviews. Scale matters much less to us than whether the problem is one we can add something to.",
    },
    {
      question: "Can you work outside the countries you have offices in?",
      answer:
        "Yes. We work in far more countries than we have permanent offices in, usually with a local partner for delivery. Tell us where and we will be straight with you about what we can and cannot cover.",
    },
    {
      question: "How do I raise a concern about conduct?",
      answer:
        "Use the Speak Up route rather than this form. It is available to anyone, including people outside the firm, and reports can be made confidentially.",
    },
  ],
};
