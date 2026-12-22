// The consent sentence a signup ticks. Shared by the pages and the Worker, so what is stored with each
// signup is word for word what the person agreed to.

/** the one email list (Cam, 2026-12-16): the sentence a signup ticks, stored word for word.
 * With a product name it's the "email me when it's for sale" form on an unpriced page. */
export const listConsent = (name: string | null) =>
  name
    ? `Email me when ${name} goes on sale, and add me to the Municipal Robotics email list. I can unsubscribe any time.`
    : "Add me to the Municipal Robotics email list: new products, builds, and when things go on sale. I can unsubscribe any time.";
