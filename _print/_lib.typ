// =====================================================================
//  Helpers shared by attendance.qmd, student-details.qmd and registration-form.qmd
//  (nothing to edit here; change event details in _config.typ)
// =====================================================================

// ---------- colours and fonts (SARA green and gold) ----------
#let green = rgb("#10251f")
#let green-dark = rgb("#123428")
#let gold = rgb("#C99A2E")
#let ink = rgb("#1f2a26")
#let grey = rgb("#5b6b64")
#let line-grey = rgb("#c3cdc8")
#let tint = rgb("#EEF3F0")
#let soft = rgb("#DCE6E1")
#let red = rgb("#B3261E")

// Header styling, switched by `ink-saver` in _config.typ:
// full colour = solid green block with white text; ink saver = green outline with dark text
#let hdr-fill = if ink-saver { none } else { green }
#let hdr-stroke = if ink-saver { 1.2pt + green } else { none }
#let hdr-kicker = if ink-saver { green } else { gold }
#let hdr-title = if ink-saver { green-dark } else { white }
#let hdr-sub = if ink-saver { grey } else { soft }

// Noto Serif Devanagari is the fallback, so Hindi names and the rupee sign just work
#let f-body = ("Lora", "Noto Serif Devanagari")
#let f-label = ("Quicksand", "Noto Serif Devanagari")

// ---------- registration number (automatic, from the row position in participants.csv) ----------
#let pad-num(n) = {
  let s = str(n)
  while s.len() < reg-digits { s = "0" + s }
  s
}
#let reg-number(n) = reg-prefix + pad-num(n)

// ---------- reading participants.csv ----------
#let mk(i, r) = {
  let g(k) = r.at(k, default: "").trim()
  let ov = g("reg_no")
  // a bare file name like "anita.jpg" is looked up in the photos/ folder; Windows back-slashes are fixed
  let ph = g("photo").replace("\\", "/")
  (
    n: i,
    reg: if ov != "" { ov } else { reg-number(i) },
    name: g("name"), gender: g("gender"), category: g("category"),
    org: g("organisation"), role: g("designation"),
    mobile: g("mobile"), email: g("email"), city: g("city"),
    first-gen: g("first_gen"), social: g("social_category"), utr: g("utr"), amount: g("amount"),
    pay-date: g("payment_date"),
    photo: if ph == "" { "" } else if ph.contains("/") { ph } else { "photos/" + ph },
    notes: g("notes"),
    // a participant who withdraws keeps the row (so numbers never shift) and gets "Withdrawn" here
    withdrawn: lower(g("status")).contains("withdr") or lower(g("status")).contains("cancel"),
  )
}

// Column names are cleaned first (Excel can hide a byte-order mark before the first name, and
// capital letters or spaces should not matter), so "Name", " name" and "name" all work.
#let clean-key(k) = lower(k.replace("\u{feff}", "").trim())

// every row that has a name; numbered 1, 2, 3... in the order of the file
#let rows() = {
  csv("participants.csv", row-type: dictionary)
    .map(r => {
      let d = (:)
      for (k, v) in r { d.insert(clean-key(k), v) }
      d
    })
    .filter(r => r.at("name", default: "").trim() != "")
    .enumerate(start: 1)
    .map(((i, r)) => mk(i, r))
}

#let blank-row(i) = mk(i, (:))

// participants who are still attending (withdrawn rows are skipped, but keep their numbers)
#let active() = rows().filter(r => not r.withdrawn)

// Rows for the attendance sheets: active participants, then spare rows up to `attendance-min-rows`.
// Spare rows carry the next free registration numbers only as far as extra blank forms are printed.
#let attendance-rows() = {
  let all = rows()
  let act = all.filter(r => not r.withdrawn)
  let spare = calc.max(attendance-min-rows - act.len(), 0)
  let extra = range(spare).map(k => {
    let r = blank-row(all.len() + k + 1)
    if k < extra-blank-forms { r } else { (..r, reg: "") }
  })
  (act + extra).enumerate(start: 1).map(((s, r)) => (..r, sr: s))
}

// row height shrinks a little when there are more than 22 rows, so each day still fits one page
#let row-h(n) = if n <= 22 { 0.82cm } else if n <= 26 { 0.7cm } else { 0.6cm }

// ---------- small data helpers ----------
#let cat-of(s) = {
  let l = lower(s)
  // "supporter" is checked before "regular", so "Supporter (regular seat)" counts as a supporter
  let order = categories.sorted(key: c => if c.key == "supporter" { 0 } else { 1 })
  let hit = order.find(c => l.contains(c.key))
  if hit == none { (key: "other", label: if s == "" { "-" } else { s }, fee: "", seats: none) } else { hit }
}

#let gender-of(s) = {
  let l = lower(s)
  if l == "" { "-" } else if l.starts-with("f") or l.starts-with("w") { "Female" } else if l.starts-with("m") { "Male" } else { "Other" }
}
#let yes(s) = lower(s).starts-with("y")

// Social category options (column social_category in participants.csv). The match ignores capitals;
// "General" or "EWS" alone also counts as "General / EWS", and "Prefer..." as "Prefer not to say".
#let social-options = ("SC", "ST", "OBC", "General / EWS", "Prefer not to say", "Other")
#let social-is(s, key) = {
  let v = lower(s.trim())
  if key == "General / EWS" { v.starts-with("gen") or v.starts-with("ews") }
  else if key == "Prefer not to say" { v.starts-with("prefer") }
  else { v == lower(key) }
}

#let amt(r) = {
  let s = r.amount.replace(",", "").replace("₹", "").replace("Rs.", "").replace("Rs", "").trim()
  if s == "" { 0.0 } else { float(s) }
}

// Indian digit grouping: 1,23,456
#let inr(x) = {
  let v = calc.round(float(x), digits: 2)
  let s = str(calc.abs(v))
  let parts = s.split(".")
  let ip = parts.at(0)
  let dec = if parts.len() > 1 and parts.at(1) != "0" { parts.at(1) } else { "" }
  if dec.len() == 1 { dec = dec + "0" }
  let out = ip
  if ip.len() > 3 {
    let rest = ip.slice(0, -3)
    let groups = ()
    while rest.len() > 2 {
      groups.push(rest.slice(-2))
      rest = rest.slice(0, -2)
    }
    if rest.len() > 0 { groups.push(rest) }
    out = groups.rev().join(",") + "," + ip.slice(-3)
  }
  (if v < 0 { "-" } else { "" }) + out + (if dec != "" { "." + dec } else { "" })
}

// ---------- page setup, used as:  #show: setup.with(flipped: true) ----------
#let setup(body, flipped: false, footer-on: true, margin: (x: 1.5cm, top: 1.9cm, bottom: 1.7cm)) = {
  set page(
    paper: "a4", flipped: flipped, margin: margin,
    header: grid(columns: (1fr, auto, 1fr), align: horizon,
      if draft {
        text(size: 8pt, fill: red, weight: "bold")[SAMPLE DATA, NOT FOR USE]
      } else { [] },
      image("sara-logo.png", height: 0.9cm),
      [],
    ),
    footer: if footer-on {
      context {
        set text(size: 8pt, fill: grey)
        line(length: 100%, stroke: 0.5pt + line-grey)
        v(-3pt)
        grid(columns: (1fr, auto),
          [#event.org · #event.title: #event.course],
          [Page #counter(page).get().first() of #counter(page).final().first()])
      }
    } else { none },
  )
  set text(font: f-body, size: 10pt, fill: ink, lang: "en", hyphenate: false)
  set par(leading: 0.6em, justify: false)
  body
}

#let th(body) = table.cell(fill: hdr-fill, ..(if ink-saver { (stroke: (bottom: 1.4pt + green)) } else { (:) }), text(font: f-label, fill: hdr-title, weight: "bold", size: 8.5pt, body))

// One line of text that always fits its box: long text is shrunk (down to `floor` of the size),
// and only if it is still too long is the rest clipped. Used wherever a row or field has a fixed height.
#let fit-line(s, size: 10pt, floor: 0.62, fill: ink, weight: "regular") = layout(sz => {
  let t = text(size: size, weight: weight, s)
  let w = measure(t).width
  let f = if w > sz.width { calc.max(sz.width / w * 0.97, floor) } else { 1 }
  let shown = text(size: size * f, fill: fill, weight: weight, s)
  // the inner box is as wide as the text, so it can never wrap; the outer box trims any overflow
  box(width: sz.width, height: size * 1.35, clip: true, box(width: measure(shown).width + 2pt, shown))
})

// green banner at the top of attendance and details pages
#let banner(kicker, title, right-top: none, right-bottom: none) = block(width: 100%, fill: hdr-fill, stroke: hdr-stroke, radius: 6pt, inset: (x: 12pt, y: 9pt))[
  #grid(columns: (1fr, auto), gutter: 10pt, align: horizon,
    [
      #text(font: f-label, size: 8pt, fill: hdr-kicker, weight: "bold", tracking: 1pt)[#upper(kicker)] \
      #text(size: 15pt, weight: "bold", fill: hdr-title)[#title] \
      #text(size: 9pt, fill: hdr-sub)[#event.venue]
    ],
    if right-top != none {
      align(right)[
        #text(font: f-label, size: 8pt, fill: hdr-kicker, weight: "bold", tracking: 1pt)[#right-top] \
        #text(size: 15pt, weight: "bold", fill: hdr-title)[#right-bottom]
      ]
    },
  )
]

// ======================================================================
//  1. ATTENDANCE SHEETS
// ======================================================================
#let sign-line(label) = block(width: 100%, breakable: false)[
  #v(0.8cm)
  #line(length: 100%, stroke: 0.6pt + grey)
  #v(-3pt)
  #text(size: 8.5pt, fill: grey)[#label]
]

#let attendance-days() = {
  let rs = attendance-rows()
  for (di, d) in days.enumerate() {
    pagebreak(weak: true)
    banner("Attendance sheet", event.title + "\n" + event.course,
      right-top: "DAY " + str(di + 1) + " OF " + str(days.len()), right-bottom: d.weekday + ", " + d.date)
    v(5pt)
    text(size: 9pt)[*Topics:* #d.topic #if d.guest != none [ \ #text(fill: green)[#d.guest]] \ *Timing:* #event.timing. Please sign in the correct box, in ink.]
    v(6pt)
    table(
      columns: (1cm, 3cm, 4.6cm, 3.5cm, 3.5cm, 2.4cm),
      rows: (0.8cm,) + (row-h(rs.len()),) * rs.len(),
      stroke: 0.5pt + line-grey, inset: (x: 5pt, y: 2pt), align: horizon,
      table.header(th[Sr.], th[Reg. No.], th[Name of participant], th[Signature: morning], th[Signature: afternoon], th[Remarks]),
      ..rs.map(r => (text(size: 9pt)[#r.sr], text(size: 8.5pt)[#r.reg], fit-line(r.name, size: 9.5pt), [], [], [])).flatten(),
    )
    v(2pt)
    grid(columns: (1.8fr, 1fr, 1fr), gutter: 16pt,
      sign-line[Total present: morning #box(width: 1.3cm, line(length: 100%, stroke: 0.5pt + grey)) afternoon #box(width: 1.3cm, line(length: 100%, stroke: 0.5pt + grey))],
      sign-line[Faculty signature],
      sign-line[Coordinator signature],
    )
  }
}

// one page: tick the days attended; certificate only for all five days
#let attendance-summary() = {
  let rs = attendance-rows()
  pagebreak(weak: true)
  banner("Attendance summary", event.title + "\n" + event.course,
    right-top: "CERTIFICATE ELIGIBILITY", right-bottom: event.dates)
  v(5pt)
  text(size: 9pt)[Tick (✓) each day attended, using the daily sheets. A certificate is given to participants who attend *all five days*.]
  v(6pt)
  table(
    columns: (1cm, 2.6cm, 5.1cm, ..(1.2cm,) * days.len(), 1.8cm, 1.8cm),
    rows: (1.0cm,) + (row-h(rs.len()),) * rs.len(),
    stroke: 0.5pt + line-grey, inset: (x: 4pt, y: 2pt), align: horizon,
    table.header(th[Sr.], th[Reg. No.], th[Name of participant], ..days.map(d => th[#d.short]), th[Days (of 5)], th[Certificate]),
    ..rs.map(r => (text(size: 9pt)[#r.sr], text(size: 8.5pt)[#r.reg], fit-line(r.name, size: 9pt),
      ..(([],) * days.len()), [], [])).flatten(),
  )
  v(4pt)
  grid(columns: (1fr, 1fr), gutter: 16pt,
    sign-line[Prepared by],
    sign-line[Coordinator signature and date],
  )
}

#let attendance() = {
  attendance-days()
  attendance-summary()
}

// ======================================================================
//  2. STUDENT DETAILS
// ======================================================================
#let stat(label, value) = block(width: 100%, fill: tint, radius: 5pt, inset: (x: 9pt, y: 6pt))[
  #text(font: f-label, size: 7.5pt, weight: "bold", fill: grey, tracking: 0.6pt)[#upper(label)] \
  #text(size: 14pt, weight: "bold", fill: green-dark)[#value]
]

#let details() = {
  let all = rows()
  let rs = all.filter(r => not r.withdrawn)   // counts and totals use active participants only
  banner("Participant details", event.title + ": " + event.course,
    right-top: "REGISTERED", right-bottom: str(rs.len()) + " participants")
  v(8pt)

  let count-cat(c) = rs.filter(r => cat-of(r.category).key == c.key).len()
  let known = categories.map(c => count-cat(c)).sum(default: 0)
  let other = rs.len() - known
  let total-seats = categories.map(c => if c.seats == none { 0 } else { c.seats }).sum(default: 0)
  let female = rs.filter(r => gender-of(r.gender) == "Female").len()
  let male = rs.filter(r => gender-of(r.gender) == "Male").len()
  let paid = rs.map(r => amt(r)).sum(default: 0.0)

  grid(columns: (11.5cm, 1fr), gutter: 14pt, align: top,
    table(
      columns: (3.2cm, 3.1cm, 1.6cm, 2.1cm, 1.5cm), stroke: 0.5pt + line-grey, inset: (x: 5pt, y: 4pt),
      align: (left, left, center, center, center),
      table.header(th[Category], th[Fee], th[Seats], th[Registered], th[Open]),
      ..categories.map(c => (
        [#c.label], [#c.fee],
        [#if c.seats == none [-] else [#c.seats]],
        [#count-cat(c)],
        [#if c.seats == none [-] else [#calc.max(c.seats - count-cat(c), 0)]],
      )).flatten(),
      ..if other > 0 { ([Other category], [-], [-], [#other], [-]) } else { () },
      table.cell(fill: tint)[*Total*], table.cell(fill: tint)[],
      table.cell(fill: tint, align: center)[*#total-seats*],
      table.cell(fill: tint, align: center)[*#rs.len()*],
      table.cell(fill: tint, align: center)[*#calc.max(total-seats - rs.len(), 0)*],
    ),
    stack(dir: ttb, spacing: 8pt,
      grid(columns: (1fr, 1fr, 1fr), gutter: 8pt,
        stat("Women", female), stat("Men", male), stat("First-generation", rs.filter(r => yes(r.first-gen)).len()),
        stat("Fee received", "₹" + inr(paid)), stat("Free seats used", count-cat(categories.at(0))), stat("Details pending", rs.filter(r => r.mobile == "" or r.utr == "" and cat-of(r.category).key != "free").len()),
      ),
      // social category counts (people who left it empty are shown as "Not stated")
      block(width: 100%, fill: tint, radius: 5pt, inset: (x: 9pt, y: 6pt))[
        #text(font: f-label, size: 7.5pt, weight: "bold", fill: grey, tracking: 0.6pt)[SOCIAL CATEGORY] \
        #text(size: 9.5pt, fill: green-dark)[#(
          social-options.map(k => [#k *#rs.filter(r => social-is(r.social, k)).len()*]) +
          ([Not stated *#rs.filter(r => r.social == "").len()*],)
        ).join([ #h(3pt)·#h(3pt) ])]
      ],
    ),
  )
  v(10pt)

  table(
    columns: (0.9cm, 2.6cm, 3.0cm, 1.9cm, 4.3cm, 4.5cm, 2.5cm, 1.3cm, 1.5cm, 3.1cm),
    stroke: 0.5pt + line-grey, inset: (x: 4pt, y: 4pt), align: top,
    table.header(repeat: true, th[Sr.], th[Reg. No.], th[Name and gender], th[Category], th[College / organisation and designation], th[Contact], th[City], th[First-gen], th[Social category], th[Payment]),
    ..all.map(r => {
      let c = cat-of(r.category)
      (
        text(size: 8.5pt)[#r.n],
        text(size: 8pt)[#r.reg],
        [#text(size: 9pt, weight: "bold", fill: if r.withdrawn { grey } else { ink })[#r.name] \ #text(size: 8pt, fill: grey)[#gender-of(r.gender)]#if r.withdrawn [ · #text(fill: red, weight: "bold")[Withdrawn]]],
        text(size: 8.5pt)[#c.label],
        [#text(size: 8.5pt)[#r.org] \ #text(size: 8pt, fill: grey)[#r.role]],
        [#text(size: 8.5pt)[#r.mobile] \ #text(size: 8pt, fill: grey)[#r.email]],
        text(size: 8.5pt)[#r.city],
        text(size: 8.5pt)[#if r.first-gen == "" [-] else [#r.first-gen]],
        text(size: 8.5pt)[#if r.social == "" [-] else [#r.social]],
        [#text(size: 8pt)[#if r.utr == "" [-] else [UTR #r.utr]] \ #text(size: 8.5pt, weight: "bold")[#if r.amount == "" [-] else [₹#inr(amt(r))]]],
      )
    }).flatten(),
    table.cell(colspan: 8, align: right, fill: tint)[*Total fee received*],
    table.cell(fill: tint)[*₹#inr(paid)*],
  )
}

// ======================================================================
//  3. REGISTRATION FORM (one A4 page per participant)
// ======================================================================
#let lbl(t) = text(font: f-label, size: 7.8pt, weight: "bold", fill: grey, tracking: 0.6pt)[#upper(t)]

#let section(title) = block(width: 100%, above: 12pt, below: 5pt, sticky: true)[
  #text(font: f-label, size: 9pt, weight: "bold", fill: green, tracking: 1pt)[#upper(title)]
  #v(-5pt)
  #line(length: 100%, stroke: 0.8pt + gold)
]

// a label followed by a dotted line; a prefilled value sits on the line
#let field(label, value: "", h: 0.72cm) = grid(columns: (auto, 1fr), gutter: 6pt, align: bottom,
  text(size: 8.8pt)[#label],
  box(width: 100%, height: h,
    stroke: (bottom: (paint: rgb("#8aa095"), thickness: 0.6pt, dash: "dotted")),
    align(bottom + left, if value == "" { [] } else { fit-line(value, size: 10pt, floor: 0.6, fill: green-dark) })),
)

#let checkbox(on: false) = box(width: 9pt, height: 9pt, stroke: 0.8pt + ink, radius: 1.5pt, baseline: 1.5pt,
  if on {
    place(center + horizon, curve(stroke: 1.6pt + green,
      curve.move((0pt, 3pt)), curve.line((2.5pt, 5.5pt)), curve.line((7pt, 0pt))))
  })

#let opt(label, on: false) = box(baseline: 1.5pt)[#checkbox(on: on)#h(3pt)#text(size: 9pt)[#label]]
#let opts(..items) = items.pos().join(h(11pt))

#let photo-box(path) = block(width: 3.5cm, height: 4.5cm, inset: 0pt, clip: true,
  stroke: (paint: gold, thickness: 1.2pt, dash: "dashed"),
  if path != "" {
    image(path, width: 100%, height: 100%, fit: "cover")
  } else {
    align(center + horizon, text(size: 8pt, fill: grey)[Paste a recent \ passport-size \ photograph \ (3.5 × 4.5 cm) \ and sign across \ the corner])
  })

#let form(r) = {
  let cat = cat-of(r.category)
  let gl = lower(r.gender)
  let is-f = gl.starts-with("f") or gl.starts-with("w")
  let is-m = gl.starts-with("m")
  let is-o = gl != "" and not is-f and not is-m

  // ----- header -----
  block(width: 100%, fill: hdr-fill, stroke: hdr-stroke, radius: 7pt, inset: (x: 13pt, y: 10pt))[
    #grid(columns: (1fr, auto), gutter: 10pt, align: horizon,
      [
        #text(font: f-label, size: 7.8pt, fill: hdr-kicker, weight: "bold", tracking: 1pt)[PARTICIPANT REGISTRATION FORM · #upper(event.org)] \
        #text(size: 17pt, weight: "bold", fill: hdr-title)[#event.title] \
        #text(size: 9.5pt, fill: hdr-sub)[#event.course · #event.dates · #event.venue.split(",").slice(0, 2).join(",")]
      ],
      block(fill: white, radius: 6pt, inset: (x: 12pt, y: 6pt), stroke: 1.5pt + gold)[
        #align(center)[#lbl("Registration no.") \ #text(font: f-label, size: 15pt, weight: "bold", fill: green-dark)[#r.reg]]
      ],
    )
  ]
  v(8pt)

  // ----- participant details + photo -----
  grid(columns: (1fr, 3.5cm), gutter: 14pt, align: top,
    stack(spacing: 7pt,
      field(text()[Full name (as for certificate)], value: r.name),
      grid(columns: (auto, 1fr), gutter: 8pt, align: horizon,
        text(size: 8.8pt)[Gender],
        opts(opt("Female", on: is-f), opt("Male", on: is-m), opt("Other", on: is-o))),
      grid(columns: (1fr, 1fr), gutter: 12pt,
        field(text()[Mobile / WhatsApp], value: r.mobile),
        field(text()[Email], value: r.email)),
      field(text()[College / organisation], value: r.org),
      grid(columns: (1.5fr, 1fr), gutter: 12pt,
        field(text()[Course / designation], value: r.role),
        field(text()[City and state], value: r.city)),
    ),
    photo-box(r.photo),
  )
  v(9pt)
  [#text(size: 8.8pt)[I am a ] #h(4pt) #opts(opt("Bachelor's / Master's / MPhil / PhD student"), opt("Researcher or teacher"), opt("Other"))]
  v(8pt)
  [#text(size: 8.8pt)[First-generation learner (first in the family to study beyond school)] #h(6pt) #opts(opt("Yes"), opt("No"))]
  v(8pt)
  [#text(size: 8.8pt)[Social category (optional)] #h(6pt) #opts(..social-options.map(k => opt(k, on: social-is(r.social, k))))]

  // ----- seat category and payment -----
  section[Seat category and payment]
  opts(..categories.map(c => opt([#c.label (#c.fee)], on: c.key == cat.key)))
  v(4pt)
  grid(columns: (1fr, 1.5fr, 1fr), gutter: 12pt,
    field(text()[Amount paid (₹)], value: if r.amount == "" { "" } else { inr(amt(r)) }),
    field(text()[UTR / transaction ref.], value: r.utr),
    field(text()[Date of payment], value: r.pay-date),
  )
  v(2pt)
  text(size: 8pt, fill: grey, style: "italic")[A paid seat is confirmed only after SARA verifies the payment. Free-seat winners: attach a screenshot of the SARA confirmation email.]

  // ----- stay and needs -----
  section[Stay and special needs]
  grid(columns: (1fr, 1fr), gutter: 12pt,
    field(text()[Arrival (date, time)], value: ""),
    field(text()[Departure (date)], value: ""),
  )
  v(2pt)
  field(text()[Accessibility or health needs (optional)], value: "")

  // ----- consent and declaration -----
  section[Consent and declaration]
  text(size: 8.8pt)[SARA may share photographs and videos taken during the programme on its website and social media.]
  linebreak()
  v(2pt)
  opts(opt("I agree"), opt("I do not agree"))
  v(4pt)
  par(justify: true, text(size: 8.6pt)[I confirm that the information above is correct. I will follow the rules of the premises: vegetarian food only, and no alcohol, smoking or tobacco. I understand that the certificate is given only to participants who attend all five days.])
  v(2pt)
  grid(columns: (1fr, 1fr), gutter: 24pt,
    field(text()[Signature of participant], value: "", h: 1.2cm),
    field(text()[Date], value: "", h: 1.2cm),
  )

  // ----- office use -----
  v(10pt)
  block(width: 100%, fill: tint, radius: 6pt, stroke: 0.6pt + line-grey, inset: (x: 11pt, y: 8pt))[
    #lbl("For office use only") \
    #v(3pt)
    #grid(columns: (1fr, 1fr, 1fr, 1fr), gutter: 10pt, align: horizon,
      opt("UTR matched"), opt("ID proof seen"), opt("Photo received"), opt("Seat confirmed"))
    #v(2pt)
    #grid(columns: (1fr, 1fr), gutter: 18pt,
      field(text()[Form received by], value: "", h: 0.8cm),
      field(text()[Signature and date], value: "", h: 0.8cm),
    )
  ]
  v(6pt)
  align(center, text(size: 8pt, fill: grey)[
    Please bring: laptop and charger · one passport-size photograph · ID proof · warm clothes \
    #event.contacts · #event.email \
    #event.website
  ])
}

// one page per participant, then the extra numbered blank forms for walk-ins
#let registration-forms() = {
  let all = rows()
  // withdrawn participants get no form, but their numbers stay reserved; blank forms continue after the last row
  let rs = (
    all.filter(r => not r.withdrawn)
      + range(all.len() + 1, all.len() + extra-blank-forms + 1).map(i => blank-row(i))
  )
  for (i, r) in rs.enumerate() {
    if i > 0 { pagebreak() }
    form(r)
  }
}
