3RD SARA WINTER SCHOOL: attendance, student details and registration forms (Quarto + Typst)

ONE CSV DRIVES EVERYTHING:  participants.csv  (open in Excel or Google Sheets)
  Columns: name, gender, category, organisation, designation, mobile, email, city, first_gen,
           amount, payment_date, utr, photo, notes, status, reg_no
  - category: Free seat / Early bird / Regular / Supporter   (the first word that matches is used)
  - photo: file name of the passport photo saved in the photos/ folder (leave empty = blank photo box)
  - status: write Withdrawn (or Cancelled) to drop a person from forms and attendance without
            changing anyone else's registration number
  - reg_no: leave empty for the automatic number, or type your own to override it
  Save from Excel as "CSV UTF-8 (Comma delimited)". Hindi names work.

REGISTRATION NUMBER (automatic): SARA-WS3-001, 002, 003... by the row order of the CSV.
  Always ADD new participants at the BOTTOM so earlier numbers never change.
  Settings (prefix, digits, extra blank forms, spare attendance rows, daily topics, contacts, seat
  counts) are in _config.typ.

THREE PDFs (each is one .qmd file)
  attendance.qmd         -> attendance.pdf        one page per day, 25 to 29 Dec, plus a one-page
                                                  summary of days attended and certificate eligibility
  student-details.qmd    -> student-details.pdf   seat summary and a table of everyone registered
  registration-form.qmd  -> registration-form.pdf one A4 page per participant, prefilled from the CSV,
                                                  with a passport-photo box and the registration number,
                                                  then extra numbered BLANK forms for walk-ins

TO MAKE THE PDFs
  1. Replace the 9 SAMPLE rows in participants.csv with real participants. Delete photos/sample-*.jpg.
  2. In _config.typ set   #let draft = false   (this removes the red "SAMPLE DATA" header).
  3. Run:   quarto render        (renders all three; or:  quarto render attendance.qmd)
  Keep the fonts/ folder in place. Needs Quarto 1.4 or newer.

PRINT TIPS
  Print registration-form.pdf at 100% (not "fit to page"). Blank forms already carry their numbers,
  so a walk-in's form can be filled by hand and the person added to the CSV at the matching row.
