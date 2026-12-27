"""Content of the public pages. Keep every claim true to what the app does."""
import html

UPDATED = "2026-12-27"
GITHUB = "https://github.com/suleymansurucu/flutter_fundraising_goal_chart"
LINKEDIN = "https://www.linkedin.com/in/suleymansurucu/"

PRIVATE_CONTACT = f'<a href="{LINKEDIN}">Suleyman Surucu on LinkedIn</a>'

ORG = {"@type": "Organization", "name": "Charity Progress",
       "url": "https://charityprogress.com/",
       "logo": "https://charityprogress.com/icons/Icon-512.png",
       "sameAs": [GITHUB]}

FAQ = [
    ("Is Charity Progress really free?",
     "Yes. There is no paid plan, trial or card to enter. The source code is public on GitHub."),
    ("Does it collect or process donations?",
     "No. Charity Progress does not take payments. You keep collecting money the way you do now (cash, card, bank transfer, a donation page) and record each donation here, so that the chart shows your total."),
    ("Do donors or viewers need an account?",
     "No. Only the organizer needs an account. When you switch on link sharing, anyone who has the link can watch the live chart in a browser."),
    ("Can I hide donor names or amounts?",
     "Yes. In a new campaign names are masked, so viewers see “A*** Y***”. You can choose to show full names, and you can hide the individual amounts. Donations can also be anonymous."),
    ("How quickly does the chart update?",
     "Usually within a second or two of saving a donation. Viewers do not need to refresh the page."),
    ("Can I show it on a projector or TV?",
     "Yes. Open the campaign, choose Present, then full screen. Text and chart scale up for large screens."),
    ("Can several teams or communities share one campaign?",
     "Yes. A campaign can have up to 20 communities or teams, each with its own goal. The chart shows the combined total and can switch between them."),
    ("Which currencies are supported?",
     "US dollar, euro, Turkish lira, British pound, Canadian dollar and Australian dollar. Each campaign uses one currency."),
    ("Can I export my donations?",
     "Yes. You can download a campaign's donations as a CSV file that opens in Excel, Google Sheets or Numbers."),
    ("How do I delete my data?",
     "You can delete a donation, a campaign or your whole account at any time. Deleting your account removes your profile, campaigns and donation records."),
]


def faq_html(items):
    return "".join(f"<details><summary>{html.escape(q)}</summary><p>{html.escape(a)}</p></details>"
                   for q, a in items)


HOME = f"""
<section class="hero"><div class="wrap split">
<div>
<h1>Show your fundraiser’s progress, live</h1>
<p class="lead">Set a goal, record donations as they come in, and put a live fundraising thermometer on any screen. Free for charities, schools, mosques, churches and community groups.</p>
<p><a class="button" href="/sign-up">Start free</a> <a class="button quiet" href="#how">See how it works</a></p>
<p class="note">No card needed. We never handle your donations.</p>
</div>
<div class="demo" role="group" aria-label="Demo with sample numbers">
<div class="demo-chart">
<svg viewBox="0 0 120 300" width="120" height="300" role="img" aria-label="Fundraising thermometer">
<rect x="38" y="6" width="44" height="240" rx="22" fill="#e2e8f0"/><circle cx="60" cy="250" r="44" fill="#e2e8f0"/>
<circle cx="60" cy="250" r="34" fill="#059669"/><rect id="fill" x="47" y="98" width="26" height="152" rx="13" fill="#059669"/>
</svg>
<div><p class="total" id="total">$6,400</p><p>raised of $10,000 goal</p><p class="percent" id="percent">64%</p></div>
</div>
<ul id="donors" aria-live="polite"><li><span>M*** K***</span><b>$250</b></li><li><span>Anonymous</span><b>$100</b></li><li><span>S*** A***</span><b>$500</b></li></ul>
<button class="button wide" id="donate" type="button">Add a sample donation</button>
<p class="note">Demo with sample numbers</p>
</div>
</div></section>

<section id="how"><div class="wrap">
<h2>How it works</h2>
<ol class="steps">
<li><h3>Set your goal</h3><p>Name the campaign, pick a currency and enter a goal. Running it with several teams? Give each its own goal.</p></li>
<li><h3>Record donations</h3><p>Type a name and an amount, press Enter, and the form is ready for the next donor.</p></li>
<li><h3>Show the chart</h3><p>Present it full screen in the hall, or share a link that people can follow from their phones.</p></li>
</ol>
</div></section>

<section class="tint"><div class="wrap">
<h2>Made for the night of the event, and the weeks around it</h2>
<div class="grid">
<div><h3>Three chart styles</h3><p>Thermometer, ring or gauge. All of them scale from a phone to a projector.</p></div>
<div><h3>Donor privacy first</h3><p>In a new campaign names are masked unless you choose otherwise, and amounts can be hidden.</p></div>
<div><h3>Private until you share</h3><p>Viewers can open a campaign only after you switch on its link. You can switch it off again at any time.</p></div>
<div><h3>Your data stays yours</h3><p>Export donations to a spreadsheet, or delete everything with your account.</p></div>
</div>
</div></section>

<section><div class="wrap narrow">
<h2>Common questions</h2>
{faq_html(FAQ[:5])}
<p><a href="/faq">All questions</a></p>
</div></section>

<section class="closing"><div class="wrap">
<h2>Ready for your next fundraiser?</h2>
<p>All you need is a name and a goal.</p>
<p><a class="button" href="/sign-up">Create your chart</a></p>
</div></section>
"""


def article(h1, body):
    return f'<article class="wrap narrow"><h1>{h1}</h1>{body}</article>'


GUIDE = article("How to run a live fundraising thermometer", """
<p class="lead">A fundraising thermometer shows how much has been raised towards a goal. Shown live at an event, it lets everyone see the total move with each gift. This guide covers setting one up and running it smoothly.</p>
<h2>What is a fundraising thermometer?</h2>
<p>It is a chart shaped like a thermometer. The top is the goal and the filled part is the amount raised so far. The calculation is simple:</p>
<p class="formula">Progress (%) = amount raised ÷ goal × 100</p>
<p>For example, $6,400 raised towards $10,000 is 64%.</p>
<h2>Before the event</h2>
<ol>
<li><strong>Agree on one goal.</strong> Tie it to something concrete, such as a roof repair or a number of scholarships, and put that in the slogan.</li>
<li><strong>Decide what counts.</strong> Will you add pledges, or only money received? Decide first and tell the audience.</li>
<li><strong>Enter earlier gifts.</strong> If money came in before the event, record it beforehand so that the chart starts from the true total.</li>
<li><strong>Choose what to show.</strong> Ask donors before showing full names. Masked names still make each gift visible.</li>
<li><strong>Test the screen.</strong> Open the chart on the real projector and check it from the back row.</li>
</ol>
<h2>During the event</h2>
<ol>
<li><strong>Use two devices.</strong> One shows the chart full screen. The other is for entering donations.</li>
<li><strong>Give one person the keyboard.</strong> Runners bring them slips with a name and an amount.</li>
<li><strong>Announce milestones.</strong> Pause at 25%, 50% and 75% to thank people.</li>
<li><strong>Have a backup connection.</strong> Keep a phone hotspot ready in case the venue’s Wi-Fi drops.</li>
</ol>
<h2>After the event</h2>
<p>Compare the recorded donations with the money received, correct mistakes, and export the list. If sharing is on, supporters can keep following the same link while late gifts arrive.</p>
<h2>Setting it up with Charity Progress</h2>
<p>Create a free account, add a campaign with your goal, and choose the thermometer. Use <strong>Add a donation</strong> on one device and <strong>Present</strong> on the other. The chart updates by itself.</p>
<p><a class="button" href="/sign-up">Create a free thermometer</a></p>
""")

ABOUT = article("About Charity Progress", f"""
<p class="lead">Charity Progress is a free tool that shows how close a fundraiser is to its goal.</p>
<p>I’m Suleyman Surucu. I built it as a volunteer project, to help non-profit organizations and community groups run their fundraising more easily and openly.</p>
<h2>What it does</h2>
<p>Organizers set a goal and record the donations they receive. The chart updates live, on a big screen at an event or through a link on people’s phones. Several communities can work towards one shared goal.</p>
<h2>What it does not do</h2>
<p>It does not collect money, take a fee or contact your donors. It shows the numbers you enter.</p>
<h2>Open source</h2>
<p>The code is <a href="{GITHUB}">public on GitHub</a>. Bug reports, ideas and contributions are welcome there. You can also find me on <a href="{LINKEDIN}">LinkedIn</a>.</p>
""")

CONTACT = article("Contact", f"""
<p class="lead">Questions, ideas and problem reports are all welcome.</p>
<h2>Questions and collaboration</h2>
<p>{PRIVATE_CONTACT}</p>
<h2>Bugs and feature requests</h2>
<p>Please <a href="{GITHUB}/issues">open an issue on GitHub</a>. Do not include donor details there, because issues are public.</p>
<h2>Security</h2>
<p>If you find a security problem, please report it privately using the first contact above rather than opening a public issue.</p>
""")

PRIVACY = article("Privacy Policy", f"""
<p>Last updated: 27 December 2026</p>
<p>This policy explains what Charity Progress (charityprogress.com) stores and why. For questions, contact {PRIVATE_CONTACT}.</p>
<h2>What we store</h2>
<ul>
<li><strong>Your account:</strong> name, email address and, if you add them, your organization and its address. Firebase Authentication handles your password; we cannot see it.</li>
<li><strong>Your campaigns:</strong> names, goals and settings.</li>
<li><strong>Donation records you enter:</strong> donor name (optional), amount, community and time.</li>
</ul>
<p>We use this only to provide the service. We do not sell it, show advertising or use it for marketing.</p>
<h2>If you enter donor details</h2>
<p>You decide which donor details to enter and whether to show them. Please enter only what you need, and make sure that you are allowed to record and display it.</p>
<h2>Who can see it</h2>
<p>Your profile, campaigns and donation records can be opened only from your own account, and by the operator of the service where that is needed to run or repair it. If you switch on sharing, anyone with the link sees the campaign’s name, slogan, goals, totals and recent donations. The campaign’s settings decide whether they see full or masked donor names, and individual amounts.</p>
<h2>Where it is stored</h2>
<p>The site runs on Google Firebase (Hosting, Authentication and Cloud Firestore). Google processes the data on our behalf, along with technical data such as IP addresses. See <a href="https://firebase.google.com/support/privacy">Firebase’s privacy information</a>.</p>
<h2>Cookies and tracking</h2>
<p>We use no advertising or analytics cookies. Your browser stores a sign-in token so that you stay signed in.</p>
<h2>How long we keep it, and your choices</h2>
<p>Data stays until you delete it. You can edit your profile, export donations, and delete donations, campaigns or your whole account yourself. If your name appears in someone’s campaign, please ask the organizer first; you can also contact us.</p>
<h2>Changes</h2>
<p>If this policy changes, the new version will appear here with a new date.</p>
""")

TERMS = article("Terms of Use", f"""
<p>Last updated: 27 December 2026</p>
<p>By using Charity Progress you agree to these terms.</p>
<h2>The service</h2>
<p>Charity Progress shows fundraising progress based on the numbers that organizers enter. It is free. It does not collect, hold or transfer money, and it does not check campaigns or the organizations behind them.</p>
<h2>Your responsibilities</h2>
<ul>
<li>Keep your password private and your entries accurate.</li>
<li>Do not use the service to mislead people about a cause or an amount raised.</li>
<li>Enter and display donor details only if you are allowed to.</li>
<li>Do not try to disrupt the service or reach other people’s data.</li>
</ul>
<p>Accounts that break these rules may be closed.</p>
<h2>Your content</h2>
<p>What you enter remains yours. You allow us to store and display it as needed to provide the service.</p>
<h2>No warranty</h2>
<p>The service is offered as is, by volunteers, without a guarantee that it will always be available or free of errors. Keep your own records of donations. As far as the law allows, we are not liable for losses that result from using it.</p>
<h2>Contact</h2>
<p>{PRIVATE_CONTACT}</p>
""")

PAGES = [
    {"path": "/", "h1": "Charity Progress",
     "title": "Free Live Fundraising Thermometer | Charity Progress",
     "description": "Show your fundraiser’s progress live on a projector or phone. Free fundraising thermometer and goal tracker for charities, schools and community groups.",
     "body": HOME,
     "schema": [
         {"@context": "https://schema.org", "@type": "WebApplication",
          "name": "Charity Progress", "url": "https://charityprogress.com/",
          "description": "Free fundraising goal tracker with a live thermometer, ring or gauge chart.",
          "applicationCategory": "BusinessApplication",
          "operatingSystem": "Any (web browser)",
          "isAccessibleForFree": True,
          "offers": {"@type": "Offer", "price": "0", "priceCurrency": "USD"},
          "featureList": ["Live fundraising thermometer, ring and gauge charts",
                          "Full-screen presentation mode", "Share link for viewers",
                          "Masked donor names", "Separate goals for several communities",
                          "CSV export"],
          "publisher": ORG},
         {"@context": "https://schema.org", "@type": "WebSite",
          "name": "Charity Progress", "url": "https://charityprogress.com/"}]},
    {"path": "/guides/fundraising-thermometer",
     "h1": "How to run a live fundraising thermometer",
     "title": "How to Run a Live Fundraising Thermometer | Charity Progress",
     "description": "A practical guide to showing a live fundraising thermometer at your event: what to prepare, who enters donations, and how to calculate progress.",
     "body": GUIDE,
     "schema": [{"@context": "https://schema.org", "@type": "Article",
                 "headline": "How to run a live fundraising thermometer",
                 "datePublished": "2026-12-27", "dateModified": UPDATED,
                 "image": "https://charityprogress.com/og.png",
                 "author": {"@type": "Person", "name": "Suleyman Surucu",
                            "url": LINKEDIN},
                 "publisher": ORG}]},
    {"path": "/faq", "h1": "Frequently asked questions",
     "title": "FAQ | Charity Progress",
     "description": "Answers about cost, donor privacy, sharing, currencies, projectors and exporting data with the free Charity Progress fundraising tracker.",
     "body": article("Frequently asked questions", faq_html(FAQ)),
     "schema": [{"@context": "https://schema.org", "@type": "FAQPage",
                 "mainEntity": [{"@type": "Question", "name": q,
                                 "acceptedAnswer": {"@type": "Answer", "text": a}}
                                for q, a in FAQ]}]},
    {"path": "/about-us", "h1": "About Charity Progress",
     "title": "About | Charity Progress",
     "description": "Charity Progress is a free, open-source fundraising goal tracker built by volunteer developer Suleyman Surucu for non-profits and communities.",
     "body": ABOUT},
    {"path": "/contact-us", "h1": "Contact",
     "title": "Contact | Charity Progress",
     "description": "Get in touch about Charity Progress: questions, ideas, bug reports and security issues.",
     "body": CONTACT},
    {"path": "/privacy", "h1": "Privacy Policy",
     "title": "Privacy Policy | Charity Progress",
     "description": "What Charity Progress stores, who can see it, and how to export or delete it.",
     "body": PRIVACY},
    {"path": "/terms", "h1": "Terms of Use",
     "title": "Terms of Use | Charity Progress",
     "description": "The terms for using the free Charity Progress fundraising tracker.",
     "body": TERMS},
    {"path": "/404", "h1": "Page not found", "noindex": True,
     "title": "Page not found | Charity Progress",
     "description": "This page does not exist.",
     "body": article("Page not found", '<p>The address may be mistyped, or the page has moved.</p><p><a class="button" href="/">Go to the home page</a></p>')},
]

LLMS = f"""# Charity Progress

> Free, open-source web app that shows a fundraiser's progress towards its goal as a live thermometer, ring or gauge chart.

- For: charities, schools, religious communities and community groups.
- Price: free, with no paid plan.
- How it works: an organizer sets a goal and records donations by hand. The chart updates live, full screen at an event or through a share link.
- It does not process payments or collect donations.
- Viewers need no account. Campaigns are private until the organizer shares them, and new campaigns mask donor names.
- Currencies: USD, EUR, TRY, GBP, CAD, AUD.
- Source code: {GITHUB}
"""
