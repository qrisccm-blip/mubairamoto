MUBAIRA MOTORS SITE: ADDING CARS AND IMAGES (no code editing)
=============================================================
Workflow: add or change car folders -> double-click update-cars.bat -> open index.html.
(Windows only. update-cars.bat needs build-cars.ps1 beside it. Keep both in the site folder.)

CAR FOLDERS  (images\cars\)
  The folder you put a car in decides where it appears on the site:

  images\cars\family\                 -> Families
  images\cars\everyday\               -> Everyday drivers
  images\cars\business\transport\     -> Business, "Passenger transport" tab
  images\cars\business\trucks\        -> Business, "Trucks and construction" tab

  Make one folder per car, named:   YEAR Make Model
  Examples:  2016 Toyota Hiace Super GL     2015 Nissan X-Trail     2012 Scania R-Series Tipper
  (Year first, then make, then model. Spaces and capitals are fine. This name is shown on the site.)

  Inside each car folder put:
    main.jpg    the photo (landscape, about 1200x900, under 300 KB)
    info.txt    the details, one per line (see below)

EXTRA PHOTOS AND THE DETAILS PAGE
  Clicking a car opens its details page. Every photo in the car's folder appears in that page's gallery.
  main.jpg is the photo used on the card and shown first. Add more as anything.jpg (front.jpg, interior.jpg, back.jpg...).
  Photos are shown in alphabetical order after main.jpg. Use .jpg, .jpeg, .png or .webp.
  After adding photos, run update-cars.bat again.

SAME MODEL IN DIFFERENT COLOURS
  Make a separate folder for each one and put the colour in the name:
    2015 Honda Fit Pearl White      2015 Honda Fit Silver      2015 Honda Fit Blue
  Each has its own photos, price and mileage. On the details page, cars with the same year, make and
  model are listed under "More like this" so visitors can jump between colours.

CATEGORY TILE PHOTOS
  images\categories\family.jpg, everyday.jpg, business.jpg are the three big tiles at the top (about 900x700).
  The text sits over the bottom of the photo, so keep the vehicle in the upper-middle.

INFO.TXT  (plain Notepad file, name it exactly info.txt)
    type=SUV
    km=72000
    price=7500
    sold_month=2
    sold_year=11
  type        label above the car name (Sedan, SUV, Van, Tipper...). Optional.
  km          mileage. Optional.
  price       the supplier price in dollars (for example the BE FORWARD price). The site adds the 5% itself. If missing, the card says "Ask us".
  color        colour, shown on the details page. Optional.
  transmission Automatic or Manual. Optional.
  fuel         Petrol, Diesel, Hybrid... Optional.
  engine       for example 1.3L. Optional.
  seats        for example 7. Optional.
  description  one or two sentences about the car. Optional.
  sold_month  how many of this model you sold this month  } used for "Our most bought".
  sold_year   how many you sold this year                 } Optional, default 0.

MOVING A CAR TO ANOTHER CATEGORY: move its folder, then run update-cars.bat.
REMOVING A CAR: delete its folder, then run update-cars.bat.

DELIVERED AND HAPPY SECTION  (images\delivered\)
  One folder per delivery. Start the folder name with the date so the newest shows first:
    images\delivered\2026-11 Tendai M - Hiace\
  Inside put the handover photo (photo.jpg) and an info.txt:
    client=Tendai M.
    city=Harare
    date=November 2026
    car=2016 Toyota Hiace Super GL
    quote=Smooth from payment to delivery. The van arrived exactly as promised.
  MORE PHOTOS AND VIDEOS: put as many as you like in the same delivery folder (photos .jpg/.jpeg/.png/.webp,
  videos .mp4/.webm/.m4v). The card shows photo.jpg and a "3 photos, 1 video" tag. Clicking the card opens
  a viewer with every photo and video, the client's words, and a "Get a delivery like this" WhatsApp button.
  Keep videos short (under about 30 seconds, ideally under 20 MB, MP4 H.264) so the page stays fast.
  All lines are optional. Then run update-cars.bat. The first 6 show, with a "Show more deliveries" button for the rest.
  Loose photos placed directly in images\delivered\ (like delivered-01.jpg) are turned into their own folder by
  update-cars.bat, with an empty info.txt next to the photo. Open that info.txt, fill in the lines, and run the .bat again.
  Only use real client names and quotes, and ask the client's permission first.
  The two sample folders are placeholders: delete them.

OTHER IMAGES  (all optional, lowercase, .jpg)
    images\hero\hero.jpg                                 wide photo behind the top of the page (about 1920x1000)
    images\categories\family.jpg  everyday.jpg  business.jpg   the three big tiles (about 900x700)

NOTES
  Missing images show a navy and gold placeholder, so you can add them gradually.
  If something does not update, press Ctrl+F5 in the browser.
  Settings at the top of the script in index.html: WA (your WhatsApp number) and MARKUP (1.05 = +5%).
  The 12 folders included are samples with made-up prices. Delete them and add your real cars.

=====================================================================
NEW FEATURES (what each one needs from you)
=====================================================================
ORIGIN COUNTRY ON CARS
  Add one line to a car's info.txt:   country=Japan        (or UK, Singapore, Dubai ...)
  The card shows a small country tag, the details page shows "Imported from", and a
  "Browse by origin" row of filter buttons appears automatically once cars come from 2 or more countries.

FAQ  (content\faq.txt)
  Questions start with Q: and answers with A:. Lines starting with # are ignored. Run update-cars.bat after editing.
  The included answers only repeat what the site already says. Add your real answers (timelines, duties,
  payment methods) using the examples at the bottom of the file. With no questions in the file, the section hides.

ABOUT  (content\about.txt and images\about\photo.jpg)
  Fill in name, role, location and your story, add a portrait photo, run update-cars.bat.
  While name and story are empty the About section stays hidden.

"TELL US WHAT YOU WANT" FORM
  Nothing to set up. The visitor's choices open WhatsApp with a ready-made message.

SHORTLIST
  Visitors tap the heart on any car. Their saved cars are remembered on their device, and a "Shortlist" button
  sends the whole list to you in one WhatsApp message.

TRACKING LINKS
  Open links.html in your browser, copy the link for each place you advertise (Instagram, Facebook, business
  card...). Visitors arriving through ?ref=instagram send WhatsApp messages that end with "(via instagram)".
  Optional visitor stats: create a free account at goatcounter.com, then put your name in GOATCOUNTER at the top
  of the script in index.html. It then also counts WhatsApp button clicks.

LINK PREVIEWS
  The preview picture is images\share.jpg (1200x630). Replace it with your own logo artwork if you like.
  The preview tags in index.html point at https://mubairamotors.com/ . If your site lives at a different address,
  change the two lines that contain it (og:url and og:image). Preview pictures are per site, not per car.

AUTOMATIC PHOTO SHRINKING
  When you run update-cars.bat, photos wider or taller than 1600 px are shrunk (JPG quality 82) so the site stays fast.
  The untouched originals are first copied to a folder called mubaira-originals next to your site folder.
  To turn this off, set $ResizeImages = $false at the top of build-cars.ps1. Videos are not changed.

=====================================================================
SECURITY AND TRUST
=====================================================================
FOOTER DETAILS  (content\business.txt)
  Fill in your company name, address, email, opening hours and registration number, then run update-cars.bat.
  Your phone number is already shown (PHONE_TEXT near the top of the script in index.html).
PRIVACY PAGE  (privacy.html)
  Linked from the footer. It says the site sets no cookies. Read it once and edit anything that is not true for you.
  If you ever add Facebook Pixel, Google Analytics or ads, the site WILL use cookies and you must update this page
  and add a consent banner. Ask me and I will add one.
SECURITY SETTINGS
  index.html contains a Content-Security-Policy line in the <head>. It only allows the site's own files, Google Fonts
  and GoatCounter. If you later add a new service (a map, a video embed, a chat widget) and it stops working,
  that line is the reason. Ask me to add the service to it.
OTHER FILES
  robots.txt and sitemap.xml help search engines. links.html is only for use on your own computer: you do not need
  to upload it. The two files assume the address https://mubairamotors.com/ , change it if yours differs.

=====================================================================
ON THE WAY  (images\ontheway\)  AND THE TWO WHATSAPP NUMBERS AND OTHER SETTINGS  (content\settings.txt)
  You no longer need to edit index.html. Open content\settings.txt in Notepad, change it, save, then double-click
  update-cars.bat and upload (cars-data.js must go up too). It holds:
    number1=, number2=, ...   your WhatsApp numbers, written however you like (+263 78 535 4761)
    mode=                     single, split (50/50) or weighted (biased)
    single=                   for mode=single: 1 uses number1, 2 uses number2
    weights=                  for mode=weighted, e.g. 80,20
    shuffle=                  raise by 1 to give everyone a fresh random number
    group=, markup=, goatcounter=   WhatsApp group link, percentage added to prices, optional statistics name
  The footer only lists the number(s) currently in use. If the file has a mistake, the bat window tells you.

=====================================================================
CURRENT STEALS  (images\cars\steals\)
=====================================================================
  Works exactly like a normal car folder (photos plus info.txt), placed in images\cars\steals\.
  Extra lines in info.txt:  usual=18500 (the usual price, shown crossed out with a "Save $..." badge)
  and tag=One only (optional label). The section sits after "Our most bought" and hides itself when empty.
  Steals are not counted in "Our most bought". See images\cars\steals\README.txt.
