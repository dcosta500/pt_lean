import Law.Common

/-!
# Varios batch 2021 — DL 3/2002 (tractor ROPS approval), DL 43/2002, DL 226/2005, DL 10/2006 (Casa Pia
# property sales), DL 163/2007 (CEGER staff), DL 200/2008, DL 73/2008 (permanent representations),
# DL 9/2009 (hunting/fishing guards), DL 176/2009 (medical career)

## Articles formalized (text read from `data/dre.sqlite3`)
* DL 3/2002 anexo art. 10 and art. 19 (extension of the CE approval: unballasted mass at most 5 % above the
  reference mass; art. 10 also wheelbase / moment of inertia not above the reference; identical fixing; the
  judgement conditions as `Bool` inputs), art. 14 (scope of chapter III: clearance ≤ 600 mm, track < 1150 mm,
  mass 600–3000 kg).
* DL 43/2002 art. 11 (entry into force 30 days after publication, DR of 2002-03-02).
* DL 226/2005 art. 6 (revocation 90 days after publication of the portaria of art. 2 n.º 1, a parameter).
* DL 10/2006 art. 13 (10-day advance publicity: editais, two consecutive newspaper issues, places), art. 15
  (ties: licitação, compropriedade, covering, lottery; withdrawal only after a postponement > 90 days), art. 19
  (escritura within one month of the notification), art. 22 (lapse: new organic law or 16 months; repristination
  of DL 50/2001 only in case b)).
* DL 163/2007 art. 5 (≤ 70 % of filled posts held by unattached commissioners, 1/2/3-year commissions, automatic
  renewal absent notice 30 days before the term), art. 6 (integration on cessation: before / after five years,
  option), art. 8 (no overtime pay; supplement ≤ 30 % of base pay, counted as vencimento).
* DL 200/2008 art. 11 (applies to centrals created after entry into force; existing ones adapt within 6 months).
* DL 73/2008 art. 7 (free delivery, three-month access code), art. 8 (24-hour deadline), art. 14 (90-day pilot
  at the listed services; extension by despacho afterwards).
* DL 9/2009 art. 2 n.º 1 h) (weapons at no less than 10 m), art. 3 (15-day AFN check, tacit non-opposition;
  several employers subject to art. 6 n.º 2), art. 6 (≤ 5000 ha per guard), art. 8 (mandatory items; card valid
  one year, renewable).
* DL 176/2009 art. 5 (grades: especialista; consultor after curricular evaluation, test and five years as
  especialista), art. 7-B n.º 1 a) (list of at most 1900 users / 2358 weighted units), art. 14 (admission to the
  three categories), art. 15-A (working time: 8 h / 40 h, ≤ 18 h urgency in ≤ 2 shifts of ≤ 12 h, overtime paid
  beyond 144 h in 8 weeks, average ≤ 48 h over 6 months, ≤ 6 h extra urgency per week).

## Modelling choices and readings
* Day periods are consecutive calendar days (`Date.addDays`), start day not counted. Month periods use
  `addMonths`: same day number, clamped to the last day of a shorter month (the statutes do not say).
  Entry-into-force dates not given in the batch text (DL 10/2006, DL 200/2008, DL 73/2008) are parameters.
* DL 3/2002 «não exceda em mais de 5 %»: `100·m ≤ 105·ref`. «compreendida entre 600 kg e 3000 kg»: inclusive.
* DL 10/2006 art. 13 n.º 3 «com igual antecipação»: both newspaper issues at least 10 days before the opening.
  Art. 15 n.º 2: the licitação needs at least two of the top bidders present (n.º 3 covers the one-present case).
* DL 163/2007 art. 6 n.º 2: «antes de decorridos cinco anos» is `cessation < start + 5 years`, «período superior a
  cinco anos» is `cessation > start + 5 years`.
* DL 176/2009 art. 7-B: «no máximo 1900 utentes, correspondentes a 2358 unidades ponderadas» is read as both caps.
  Art. 15-A n.º 3: the 6-month reference period is given as a number of weeks (parameter).
* Judgement facts ("elevada competência", "motivo" of the despacho, "mesma resistência", etc.) are `Bool` inputs.

## Findings
* `integration_exactly_five_years`: DL 163/2007 art. 6 n.º 2 gives the official whose commission
  ends the right to be integrated, but no category if it lasted exactly five years. Alínea a)
  applies «se a comissão de serviço cessar antes de decorridos cinco anos» and b) «se a comissão de
  serviço se prolongar por período superior a cinco anos». N.º 1 safeguards the rights of the
  previous posts, but does not set the category. The case can happen: by art. 5 n.º 4 the
  commissions «têm a duração de um, dois ou três anos», and n.º 5 renews them
  (`five_one_year_terms`). Arts. 5 to 8 still count: DL 16/2012 art. 12 revoked the act «com
  excepção dos artigos 5.º a 8.º»; that art. 12 is itself revoked by DL 43-B/2024 art. 17, but DL
  94/2024 arts. 9 n.º 4 and 17 apply them.

## Notes (not findings)
* DL 3/2002: every tractor satisfying the art. 10 extension conditions satisfies the art. 19 ones (art. 19 drops
  the wheelbase/inertia condition): `ext10_implies_ext19`.
* DL 176/2009: assistente graduado sénior is reachable no earlier than 8 years after the especialista grade
  (`senior_after_eight_years`). Art. 15-A: 144 h = 8 weeks × 18 h, so no paid urgency overtime arises while every
  week stays within the 18 h of n.º 2 (`no_overtime_within_weekly_cap`); n.º 4's 6 h fit n.º 3's 48 h average
  (`n4_fits_n3`).
* DL 43/2002 enters into force on 2002-04-01 (`entry43`).
* `integration_dirigente_long` is not a finding. DL 163/2007 art. 6 n.º 2 b) excludes the
  dirigentes on purpose («excepto o pessoal dirigente»). N.º 1 («salvaguardados todos os direitos
  inerentes aos seus anteriores cargos ou funções») is for every official, so it is not what tells
  this case from the finding.
* DL 163/2007 art. 5 jumps from n.º 7 to n.º 9 in the DB text (no n.º 8): DB/drafting artefact.
* DL 200/2008 art. 11: two numbers run together on one line in the DB text; read as n.º 1 and n.º 2.

## Left out
DL 9/2009 art. 2 other functions (descriptive lists); DL 176/2009 art. 7-B functions lists other than the list
size; DL 163/2007 art. 5 n.ºs 6, 7, 9 and art. 6 n.ºs 4–5 (competence / creation of posts).
-/

namespace Law.Acts.Varios.P2021

open Law

/-! ## Helpers -/

/-- `k` months later: same day number, clamped to the last day of the target month (reading). -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  let y := t.y + m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- `a` is at least `k` calendar days before `b`. -/
def daysBefore (a b : Date) (k : Nat) : Prop := a.toDays + k ≤ b.toDays

/-! ## DL 3/2002 anexo — CE approval of protective structures -/

/-- Data of the tractor model for which an extension is requested, compared with the tested reference. -/
structure Extension where
  massKg : Nat            -- unballasted mass of the tractor
  refMassKg : Nat         -- reference mass used for the tests
  wheelbaseOrInertiaOk : Bool  -- wheelbase or moment of inertia (rear axle) not above the reference
  sameFixing : Bool       -- identical form and points of fixing
  sameSupports : Bool     -- supporting components: same resistance and position
  zoneProtected : Bool    -- critical dimensions keep the clearance zone protected after deformation

/-- Mass condition: «não exceda em mais de 5 % a massa de referência». -/
def massOk (e : Extension) : Bool := 100 * e.massKg ≤ 105 * e.refMassKg

/-- Source: DL 3/2002 [anexo] art. 10 n.º 2 (vigor 1900-01-01). Extension granted by the authority of the initial
approval when a) mass ≤ ref + 5 %, b) wheelbase / inertia not above reference, c) identical fixing, d) supports
equal, e) clearance zone still protected. -/
def extension10 (e : Extension) : Bool :=
  massOk e && e.wheelbaseOrInertiaOk && e.sameFixing && e.sameSupports && e.zoneProtected

/-- Source: DL 3/2002 [anexo] art. 19 n.º 2 (vigor 1900-01-01). Chapter III extension: a) mass ≤ ref + 5 %,
b) identical fixing, c) supports equal, d) clearance zone still protected (no wheelbase condition). -/
def extension19 (e : Extension) : Bool :=
  massOk e && e.sameFixing && e.sameSupports && e.zoneProtected

theorem ext10_implies_ext19 (e : Extension) (h : extension10 e = true) : extension19 e = true := by
  simp [extension10, extension19] at *
  exact ⟨⟨⟨h.1.1.1.1, h.1.1.2⟩, h.1.2⟩, h.2⟩

/-- Source: DL 3/2002 [anexo] art. 14 (vigor 1900-01-01). Chapter III applies to tractors (DL 291/2000 art. 2 n.º 1)
with a) clearance of both axles ≤ 600 mm, b) minimum track of the larger-tyre axle < 1150 mm with the other-axle
alignment condition, or both tracks < 1150 mm when tyres are equal, c) mass 600–3000 kg (inclusive reading). -/
def chapterIII (isTractor : Bool) (clearanceMm bigAxleTrackMm otherTrackMm : Nat) (sameTyres otherAligns : Bool)
    (massKg : Nat) : Bool :=
  isTractor && clearanceMm ≤ 600 && bigAxleTrackMm < 1150 && otherAligns &&
  (!sameTyres || otherTrackMm < 1150) && 600 ≤ massKg && massKg ≤ 3000

/-! ## DL 43/2002, DL 226/2005 -/

/-- Publication date of DL 43/2002 (DR n.º 52/2002 of 2002-03-02, from the DB header). -/
def pub43 : Date := ⟨2002, 3, 2⟩

/-- Source: DL 43/2002 [corpo] art. 11 (vigor 1900-01-01). Entry into force 30 days after publication. -/
def entry43 : Date := pub43.addDays 30

theorem entry43_date : entry43 = ⟨2002, 4, 1⟩ := by decide +kernel

/-- Source: DL 226/2005 [corpo] art. 6 (vigor 2006-01-02). DL 740/74 art. 1 and its annexed regulations are revoked
90 days from the publication of the portaria of art. 2 n.º 1 (parameter). -/
def revocation226 (portariaPub : Date) : Date := portariaPub.addDays 90

/-! ## DL 10/2006 — sale of property (Casa Pia) -/

/-- Publicity actually carried out before the opening of the proposals. -/
structure Publicity where
  opening : Date
  editalJunta : Option Date          -- edital at the door of the junta de freguesia
  urban : Bool                       -- the property is a prédio urbano
  editalBuildingsAll : Option Date   -- latest date of the editais on the doors of each building (if urban)
  issue1 : Nat                       -- number of the first newspaper issue
  issue2 : Nat
  issue1Date : Date
  issue2Date : Date
  mentionsAll : Bool                 -- n.º 4: service, day, hour, place, goods, base value

/-- Source: DL 10/2006 [corpo] art. 13 n.ºs 2–4 (vigor 1900-01-01). Editais at the junta (and on each urban
building) at least 10 days before the opening; announcements in two consecutive issues with the same advance;
the n.º 4 mentions. -/
def publicityOk (p : Publicity) : Prop :=
  (∃ d, p.editalJunta = some d ∧ daysBefore d p.opening 10) ∧
  (p.urban = true → ∃ d, p.editalBuildingsAll = some d ∧ daysBefore d p.opening 10) ∧
  p.issue2 = p.issue1 + 1 ∧ daysBefore p.issue1Date p.opening 10 ∧ daysBefore p.issue2Date p.opening 10 ∧
  p.mentionsAll = true

inductive TieOutcome | single | coOwnership | licitacao | coverByPresent | lottery
  deriving DecidableEq, Repr

/-- Source: DL 10/2006 [corpo] art. 15 n.ºs 2–3 (vigor 1900-01-01). Highest price offered by `top` bidders, of
whom `present` attend: one bidder → no tie; joint declaration of co-ownership → co-ownership; ≥ 2 present →
licitação; one present who covers the others → his proposal; otherwise lottery. -/
def tie15 (top present : Nat) (coOwnershipDeclared presentCovers : Bool) : TieOutcome :=
  if top ≤ 1 then .single
  else if coOwnershipDeclared then .coOwnership
  else if 2 ≤ present then .licitacao
  else if present = 1 ∧ presentCovers then .coverByPresent
  else .lottery

/-- Source: DL 10/2006 [corpo] art. 15 n.º 4 (vigor 1900-01-01). A proposal may be withdrawn only if the opening
is postponed by more than 90 days after the first designated date. -/
def mayWithdraw15 (firstDesignated actualOpening : Date) : Bool :=
  decide (firstDesignated.toDays + 90 < actualOpening.toDays)

/-- Source: DL 10/2006 [corpo] art. 19 (vigor 1900-01-01). The escritura must take place within one month of the
notification of the accepted bidder. -/
def escrituraDeadline (notification : Date) : Date := addMonths notification 1

inductive LapseCause | newOrganicLaw | sixteenMonths deriving DecidableEq, Repr

/-- Source: DL 10/2006 [corpo] art. 22 n.º 1 (vigor 1900-01-01). Lapse of the regime: on approval of the new organic
law of Casa Pia if within 16 months of entry into force, otherwise when the 16 months run out. -/
def lapse22 (entry : Date) (newLaw : Option Date) : Date × LapseCause :=
  let limit := addMonths entry 16
  match newLaw with
  | some d => if d ≤ limit then (d, .newOrganicLaw) else (limit, .sixteenMonths)
  | none => (limit, .sixteenMonths)

/-- Source: DL 10/2006 [corpo] art. 22 n.ºs 2–3 (vigor 1900-01-01). Repristination of the DL 50/2001 norms only in
case b); the commissions of the installing committee end in either case. -/
def repristinates22 (entry : Date) (newLaw : Option Date) : Bool :=
  (lapse22 entry newLaw).2 == .sixteenMonths

theorem lapse22_not_after_limit (entry : Date) (n : Option Date) :
    (lapse22 entry n).1 ≤ addMonths entry 16 := by
  unfold lapse22
  cases n with
  | none => exact Nat.le_refl _
  | some d =>
    simp only
    split
    · assumption
    · exact Nat.le_refl _

/-! ## DL 163/2007 — CEGER staff -/

/-- Source: DL 163/2007 [decreto] art. 5 n.º 3 (vigor 2022-02-27). Posts filled by commission by persons without a
link to the State may not exceed 70 % of the filled posts. -/
def unattachedCapOk (unattached filled : Nat) : Bool := 10 * unattached ≤ 7 * filled

/-- Source: DL 163/2007 [decreto] art. 5 n.º 1 (vigor 2022-02-27). Recruitment requires high competence and valid
experience, assessed on the curricula (judgement inputs). -/
def recruitable (highCompetence validExperience : Bool) : Bool := highCompetence && validExperience

/-- Source: DL 163/2007 [decreto] art. 5 n.º 4 (vigor 2022-02-27). Commission duration of one, two or three years. -/
def durationOk (years : Nat) : Bool := 1 ≤ years && years ≤ 3

/-- Source: DL 163/2007 [decreto] art. 5 n.º 5 (vigor 2022-02-27). The commission renews automatically unless the
director or the person expressly notified the intention to end it at least 30 days before its term; no
indemnity is due either way. -/
def renews (term : Date) (notice : Option Date) : Bool :=
  match notice with
  | some n => !decide (n.toDays + 30 ≤ term.toDays)
  | none => true

inductive Integration | originCategory | equivalentCategory deriving DecidableEq, Repr

/-- Source: DL 163/2007 [decreto] art. 6 n.º 2 (vigor 1900-01-01). Integration of an official on cessation of the
commission: a) category held at origin if it ceases before five years; b) equivalent category (mapa I) if it
lasted more than five years, except dirigentes. `none` = no alínea applies. -/
def integration (start cessation : Date) (dirigente : Bool) : Option Integration :=
  let five := addMonths start 60
  if cessation < five then some .originCategory
  else if five < cessation ∧ dirigente = false then some .equivalentCategory
  else none

/-- Source: DL 163/2007 [decreto] art. 6 n.º 3 (vigor 1900-01-01). Officials under b) may opt for a). -/
def integrationChosen (start cessation : Date) (dirigente optA : Bool) : Option Integration :=
  match integration start cessation dirigente with
  | some .equivalentCategory => if optA then some .originCategory else some .equivalentCategory
  | r => r

/-- Finding: a commission that ends exactly five years after it started falls under neither
alínea. -/
theorem integration_exactly_five_years (s : Date) (d : Bool) : integration s (addMonths s 60) d = none := by
  have h : ¬ (addMonths s 60 < addMonths s 60) := Nat.lt_irrefl _
  simp [integration, h]

/-- Not a finding (see the header notes): b) excludes the dirigentes expressly. -/
theorem integration_dirigente_long (s c : Date) (h : addMonths s 60 < c) : integration s c true = none := by
  have h' : ¬ (c < addMonths s 60) := fun h2 => Nat.lt_asymm h h2
  simp [integration, h']

/-- The exact-five-years case is reachable: one-year commission (art. 5 n.º 4) renewed four times (n.º 5). -/
theorem five_one_year_terms (s : Date) (h : s = ⟨2010, 3, 1⟩) :
    addMonths (addMonths (addMonths (addMonths (addMonths s 12) 12) 12) 12) 12 = addMonths s 60 := by
  subst h; decide +kernel

/-- Source: DL 163/2007 [decreto] art. 8 n.º 1 (vigor 1900-01-01). Exclusivity and exemption from working hours:
no overtime remuneration is due. -/
def overtimePay (_hours : Nat) : Cents := 0

/-- Source: DL 163/2007 [decreto] art. 8 n.ºs 2–3 (vigor 1900-01-01). Monthly permanent-availability supplement:
optional, at most 30 % of the monthly gross base pay of the category. -/
def supplementOk (base supplement : Cents) : Prop := 0 ≤ supplement ∧ 10 * supplement ≤ 3 * base

/-- Source: DL 163/2007 [decreto] art. 8 n.º 4 (vigor 1900-01-01). The supplement counts as vencimento, notably for
the Christmas and holiday subsidies and the retirement pension base. -/
def vencimento (base supplement : Cents) : Cents := base + supplement

theorem vencimento_le (b s : Cents) (h : supplementOk b s) : 10 * vencimento b s ≤ 13 * b := by
  unfold supplementOk vencimento Cents at *; omega

/-! ## DL 200/2008 — central purchasing bodies -/

/-- Source: DL 200/2008 [corpo] art. 11 n.º 1 (vigor 1900-01-01). The decree-law applies to centrals created after
its entry into force (parameter). -/
def applies200 (entry created : Date) : Bool := decide (entry < created)

/-- Source: DL 200/2008 [corpo] art. 11 n.º 2 (vigor 1900-01-01). Existing centrals adapt their constitutive acts
within six months of the entry into force. -/
def adaptDeadline200 (entry : Date) : Date := addMonths entry 6

/-! ## DL 73/2008 — immediate creation of permanent representations -/

/-- Source: DL 73/2008 [corpo] art. 7 n.ºs 1 e 3 (vigor 2012-10-01). Items delivered free of charge on completion:
company card (code), access code to the permanent certificate, receipt; card sent later, also free. -/
def deliveryFee (_item : Nat) : Cents := 0

/-- Source: DL 73/2008 [corpo] art. 7 n.º 1 b) (vigor 2012-10-01). The permanent certificate is accessible online
for three months from delivery of the code. -/
def certificateAccessUntil (delivery : Date) : Date := addMonths delivery 3

/-- Source: DL 73/2008 [corpo] art. 8 n.º 1 (vigor 1900-01-01). Within 24 hours of completion, the service makes the
data available to the tax, labour and social-security services (time in hours). -/
def dataDeadlineHours (completionHour : Nat) : Nat := completionHour + 24

inductive Service | rnpc | braganca | cascais | elvas | lisboa | lisboaPost | loule | vnCerveira | other
  deriving DecidableEq, Repr

def pilotService : Service → Bool
  | .other => false
  | _ => true

/-- Source: DL 73/2008 [corpo] art. 14 (vigor 1900-01-01). During 90 days from entry into force the regime runs at
the listed services only; afterwards its extension to other services depends on a despacho of the IRN president. -/
def regimeAvailable (entry day : Date) (s : Service) (extendedByDespacho : Bool) : Bool :=
  decide (entry ≤ day) &&
    (pilotService s || (decide (entry.addDays 90 < day) && extendedByDespacho))

/-! ## DL 9/2009 — guards of hunting and fishing zones -/

/-- Source: DL 9/2009 [corpo] art. 2 n.º 1 h) (vigor 1900-01-01). Order to hunters: unload the weapons, move them
away from the body, at a distance never below 10 m (distance in cm). -/
def disarmOrderMet (unloaded awayFromBody : Bool) (distanceCm : Nat) : Bool :=
  unloaded && awayFromBody && 1000 ≤ distanceCm

/-- Source: DL 9/2009 [corpo] art. 6 n.º 2 (vigor 1900-01-01). A guard may not be responsible for more than
5000 ha. Source: DL 9/2009 [corpo] art. 6 n.º 1 (vigor 1900-01-01). The area is that of the zone or concession. -/
def areaOk (areasHa : List Nat) : Bool := areasHa.foldl (· + ·) 0 ≤ 5000

/-- Source: DL 9/2009 [corpo] art. 3 n.ºs 2–4 (vigor 1900-01-01). Hiring allowed after the AFN verification of the
interview conclusions, or tacitly when 15 days pass without communication. -/
def mayHire (submitted day : Date) (afnVerified afnObjected : Bool) : Bool :=
  !afnObjected && (afnVerified || decide (submitted.addDays 15 < day))

/-- Source: DL 9/2009 [corpo] art. 3 n.º 5 (vigor 1900-01-01). Several employers allowed if the art. 6 n.º 2 cap holds
for the total area. -/
def multiEmployerOk (areasHa : List Nat) : Bool := areaOk areasHa

/-- Source: DL 9/2009 [corpo] art. 8 n.º 1 (vigor 1900-01-01). Uniform, visible identification card and equipment. -/
def dressedOk (uniform cardVisible equipment : Bool) : Bool := uniform && cardVisible && equipment

/-- Source: DL 9/2009 [corpo] art. 8 n.º 5 (vigor 1900-01-01). Card valid one year, renewable for equal periods:
end of validity after `renewals` renewals. -/
def cardValidUntil (issue : Date) (renewals : Nat) : Date := addMonths issue (12 * (renewals + 1))

/-! ## DL 176/2009 — medical career -/

/-- Source: DL 176/2009 [corpo] art. 5 n.º 2 (vigor 1900-01-01). Consultor grade: public competition with curricular
evaluation, competence test, and five years of effective functions as especialista (cumulative). -/
def consultorOk (curricular test : Bool) (yearsAsSpecialist : Nat) : Bool :=
  curricular && test && 5 ≤ yearsAsSpecialist

/-- Source: DL 176/2009 [corpo] art. 5 n.º 1 (vigor 1900-01-01). Especialista grade on obtaining the title after
completing the internship with success. -/
def especialistaOk (internshipPassed : Bool) : Bool := internshipPassed

inductive MedCat | assistente | graduado | senior deriving DecidableEq, Repr

/-- Source: DL 176/2009 [corpo] art. 14 (vigor 1900-01-01). Admission: assistente needs the especialista grade,
assistente graduado the consultor grade, graduado sénior three years of effective work as assistente graduado. -/
def admissible (c : MedCat) (especialista consultor : Bool) (yearsGraduado : Nat) : Bool :=
  match c with
  | .assistente => especialista
  | .graduado => consultor
  | .senior => 3 ≤ yearsGraduado

/-- Career milestones in years (absolute). -/
structure Career where
  especialistaAt : Nat
  consultorAt : Nat
  graduadoAt : Nat
  seniorAt : Nat

/-- Arts. 5 n.º 2 c) and 14 chained: consultor ≥ 5 years after especialista, graduado not before consultor,
sénior ≥ 3 years after graduado. -/
def careerOk (c : Career) : Prop :=
  c.especialistaAt + 5 ≤ c.consultorAt ∧ c.consultorAt ≤ c.graduadoAt ∧ c.graduadoAt + 3 ≤ c.seniorAt

theorem senior_after_eight_years (c : Career) (h : careerOk c) : c.especialistaAt + 8 ≤ c.seniorAt := by
  unfold careerOk at h; omega

/-- Source: DL 176/2009 [corpo] art. 7-B n.º 1 a) (vigor 2013-01-05). List of at most 1900 users, corresponding to
2358 weighted units (both caps). -/
def listOk (users weightedUnits : Nat) : Bool := users ≤ 1900 && weightedUnits ≤ 2358

/-- Source: DL 176/2009 [corpo] art. 15-A n.º 1 (vigor 2013-01-05). Normal period: 8 h a day, 40 h a week, Monday to
Friday. -/
def normalPeriodOk (dailyHours : List Nat) : Bool :=
  dailyHours.length ≤ 5 && dailyHours.all (· ≤ 8) && dailyHours.foldl (· + ·) 0 ≤ 40

/-- Source: DL 176/2009 [corpo] art. 15-A n.ºs 2 e 5 (vigor 2013-01-05). Weekly normal urgency/ICU work (Monday 0 h to
Sunday 24 h): at most 18 h, in at most two shifts of at most 12 h each. -/
def urgencyWeekOk (shifts : List Nat) : Bool :=
  shifts.length ≤ 2 && shifts.all (· ≤ 12) && shifts.foldl (· + ·) 0 ≤ 18

/-- Source: DL 176/2009 [corpo] art. 15-A n.º 2 (vigor 2013-01-05). Over the 8-week reference period, urgency hours
beyond 144 are paid as overtime. -/
def paidOvertime8w (weeklyUrgency : List Nat) : Nat := weeklyUrgency.foldl (· + ·) 0 - 144

/-- Source: DL 176/2009 [corpo] art. 15-A n.º 3 (vigor 2013-01-05). On average no more than 48 h a week including
overtime over a 6-month reference period (`weeks` weeks). -/
def averageOk (totalHours weeks : Nat) : Bool := totalHours ≤ 48 * weeks

/-- Source: DL 176/2009 [corpo] art. 15-A n.º 4 (vigor 2013-01-05). When necessary, a single weekly period of up to
6 h of extra urgency/ICU work. -/
def extraUrgencyOk (periods : List Nat) : Bool := periods.length ≤ 1 && periods.all (· ≤ 6)

theorem foldl_add_le (l : List Nat) (acc k : Nat) (h : ∀ x ∈ l, x ≤ k) :
    l.foldl (· + ·) acc ≤ acc + k * l.length := by
  induction l generalizing acc with
  | nil => simp
  | cons x xs ih =>
    simp only [List.foldl_cons, List.length_cons]
    have hx := h x (by simp)
    have := ih (acc + x) (fun y hy => h y (by simp [hy]))
    rw [Nat.mul_succ]; omega

/-- 144 h = 8 × 18 h: while each of the 8 weeks stays within n.º 2's 18 h, no urgency overtime is paid. -/
theorem no_overtime_within_weekly_cap (w : List Nat) (hlen : w.length = 8) (h : ∀ x ∈ w, x ≤ 18) :
    paidOvertime8w w = 0 := by
  have := foldl_add_le w 0 18 h
  unfold paidOvertime8w; rw [hlen] at this; omega

/-- A full normal week (40 h) plus the n.º 4 extra period (6 h) every week stays under n.º 3's 48 h average. -/
theorem n4_fits_n3 (weeks : Nat) : averageOk ((40 + 6) * weeks) weeks = true := by
  simp [averageOk]; omega

end Law.Acts.Varios.P2021
