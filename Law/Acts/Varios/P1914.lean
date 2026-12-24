import Law.Common
import Law.Prazos.Counting

/-!
# Varios batch 1914 — competition vehicles (DL 180/2014), maritime passenger rights (DL 7/2014),
# drones (DL 58/2018), transfer of competences to parishes (DL 57/2019)

## Articles formalized (text read from `data/dre.sqlite3`)
* `DL 180/2014 [corpo]` (vehicles built or modified for sporting competition):
  art. 13 periodic inspection (annual, by the registration anniversary, window of the three preceding
  months); art. 17 when a competition vehicle may use the public road (48 h before / after the
  competition, trip to a booked inspection), documents a)–i), who may drive, passengers, tyres, and the
  historic-vehicle exemptions of n.º 6; art. 18 coima frames a)–g), liable party (owner / driver),
  immobilisation, seizure, negligence and attempt; art. 20 split of the coima proceeds.
* `DL 7/2014 [corpo]` (maritime and inland-waterway passenger rights, Reg. (UE) 1177/2010):
  art. 2 scope and exclusions; art. 2-A multimodal duties, 10 working days' notice, DL 9/2015
  articles applicable to inland-waterway public service; art. 3 n.º 3 notification of the general
  conditions to the AMT 30 working days ahead; art. 4 coima frames (natural / legal person,
  negligence, attempt, passengers); art. 5 complaint deadlines; art. 7 competent authority and the
  10-day communication to ASAE; art. 8 split of the proceeds.
* `DL 58/2018 [corpo]` (registration and insurance of UAS): art. 10 insurance obligation (> 900 g,
  sporting-insurance exemption, prior submission); art. 12 n.º 2 h) coima frames and n.º 6 split;
  art. 13 accessory sanction (≤ 2 years); art. 16 n.ºs 4–5 (180 days after ANAC approval; insurance
  obligation effective from the date the portaria fixes); art. 17 (portarias within 60 days).
* `DL 57/2019 [corpo]` (competences transferred from municipalities to parishes): art. 2 list of
  competences, those exercised under municipal regulations, retention by the assembleia municipal,
  10 working days for the parish opinion; art. 5 procedure deadlines; art. 6 auto de transferência
  and the 30 June communication to DGAL (with the fallback of n.º 7); art. 8 preference order of
  workers and its deadlines; art. 9 financing waterfall (FEF/IRS/IVA, then IMI), monthly dates,
  floor; art. 11 transitional rules; art. 12 entry into force and 2019 opt-out.

## Modelling choices
* Money in cents, shares in milli-percent (`Rate`). A coima frame is a `Frame` (min, max).
* "Especialmente atenuada" (attempt) is read through RGCO art. 18 n.º 3 (limits halved), read from
  the DB and encoded locally (`specialAttenuation`).
* Periods in months use CC art. 279 c) as encoded in `Law.Prazos.addMonths`; periods in calendar
  days ("dias", "dias corridos") use `Date.addDays`; periods in working days are given as a count of
  working days elapsed (the holiday calendar is left to the caller).
* DL 180/2014 art. 13: a vehicle registered on 29 February has no "dia e mês correspondentes" in a
  common year; the deadline is clamped to the last day of February (`inspectionDeadline`), a choice,
  not a rule of the text. The three-month window is computed back from the deadline with the same
  clamp, endpoints inclusive.
* DL 180/2014 art. 17: time in hours relative to an arbitrary origin; the competition start and end
  are inputs. Historic vehicles are exempt from n.ºs 1–2, so they may use the road at any time
  (subject to the Código da Estrada, n.º 7).
* DL 57/2019 entry into force: art. 12 n.º 1 "no dia seguinte ao da sua publicação"; publication
  2019-04-30 (DB act header) → 2019-05-01 (`eif57`).
* Judgment calls are named `Bool` inputs ("diligências razoáveis", "natureza estruturante", …).

## Theorems
* `historic_never_offence_c`: a historic vehicle can never commit DL 180/2014 art. 18 n.º 1 c),
  because art. 17 n.º 6 lifts n.ºs 1–2 for it.
* `attempt_eq_negligence_180`, `attempt_eq_negligence_7`: in both acts the attempt frame coincides
  with the negligence frame (both halve the limits).
* `late_docs_negligent_frame`: art. 18 n.º 1 d) with late presentation, negligent: 15–75 €.
* `shares180_total`, `shares7_total`, `shares58_total`: the splits sum to 100 %.
* `scope_ignores_carrier_when_embark_EU`: the "transportador da União" condition of DL 7/2014
  art. 2 n.º 1 a) only matters for embarkation outside the EU.
* `historic_ship_exclusion_bites`: the historic-ship exclusion (≤ 36 passengers) only adds ships
  certified for 13–36 passengers to the general ≤ 12 exclusion.
* `passenger_frames_conflict`, `art2A_n3_lists_art7`: see Findings.
* `uas_900g_never_required`, `no_offence_before_portaria`: the 900 g threshold is strict; no
  art. 12 n.º 2 h) offence before the portaria of art. 16 n.º 5 fixes the date.
* `dgal_deadline_2019_before_eif`: for start year 2019 the general 30 June deadline of art. 6 n.º 5
  (2018-06-30) precedes the decree's own entry into force — which is why art. 11 n.º 2 replaces it.
* `full_timeline_misses_2020_deadline`: using the maximum periods of art. 5 n.ºs 1–2, a 2020 start
  can be approved only after the 2019-06-30 DGAL deadline (fallback: art. 6 n.º 7). Note, not a
  finding: those are maximum periods.
* `seniority_dominates`: art. 8 n.º 3 is lexicographic — seniority decides before evaluation.
* `imi_only_shortfall`, `financing_total`: art. 9 n.º 3 IMI covers exactly the shortfall.

## Findings
* `passenger_frames_conflict` (depends on the reading): DL 7/2014 art. 4 n.º 4 against art. 2-A
  n.os 3 and 4. By art. 4 n.º 4, the infractions of DL 9/2015 art. 27 imputable to passengers are
  «puníveis com coima de 750 EUR a 1500 EUR». Art. 2-A n.º 3 subjects the passengers of the public
  service by inland waterways to DL 9/2015 arts. 4 to 16 and 19 to 25, so to the duties of art. 7
  (`art2A_n3_lists_art7`), and n.º 4 makes their violation a contraordenação «nos termos do
  disposto no artigo 27.º e seguintes» of that act, whose n.º 2 gives 50 € to 250 €. The two
  frames are disjoint.
  - Reading 1: art. 4 n.º 4 fixes the coima of every passenger of DL 7/2014, and art. 2-A n.º 4 only
    calls in the rest of the regime of DL 9/2015.
  - Reading 2: art. 2-A is the special rule for the public service by inland waterways, with the
    50 € to 250 € of art. 27 n.º 2, and art. 4 n.º 4 stays for the other passengers.

  There are two frames for the same fact only if neither rule is special. No theorem proves that
  art. 4 n.º 4 covers these passengers. The act that gave DL 7/2014 its wording of 2026-12-01 is
  not in the DB.

## Notes (not findings)
* DL 7/2014 art. 2-A n.º 3 cites DL 9/2015 "de 15 de janeiro" and n.º 4 "de 9 de janeiro"; the DB
  header gives publication 2015-01-15: n.º 4's date is a slip that changes nothing.
* DL 57/2019 art. 11 n.º 4 cites Lei 50/2018 "de 16 de agosto", art. 12 n.º 1 "de 20 de agosto";
  the DB header gives 2018-08-16: slip, harmless.
* DL 58/2018 art. 12 n.º 6 speaks of «coimas referidas no número anterior», but n.º 5 is about
  competence; read as the coimas of the article. DL 58/2018 has no entry-into-force article in the
  DB, so art. 17's 60-day period is parametric in the entry-into-force date.
* DL 7/2014 art. 4 n.º 1 operator frames (300–3 740 € / 500–15 000 €) differ from DL 9/2015
  art. 27 n.ºs 1 and 3 (750–3 740 € / 1 500–7 500 €), but they cover different conducts.
* DL 57/2019 arts. 11 n.ºs 2–4 and 12 n.º 2 concern 2019 only (spent), kept for completeness.

## Left out
DL 7/2014 art. 2-A n.º 1 and art. 3 n.ºs 1–2 (organisational); the content of the Regulation
articles cited in art. 4 (each alínea is one Bool conduct); DL 185/2014 art. 40 (triaged).
-/

namespace Law.Acts.Varios.P1914

open Law

/-! ## Shared helpers -/

/-- A coima frame in cents. -/
structure Frame where
  lo : Cents
  hi : Cents
  deriving DecidableEq, Repr

def Frame.half (f : Frame) : Frame := ⟨f.lo / 2, f.hi / 2⟩
def Frame.within (f : Frame) (x : Cents) : Prop := f.lo ≤ x ∧ x ≤ f.hi
def Frame.disjoint (f g : Frame) : Prop := f.hi < g.lo ∨ g.hi < f.lo

/-- Source: DL 433/1982 [corpo] art. 18 n.º 3 (vigor 1995-10-01). Special attenuation halves both
limits of the coima (used for "especialmente atenuada"). -/
def specialAttenuation (f : Frame) : Frame := f.half

def eur (x : Int) : Cents := x * 100

def pct (x : Int) : Rate := x * 1000

/-! ## DL 180/2014 art. 13 — periodic inspection -/

/-- Source: DL 180/2014 [corpo] art. 13 n.º 1 (vigor 1900-01-01). Annual inspection by the day and
month of the registration; 29 February clamped to the last day of February (modelling choice). -/
def inspectionDeadline (registration : Date) (year : Nat) : Date :=
  ⟨year, registration.m, min registration.d (Date.daysInMonth year registration.m)⟩

/-- Three months before a date (corresponding day, clamped). -/
def subMonths (t : Date) (k : Nat) : Date :=
  let tot := t.y * 12 + (t.m - 1) - k
  let y := tot / 12
  let m := tot % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Source: DL 180/2014 [corpo] art. 13 n.ºs 1–2 (vigor 1900-01-01). An inspection on `i` counts for
`year` iff it falls in the three months preceding the deadline (inclusive) or on it. -/
def inspectionTimely (registration : Date) (year : Nat) (i : Date) : Bool :=
  decide (subMonths (inspectionDeadline registration year) 3 ≤ i) &&
    decide (i ≤ inspectionDeadline registration year)

example : inspectionDeadline ⟨2016, 2, 29⟩ 2027 = ⟨2027, 2, 28⟩ := by decide
example : inspectionTimely ⟨2015, 5, 31⟩ 2027 ⟨2027, 2, 28⟩ = true := by decide
example : inspectionTimely ⟨2015, 5, 31⟩ 2027 ⟨2027, 2, 27⟩ = false := by decide

/-! ## DL 180/2014 art. 17 — use of the public road -/

/-- Source: DL 180/2014 [corpo] art. 17 n.ºs 1, 2, 6 (vigor 2020-09-16). Times in hours. A
competition vehicle may use the road from 48 h before the start to 48 h after the end of the
competition, or to go to an inspection centre with proof of a booked inspection; historic vehicles
are exempt from both limits (n.º 6). -/
def mayCirculate (historic : Bool) (t start finish : Int) (toBookedInspection : Bool) : Bool :=
  historic || (decide (start - 48 ≤ t) && decide (t ≤ finish + 48)) || toBookedInspection

/-- Documents of art. 17 n.º 3 a)–i). -/
inductive Doc
  | boletim | seguro | certAprovacao | certMatricula | idCondutor | licencaDesportiva
  | passaporteTecnico | certInspecao | tituloConducao
  deriving DecidableEq, Repr

/-- Source: DL 180/2014 [corpo] art. 17 n.ºs 3, 6 (vigor 2020-09-16). Whether a document must be
carried: a) only on a competition trip (n.º 1); a), c), f) never for historic vehicles. -/
def docRequired (historic competitionTrip : Bool) : Doc → Bool
  | .boletim => competitionTrip && !historic
  | .certAprovacao => !historic
  | .licencaDesportiva => !historic
  | _ => true

inductive Role | piloto | copiloto | mecanico | outro
  deriving DecidableEq, Repr

/-- Source: DL 180/2014 [corpo] art. 17 n.ºs 4, 5, 6, 8 (vigor 2020-09-16). Driver must be the
pilot, co-pilot or a mechanic identified in the technical passport; passengers must be identified
there (both lifted for historic vehicles); tyres as in the passport and never with metal grip
devices (not lifted by n.º 6). -/
def driverOk (historic : Bool) (r : Role) (inPassport : Bool) : Bool :=
  historic || (r != .outro && inPassport)

def passengersOk (historic : Bool) (unidentified : Nat) : Bool :=
  historic || unidentified == 0

def tyresOk (asInPassport metalStuds : Bool) : Bool := asInPassport && !metalStuds

/-! ## DL 180/2014 art. 18 — contra-ordenações -/

inductive Off18 | a | b | c | d | e | f | g
  deriving DecidableEq, Repr

inductive Party | proprietario | condutor
  deriving DecidableEq, Repr

/-- Source: DL 180/2014 [corpo] art. 18 n.º 1 a)–g) (vigor 2020-09-16). Frames (d with the
eight-day late presentation: 30–150 €; f per person carried, applied by the caller). -/
def frame18 (lateDocs : Bool) : Off18 → Frame
  | .a => ⟨eur 250, eur 1250⟩
  | .b => ⟨eur 120, eur 600⟩
  | .c => ⟨eur 120, eur 600⟩
  | .d => if lateDocs then ⟨eur 30, eur 150⟩ else ⟨eur 60, eur 300⟩
  | .e => ⟨eur 250, eur 1250⟩
  | .f => ⟨eur 60, eur 300⟩
  | .g => ⟨eur 120, eur 600⟩

/-- Source: DL 180/2014 [corpo] art. 18 n.ºs 1, 3, 4 (vigor 2020-09-16). Applicable frame: f) is
per person carried; negligence halves the limits; attempt is the consummated frame specially
attenuated. -/
def coimaFrame18 (o : Off18) (lateDocs negligent attempt : Bool) (persons : Nat) : Frame :=
  let base := frame18 lateDocs o
  let base := if o = .f then ⟨base.lo * persons, base.hi * persons⟩ else base
  let base := if negligent then base.half else base
  if attempt then specialAttenuation base else base

/-- Source: DL 180/2014 [corpo] art. 18 n.ºs 2, 5 and n.º 1 e)–g) (vigor 2020-09-16). Liable party
(a, b, g owner; c–f driver), immobilisation until regularised (e, f, g), immediate seizure (a, b, c). -/
def liable18 : Off18 → Party
  | .a | .b | .g => .proprietario
  | _ => .condutor

def immobilise18 : Off18 → Bool
  | .e | .f | .g => true
  | _ => false

def seize18 : Off18 → Bool
  | .a | .b | .c => true
  | _ => false

/-- Source: DL 180/2014 [corpo] art. 18 n.º 1 c), d) (vigor 2020-09-16). c) committed iff on the road
outside art. 17 n.ºs 1–2; d) iff a required document (art. 17 n.º 3, minus the historic exceptions)
is missing. -/
def offenceC (historic : Bool) (t start finish : Int) (toBookedInspection : Bool) : Bool :=
  !mayCirculate historic t start finish toBookedInspection

def offenceD (historic competitionTrip : Bool) (missing : Doc) : Bool :=
  docRequired historic competitionTrip missing

theorem historic_never_offence_c (t s f : Int) (b : Bool) : offenceC true t s f b = false := by
  simp [offenceC, mayCirculate]

theorem historic_offenceD_exceptions (ct : Bool) :
    offenceD true ct .boletim = false ∧ offenceD true ct .certAprovacao = false ∧
      offenceD true ct .licencaDesportiva = false := by
  cases ct <;> decide

theorem attempt_eq_negligence_180 (o : Off18) (late : Bool) (n : Nat) :
    coimaFrame18 o late false true n = coimaFrame18 o late true false n := by
  simp [coimaFrame18, specialAttenuation]

theorem late_docs_negligent_frame :
    coimaFrame18 .d true true false 0 = ⟨eur 15, eur 75⟩ := by decide

/-- Source: DL 180/2014 [corpo] art. 20 (vigor 1900-01-01). Proceeds: 60 % State, 15 % ANSR, 15 %
entity issuing the auto, 10 % national sporting entity. -/
def shares180 : List Rate := [pct 60, pct 15, pct 15, pct 10]

theorem shares180_total : shares180.foldl (· + ·) 0 = pct 100 := by decide

/-! ## DL 7/2014 art. 2 — scope -/

structure Voyage where
  cruise : Bool
  embarkEU : Bool
  disembarkEU : Bool
  euCarrier : Bool
  publicInland : Bool
  certPassengers : Nat
  crew : Nat
  metresPerTrip : Nat
  excursionNotCruise : Bool
  nonMechanical : Bool
  historicOrReplica : Bool
  designYear : Nat
  predominantlyOriginal : Bool
  deriving Repr

/-- Source: DL 7/2014 [corpo] art. 2 n.º 1 a)–d) (vigor 2026-12-01). Inclusion. -/
def inScope (v : Voyage) : Bool :=
  (!v.cruise && !v.embarkEU && v.disembarkEU && v.euCarrier) ||
  (v.cruise && v.embarkEU) || (!v.cruise && v.embarkEU) || v.publicInland

/-- Source: DL 7/2014 [corpo] art. 2 n.º 2 a)–d) (vigor 2026-12-01). Exclusions. -/
def excluded (v : Voyage) : Bool :=
  decide (v.certPassengers ≤ 12) || decide (v.crew ≤ 3) || decide (v.metresPerTrip < 500) ||
  v.excursionNotCruise || v.nonMechanical ||
  (v.historicOrReplica && decide (v.designYear < 1965) && v.predominantlyOriginal &&
    decide (v.certPassengers ≤ 36))

def applies (v : Voyage) : Bool := inScope v && !excluded v

/-- Source: DL 7/2014 [corpo] art. 2 n.º 1 b) (vigor 2026-12-01). For cruises, Reg. art. 16 n.º 2,
arts. 18 and 19 and art. 20 n.ºs 1 and 4 do not apply (`n = 0`: the whole article). -/
def regProvisionApplies (cruise : Bool) (art n : Nat) : Bool :=
  !(cruise && ((art == 16 && n == 2) || art == 18 || art == 19 || (art == 20 && (n == 1 || n == 4))))

theorem scope_ignores_carrier_when_embark_EU (v : Voyage) (h : v.embarkEU = true) :
    inScope v = inScope { v with euCarrier := !v.euCarrier } := by
  cases hc : v.cruise <;> simp [inScope, h, hc]

theorem historic_ship_exclusion_bites (v : Voyage) :
    (v.historicOrReplica && decide (v.designYear < 1965) && v.predominantlyOriginal &&
      decide (v.certPassengers ≤ 36)) = true → 12 < v.certPassengers →
    13 ≤ v.certPassengers ∧ v.certPassengers ≤ 36 := by
  intro h hl
  simp at h
  omega

/-! ## DL 7/2014 art. 2-A and art. 3 n.º 3 -/

/-- Source: DL 7/2014 [corpo] art. 2-A n.º 2 a)–j) (vigor 2026-12-01). Operators of integrated
fare products comply iff all ten duties hold and the conditions are communicated at least ten
working days before they apply (c). -/
def integratedCompliant (duties : List Bool) (noticeWorkingDays : Nat) : Bool :=
  duties.length == 10 && duties.all id && decide (10 ≤ noticeWorkingDays)

/-- Source: DL 7/2014 [corpo] art. 2-A n.ºs 3–4 (vigor 2026-12-01). DL 9/2015 articles that apply to
inland-waterway public passenger service (violations punished under its art. 27 ff.). -/
def dl9ArticleApplies (n : Nat) : Bool := (4 ≤ n && n ≤ 16) || (19 ≤ n && n ≤ 25)

/-- Source: DL 7/2014 [corpo] art. 3 n.º 3 (vigor 2026-12-01). General conditions notified to the
AMT at least 30 working days before entry into force (the AMT may require changes at any time). -/
def amtNoticeTimely (workingDaysAhead : Nat) : Bool := decide (30 ≤ workingDaysAhead)

/-! ## DL 7/2014 art. 4 — contra-ordenações -/

inductive Person | singular | coletiva
  deriving DecidableEq, Repr

/-- Source: DL 7/2014 [corpo] art. 4 n.ºs 1–4 (vigor 2026-12-01). Operator offences n.º 1 a)–dd):
300–3 740 € (natural) / 500–15 000 € (legal); passenger offences n.º 4: 750–1 500 €; negligence
halves; attempt is specially attenuated. -/
def operatorFrame7 : Person → Frame
  | .singular => ⟨eur 300, eur 3740⟩
  | .coletiva => ⟨eur 500, eur 15000⟩

def passengerFrame7 : Frame := ⟨eur 750, eur 1500⟩

def coimaFrame7 (base : Frame) (negligent attempt : Bool) : Frame :=
  let b := if negligent then base.half else base
  if attempt then specialAttenuation b else b

theorem attempt_eq_negligence_7 (b : Frame) : coimaFrame7 b false true = coimaFrame7 b true false := by
  simp [coimaFrame7, specialAttenuation]

/-- Source: DL 9/2015 [corpo] art. 27 n.º 2 (vigor 2026-09-06). Passenger offences (art. 7 duties):
coima of 50 € to 250 €. -/
def dl9PassengerFrame : Frame := ⟨eur 50, eur 250⟩

/-- **Finding** (depends on the reading). The frame of DL 7/2014 art. 4 n.º 4 and that of DL 9/2015
art. 27 n.º 2, to which art. 2-A n.º 4 sends, do not overlap. -/
theorem passenger_frames_conflict : passengerFrame7.disjoint dl9PassengerFrame := by
  unfold Frame.disjoint; decide

/-- The passenger-duties article (DL 9/2015 art. 7) is among those art. 2-A n.º 3 applies. -/
theorem art2A_n3_lists_art7 : dl9ArticleApplies 7 = true := by decide

/-! ## DL 7/2014 art. 5 — complaints -/

/-- Source: DL 7/2014 [corpo] art. 5 n.ºs 1–3 (vigor 2026-12-01). Complaint within two months of the
(due) service; status information within one month and decision within two months of receipt. -/
def complaintDeadline (service : Date) : Date := Law.Prazos.addMonths service 2
def statusDeadline (receipt : Date) : Date := Law.Prazos.addMonths receipt 1
def decisionDeadline (receipt : Date) : Date := Law.Prazos.addMonths receipt 2

example : statusDeadline ⟨2027, 1, 31⟩ = ⟨2027, 2, 28⟩ := by decide

/-! ## DL 7/2014 arts. 7–8 — processing and proceeds -/

inductive Authority | amt | imt
  deriving DecidableEq, Repr

/-- Source: DL 7/2014 [corpo] art. 7 n.ºs 1–2 (vigor 2026-12-01). AMT processes art. 4 offences,
IMT those committed by passengers (art. 4 n.º 4). -/
def processor (byPassenger : Bool) : Authority := if byPassenger then .imt else .amt

/-- Source: DL 7/2014 [corpo] art. 7 n.º 3 (vigor 2026-12-01). Coimas on ASAE-supervised entities are
communicated to ASAE within 10 days of the final decision becoming res judicata. -/
def asaeDeadline (resJudicata : Date) : Date := resJudicata.addDays 10

/-- Source: DL 7/2014 [corpo] art. 8 n.ºs 1–2 (vigor 2026-12-01). Proceeds: 60 % State, 10 % entity
that issued the auto, 30 % to the processing authority; in the autonomous regions all to the region.
Returns (State, auto, processor, region). -/
def shares7 (autonomousRegion : Bool) : Rate × Rate × Rate × Rate :=
  if autonomousRegion then (0, 0, 0, pct 100) else (pct 60, pct 10, pct 30, 0)

theorem shares7_total (r : Bool) :
    (shares7 r).1 + (shares7 r).2.1 + (shares7 r).2.2.1 + (shares7 r).2.2.2 = pct 100 := by
  cases r <;> decide

/-! ## DL 58/2018 — UAS -/

/-- Source: DL 58/2018 [corpo] art. 10 n.ºs 1–2 (vigor 1900-01-01) and art. 16 n.º 5
(vigor 2021-10-21). Insurance compulsory for aircraft with maximum operating mass above 900 g,
unless the operator has sporting civil-liability insurance, from the date fixed by the portaria. -/
def insuranceRequired (portariaInEffect : Bool) (massGrams : Nat) (sportsInsurance : Bool) : Bool :=
  portariaInEffect && decide (900 < massGrams) && !sportsInsurance

/-- Source: DL 58/2018 [corpo] art. 10 n.º 4 (vigor 1900-01-01). Proof of insurance submitted on the
registration platform before the operator starts using the UAS. -/
def submissionTimely (submitted firstUse : Date) : Bool := decide (submitted ≤ firstUse)

/-- Source: DL 58/2018 [corpo] art. 12 n.ºs 2 h), 5 (vigor 2021-10-21). Operating without compulsory
insurance: very serious, 2 000–3 500 € (natural) / 5 000–7 500 € (legal), processed by ANAC. -/
def offenceH (portariaInEffect : Bool) (massGrams : Nat) (sportsInsurance covered : Bool) : Bool :=
  insuranceRequired portariaInEffect massGrams sportsInsurance && !covered

def frame58 : Person → Frame
  | .singular => ⟨eur 2000, eur 3500⟩
  | .coletiva => ⟨eur 5000, eur 7500⟩

/-- Source: DL 58/2018 [corpo] art. 12 n.º 6 (vigor 2021-10-21). 60 % State, 20 % entity issuing the
auto de notícia, 20 % instructing entity. -/
def shares58 : List Rate := [pct 60, pct 20, pct 20]

theorem shares58_total : shares58.foldl (· + ·) 0 = pct 100 := by decide

theorem uas_900g_never_required (p s c : Bool) : offenceH p 900 s c = false := by
  simp [offenceH, insuranceRequired]

theorem no_offence_before_portaria (m : Nat) (s c : Bool) : offenceH false m s c = false := by
  simp [offenceH, insuranceRequired]

/-- Source: DL 58/2018 [corpo] art. 13 (vigor 1900-01-01). Accessory interdiction for at most two
years (in months), plus optional forfeiture of the UAS / UA to the State. -/
def interdictionLawful (months : Nat) : Bool := decide (months ≤ 24)

/-- Source: DL 58/2018 [corpo] art. 16 n.º 4 (vigor 2021-10-21). The art. 15 obligation (detection
systems) must be met within 180 days of ANAC's approval of the systems. -/
def art15Deadline (anacApproval : Date) : Date := anacApproval.addDays 180

/-- Source: DL 58/2018 [corpo] art. 17 (vigor 1900-01-01). The portarias of arts. 10 and 14 are due
within 60 days of the decree's entry into force (date parametric: no entry-into-force article in DB). -/
def portariaDeadline (eif : Date) : Date := eif.addDays 60

/-! ## DL 57/2019 — transfer of competences to parishes -/

/-- Competences of art. 2 n.º 1 a)–m). -/
inductive Comp | a | b | c | d | e | f | g | h | i | j | k | l | m
  deriving DecidableEq, Repr

/-- Source: DL 57/2019 [corpo] art. 2 n.º 2 (vigor 2019-05-01). d), g), h), j), k), m) are exercised
under the municipal regulations. -/
def underMunicipalRegulation : Comp → Bool
  | .d | .g | .h | .j | .k | .m => true
  | _ => false

/-- Source: DL 57/2019 [corpo] art. 2 n.º 1 c), h), k) (vigor 2019-05-01). Scope conditions:
c) excludes concessioned furniture; h) advertising related to goods/services sold in the
establishment or occupying the public domain next to its façade; k) events exclusively in the
parish area. -/
def furnitureInScope (concessioned : Bool) : Bool := !concessioned
def advertisingInScope (relatedToGoodsSold adjacentToFacade : Bool) : Bool :=
  relatedToGoodsSold || adjacentToFacade
def eventInScope (exclusivelyInParish : Bool) : Bool := exclusivelyInParish

/-- Source: DL 57/2019 [corpo] art. 2 n.ºs 3–4 (vigor 2019-05-01) and art. 11 n.º 1
(vigor 1900-01-01). A competence passes to the parish unless the assembleia municipal, on the
câmara's proposal accompanied by each junta's opinion (10 working days from notification), retains
it as indispensable and structuring; until the auto de transferência is signed the municipality
keeps exercising it. -/
def parishExercises (retainedByAssembly autoSigned : Bool) : Bool := !retainedByAssembly && autoSigned

def opinionTimely (workingDaysSinceNotification : Nat) : Bool := decide (workingDaysSinceNotification ≤ 10)

/-- Source: DL 57/2019 [corpo] art. 12 n.º 1 (vigor 1900-01-01). Entry into force the day after
publication (2019-04-30). -/
def eif57 : Date := Date.addDays ⟨2019, 4, 30⟩ 1

/-- Source: DL 57/2019 [corpo] art. 12 n.º 2 (vigor 1900-01-01). For 2019, parishes declining the
transfer tell DGAL within 60 days of entry into force. -/
def optOutDeadline2019 : Date := eif57.addDays 60

/-- Source: DL 57/2019 [corpo] art. 5 n.ºs 1–4 (vigor 1900-01-01), with art. 11 n.º 4
(vigor 1900-01-01) for the start. Proposal agreed within 90 days of `start` (entry into force, or
for parishes that opted out of 2019 the end of the Lei 50/2018 period, given as input); approval
by the deliberative bodies within 30 days; without agreement the câmara meets within 30 days of
the junta's request and the president asks the assembleia within 30 days. -/
def proposalDeadline (start : Date) : Date := start.addDays 90
def approvalDeadline (agreement : Date) : Date := agreement.addDays 30
def camaraMeetingDeadline (request : Date) : Date := request.addDays 30
def assemblyRequestDeadline (camaraMeeting : Date) : Date := camaraMeeting.addDays 30

/-- Source: DL 57/2019 [corpo] art. 5 n.ºs 5–6 (vigor 1900-01-01). In the no-agreement route the
câmara cannot amend the junta's proposal; without agreement or with a negative vote of either
assembly the procedure restarts. -/
def mustRestart (agreement negativeVote : Bool) : Bool := !agreement || negativeVote

theorem optOut_before_proposal : optOutDeadline2019 < proposalDeadline eif57 := by decide

/-- Source: DL 57/2019 [corpo] art. 6 n.ºs 1, 4, 5, 6, 7 (vigor 1900-01-01). Auto within 15 days of
the favourable deliberations; communication to DGAL by 30 June of the year before the start; later
changes also by 30 June; without a timely communication DGAL inscribes the last amounts
communicated; resources persist unless a deliberative body decides otherwise. -/
def autoDeadline (lastDeliberation : Date) : Date := lastDeliberation.addDays 15
def dgalDeadline (startYear : Nat) : Date := ⟨startYear - 1, 6, 30⟩
def inscribedAmount (communicated : Option (Date × Cents)) (budgetYear : Nat) (last : Cents) : Cents :=
  match communicated with
  | some (d, x) => if d ≤ dgalDeadline budgetYear then x else last
  | none => last

theorem dgal_deadline_2019_before_eif : dgalDeadline 2019 < eif57 := by decide

/-- With the maximum periods of art. 5 n.ºs 1–2 counted from entry into force, approval can come
after the 30 June 2019 deadline for a 2020 start. -/
theorem full_timeline_misses_2020_deadline :
    dgalDeadline 2020 < approvalDeadline (proposalDeadline eif57) := by decide

theorem late_communication_falls_back (x last : Cents) :
    inscribedAmount (some (⟨2019, 7, 1⟩, x)) 2020 last = last := by
  have h : ¬ ((⟨2019, 7, 1⟩ : Date) ≤ dgalDeadline 2020) := by decide
  simp only [inscribedAmount, h, if_false]

/-- Source: DL 57/2019 [corpo] art. 11 n.ºs 2–3 (vigor 1900-01-01). For a 2019 start the DGAL
communication is due 15 days after the deliberations; the first duodécimo is processed in the month
after the communication reaches DGAL (returns year, month). -/
def dgalDeadline2019 (deliberations : Date) : Date := deliberations.addDays 15
def firstDuodecimo2019 (received : Date) : Nat × Nat :=
  if received.m = 12 then (received.y + 1, 1) else (received.y, received.m + 1)

/-- Worker data for art. 8 n.º 3. -/
structure Worker where
  seniority : Nat
  evaluation : Nat
  resultados : Nat
  serviceTime : Nat
  deriving DecidableEq, Repr

/-- Source: DL 57/2019 [corpo] art. 8 n.ºs 3, 5 (vigor 1900-01-01). Preference (choice of parish,
and selection of who transfers): seniority, then last evaluation, then "Resultados", then service
time — lexicographic. -/
def prefers (x y : Worker) : Bool :=
  x.seniority > y.seniority ||
  (x.seniority == y.seniority && (x.evaluation > y.evaluation ||
  (x.evaluation == y.evaluation && (x.resultados > y.resultados ||
  (x.resultados == y.resultados && x.serviceTime > y.serviceTime)))))

theorem seniority_dominates (x y : Worker) (h : x.seniority > y.seniority) : prefers x y = true := by
  simp [prefers, h]

/-- Source: DL 57/2019 [corpo] art. 8 n.ºs 7–10, 13 (vigor 1900-01-01). Opposition to continued
mobility within 20 days of the câmara's communication; notice at least 5 days before the list is
sent for publication; an opposing worker returns the day after sending; transfer effective on
publication; files delivered within 90 days of publication. -/
def oppositionTimely (communication opposition : Date) : Bool :=
  decide (opposition ≤ communication.addDays 20)
def noticeTimely (notice sending : Date) : Bool := decide (notice.addDays 5 ≤ sending)
def returnDay (sending : Date) : Date := sending.addDays 1
def filesDeadline (publication : Date) : Date := publication.addDays 90

/-- Source: DL 57/2019 [corpo] art. 9 n.ºs 1–4 (vigor 2020-04-01). Resources: computed from the
municipality's cost structure, never below prior agreements; paid from FEF / IRS / IVA shares and,
if insufficient, from IMI; DGAL transfers by the 15th, AT passes the IRS/IMI deductions to DGAL by
the 10th of each month. Returns (from FEF/IRS/IVA, from IMI). -/
def resources (computed agreed : Cents) : Cents := max computed agreed

def financing (need primary : Cents) : Cents × Cents :=
  if need ≤ primary then (need, 0) else (primary, need - primary)

def dgalTransferDay : Nat := 15
def atTransferDay : Nat := 10

theorem imi_only_shortfall (need primary : Cents) (h : need ≤ primary) :
    (financing need primary).2 = 0 := by simp [financing, h]

theorem financing_total (need primary : Cents) :
    (financing need primary).1 + (financing need primary).2 = need := by
  unfold financing Cents at *
  split <;> simp <;> omega

theorem resources_floor (c a : Cents) : a ≤ resources c a := by
  unfold resources Cents at *
  omega

theorem at_before_dgal : atTransferDay < dgalTransferDay := by decide

end Law.Acts.Varios.P1914
