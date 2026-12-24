// =====================================================================
//  3rd SARA Winter School: shared settings for all three documents
//  (attendance sheets, student details, registration forms)
//  Edit here once; every PDF picks it up.
// =====================================================================

// true  = every page shows "SAMPLE DATA" in the header (use while testing)
// false = clean final PDFs for printing
#let draft = false

// true  = INK SAVER: no solid green blocks; headers are green outlines with dark text (prints light)
// false = full colour: solid green headers with white text
#let ink-saver = true

#let event = (
  org: "SARA Institute of Data Science",
  org-full: "Savitribai Ramabai (SARA) Institute of Data Science",
  title: "3rd SARA Winter School 2026",
  course: "Statistics using R",
  dates: "25-29 December 2026",
  venue: "Dr. Ambedkar Bhavan, Sonipat, Haryana",
  address: "Dr. Ambedkar Bhavan, near Dayanand Hospital, Kakroi Road, Sonipat, Haryana 131001",
  website: "https://sara-edu.netlify.app/winter/2026-rstats-winter/",
  email: "sara.institute.info@gmail.com",
  timing: "10:00 AM to 6:00 PM (typical day)",
  contacts: "Arrival: Mr. Raj Pal 93063 42596 / 99917 73740  |  Women participants: Dr. Kiran Lata 81680 60500",
)

// ---------- registration number: PREFIX + 3-digit serial, in CSV row order ----------
// Example: SARA-WS3-001. To use your own numbers, fill the optional reg_no column in participants.csv.
#let reg-prefix = "SARA-WS3-"
#let reg-digits = 2

// ---------- how many extra numbered BLANK forms to print for walk-ins (after the CSV rows) ----------
#let extra-blank-forms = 5

// ---------- every attendance sheet lists at least this many rows (spare rows are numbered too) ----------
#let attendance-min-rows = 22

// ---------- the five learning days ----------
#let days = (
  (date: "25 December 2026", short: "25 Dec", weekday: "Friday",
   topic: "Getting started: R/RStudio, data types, importing data and tidy data",
   guest: "Online guest talk: Visualising Spatial Data in R by Dr. Emi Tanaka"),
  (date: "26 December 2026", short: "26 Dec", weekday: "Saturday",
   topic: "Describing data: summary statistics, tables, distributions and ggplot2",
   guest: "Online guest talk: From Data to Models: Hands-On Machine Learning with R by Dr. Sandra Barragán"),
  (date: "27 December 2026", short: "27 Dec", weekday: "Sunday",
   topic: "From sample to population: sampling, probability and confidence intervals",
   guest: "Correlation vs. Causation by Victoria Muchoki"),
  (date: "28 December 2026", short: "28 Dec", weekday: "Monday",
   topic: "Testing ideas: hypothesis tests, t-test, chi-square and ANOVA",
   guest: "Online guest talk: Working with APIs and Web Scraping in R by Dr. Gastón Becerra"),
  (date: "29 December 2026", short: "29 Dec", weekday: "Tuesday",
   topic: "Relationships and reporting: correlation, regression and sharing results; closing ceremony",
   guest: "Online guest talk: Using LLMs for Qualitative Coding in R by Dr. Gastón Becerra"),
)

// ---------- fee categories (key = word that must appear in the "category" column of the CSV) ----------
// seats: planned seats (none = no fixed number, counted within regular seats)
#let categories = (
  (key: "free", label: "Free seat", fee: "₹0", seats: 5),
  (key: "early", label: "Early bird", fee: "₹3,600", seats: 8),
  (key: "regular", label: "Regular", fee: "₹6,000", seats: 8),
  (key: "supporter", label: "Supporter", fee: "₹8,000 or more", seats: none),
)
