import Law.Common

/-!
# DRR 4/1985/A — Azores hunting regulation, batch 007

Text: DB consolidated version (vigor as cited per definition).

## Articles formalized
* art. 3 (fees for the special hunting authorisation: 4000$00 / 2500$00 per season, 1000$00 per 10 days;
  n.º 2 rights included);
* art. 10 (hunting-licence application: «carta de caçador» always, hunting insurance when a shotgun is used;
  one fifth of the fee is municipal revenue when the licence is issued by a câmara municipal);
* art. 20 (group, dog, ferret, beater and secretary limits on «terrenos onde seja livre o direito de caçar»,
  quail only with a pointing dog);
* art. 23 (damage-control requests: tacit approval after 5 days; exceptional means except toxic products);
* art. 27 (15 days' minimum notice before releasing reared game);
* art. 28 (coima 20000$00–50000$00 for breaches of arts. 18, 19 a) to g) and 20; interdiction and forfeiture
  always follow);
* art. 30 (48 hours to prove a licence not carried; afterwards punished as a hunting infraction);
* art. 37 (routing of proceedings; 5 days to contest, two weeks to pay voluntarily, then to the Ministério Público;
  treasury where voluntary payments are deposited);
* art. 39 (court registries send the final decision within 10 days of «trânsito em julgado»);
* art. 40 (hunting calendars: submission by 30 April, effects 15 days after the editais, fallback to the previous
  season's calendar).

## Modelling choices and readings
* Amounts in escudos (`Escudos`, whole escudos: every amount in the batch is «…$00»).
* Day periods are calendar days counted on `Date.toDays` (the text never says «úteis»). A deadline of k days from
  day t is met on any day ≤ t + k.
* Art. 3: the applicant is described by three Bool facts (national, resident in the Region, resident abroad).
  Who must hold the authorisation is fixed by art. 2 n.º 1 by reference to art. 10 of the «regime da caça»
  (not in the DB batch and not read); `specialFee` only prices the categories art. 3 names.
* Art. 10 n.º 4: «um quinto do seu valor» is kept exact by stating the share in fifths
  (`municipalShareTimes5 = fee`) and as a floored escudo value (`municipalShare`).
* Art. 20: one party (a hunter alone or a group) is described by `Party`. c) is read as «at most 2 dogs per hunter
  or group in salto; in batida a pack of at most 12 dogs plus at most 2 puppies under one year». e) caps beaters at
  one per hunter and three per group; f) caps the whole batida group at 10 persons. g) forbids more than one
  secretary and a secretary in the line of hunters in salto. The judgement «cão de parar» is a Bool input.
* Art. 23: the 5 days run from the filing of the request (the text does not say; the start is an input). Only a
  «devidamente justificada» contrary decision received in time defeats tacit approval. Under n.º 3 the
  «julgarem conveniente» and «mais aconselháveis» judgements are Bool inputs.
* Art. 30: time counted in hours (Nat timestamps).
* Art. 37 n.º 3: both periods run from the receipt of the notification («àquela data»); «duas semanas» = 14 days.
* Art. 40 n.º 4: «depois de decorridos 15 dias sobre a afixação» read as: effects from the 16th day after
  posting (`calendarEffective`). n.º 5 read per season: if the new calendar is not effective by the season's
  first day, the previous one governs that season (`governingCalendar`).

## Notes (not findings)
* Art. 3: a national resident abroad is also «não residente na Região», so may choose b) (season, 2500$00) or c)
  (10 days, 1000$00) (`national_abroad_has_both_options`). A national resident elsewhere in Portugal outside the
  Region has only the 10-day fee (`mainland_national_only_ten_days`); whether such a person needs the authorisation
  at all depends on art. 10 of the regime da caça, not read, so this is not claimed as a gap.
* Art. 20: the caps are cumulative. a) (8 hunters) and e) (3 beaters per group) together would allow 11, but f)
  caps the batida group at 10 persons, so f) binds (`batida_f_binds`).
* Art. 28 does not cover art. 19 h) and i) (driving game, carrying birds of prey in the closed season)
  (`art28_excludes_19h_19i`); those breaches fall under no coima in this article. Deliberate exclusion on its face,
  noted only.
* Art. 37 n.º 3: payment remains possible for 9 days after the 5-day contest period has ended
  (`payment_outlasts_contest`).
* Art. 40 n.º 5: whether a new calendar that becomes effective mid-season replaces the previous one for the rest
  of that season is not stated; the per-season reading is the one encoded.

## Findings
None.

## Left out
Art. 10 n.os 1–3 (competence to issue licences, card model and cost by portaria), art. 37 n.º 1 («lei geral»)
beyond the routing flag, art. 40 n.os 1, 3, 6 (approval and publication channels).
-/

namespace Law.Acts.DRR_4_1985_A.P007

open Law

/-- Whole escudos. -/
abbrev Escudos := Int

/-! ## Art. 3 — special hunting authorisation fees -/

/-- The applicant facts relevant to art. 3. -/
structure Applicant where
  national : Bool
  residentInRegion : Bool
  residentAbroad : Bool

inductive Period | season | tenDays
  deriving DecidableEq, Repr

/-- Source: DRR 4/1985/A [corpo] art. 3 n.º 1 a)-c) (vigor 1900-01-01). Fee for the special hunting
authorisation: a) foreigner not resident in the Region, 4000$00 per season; b) national resident abroad,
2500$00 per season; c) national or foreigner not resident in the Region, 1000$00 per 10 days. `none` when the
article names no fee for that applicant and period. -/
def specialFee (a : Applicant) : Period → Option Escudos
  | .season =>
      if !a.national && !a.residentInRegion then some 4000
      else if a.national && a.residentAbroad then some 2500
      else none
  | .tenDays => if !a.residentInRegion then some 1000 else none

/-- Source: DRR 4/1985/A [corpo] art. 3 n.º 2 (vigor 1900-01-01). The authorisation includes the use of beaters,
ferrets and birds of prey, where the regulation permits it in the case at hand. -/
def includesAuxiliaries (permittedByRegulation : Bool) : Bool := permittedByRegulation

theorem national_abroad_has_both_options :
    specialFee ⟨true, false, true⟩ .season = some 2500 ∧
    specialFee ⟨true, false, true⟩ .tenDays = some 1000 := by decide

theorem mainland_national_only_ten_days :
    specialFee ⟨true, false, false⟩ .season = none ∧
    specialFee ⟨true, false, false⟩ .tenDays = some 1000 := by decide

/-- Region residents (who are not, consistently, residents abroad) are never priced by art. 3. -/
theorem resident_no_fee (a : Applicant) (p : Period) (h : a.residentInRegion = true)
    (h' : a.residentAbroad = false) : specialFee a p = none := by
  cases p <;> simp [specialFee, h, h']

/-! ## Art. 10 — hunting licences -/

/-- Source: DRR 4/1985/A [corpo] art. 10 n.º 5, n.º 6 (vigor 1900-01-01). A verbal licence request must be
accompanied by the «carta de caçador», and, for a licence with use of a shotgun, also by the hunting-insurance
document. -/
def licenceRequestComplete (showsCarta withShotgun showsInsurance : Bool) : Bool :=
  showsCarta && (!withShotgun || showsInsurance)

/-- Source: DRR 4/1985/A [corpo] art. 10 n.º 4 (vigor 1900-01-01). Five times the municipal share of a licence
fee: the whole fee if the licence was issued by a câmara municipal (share = one fifth), else 0. -/
def municipalShareTimes5 (issuedByMunicipality : Bool) (fee : Escudos) : Escudos :=
  if issuedByMunicipality then fee else 0

/-- Source: DRR 4/1985/A [corpo] art. 10 n.º 4 (vigor 1900-01-01). The municipal share in whole escudos
(one fifth of the fee, floored). -/
def municipalShare (issuedByMunicipality : Bool) (fee : Escudos) : Escudos :=
  municipalShareTimes5 issuedByMunicipality fee / 5

theorem municipalShare_le (fee : Int) (h : 0 ≤ fee) (b : Bool) :
    0 ≤ municipalShare b fee ∧ 5 * municipalShare b fee ≤ fee := by
  cases b
  · simp [municipalShare, municipalShareTimes5]; exact h
  · show 0 ≤ fee / 5 ∧ 5 * (fee / 5) ≤ fee
    constructor <;> omega

/-! ## Art. 20 — party limits on free hunting ground -/

inductive Mode | batida | salto | espera | other
  deriving DecidableEq, Repr

/-- One hunter alone or one group of hunters. -/
structure Party where
  mode : Mode
  hunters : Nat
  dogs : Nat              -- adult dogs (pack)
  puppiesUnder1 : Nat     -- puppies under one year
  ferrets : Nat
  maxBeatersOfOneHunter : Nat
  beaters : Nat
  secretaries : Nat
  secretaryInLine : Bool
  huntsQuail : Bool
  pointingDog : Bool      -- «cão de parar» (judgement input)

/-- Source: DRR 4/1985/A [corpo] art. 20 a)-h) (vigor 1988-10-27). The party respects every limit of art. 20
(only applicable on «terrenos onde seja livre o direito de caçar», `freeGround`). -/
def art20Ok (freeGround : Bool) (p : Party) : Bool :=
  !freeGround ||
  ( -- a)
    (p.mode != .batida || p.hunters ≤ 8) &&
    -- b)
    ((p.mode != .salto && p.mode != .espera) || p.hunters ≤ 2) &&
    -- c)
    (p.mode != .salto || p.dogs + p.puppiesUnder1 ≤ 2) &&
    (p.mode != .batida || (p.dogs ≤ 12 && p.puppiesUnder1 ≤ 2)) &&
    -- d)
    p.ferrets ≤ 3 &&
    -- e)
    (p.mode != .batida || (p.maxBeatersOfOneHunter ≤ 1 && p.beaters ≤ 3)) &&
    -- f)
    (p.mode != .batida || p.hunters + p.beaters + p.secretaries ≤ 10) &&
    -- g)
    (p.mode != .salto || (p.secretaries ≤ 1 && !p.secretaryInLine)) &&
    -- h)
    (!p.huntsQuail || p.pointingDog))

/-- a) and e) alone would admit 8 hunters with 3 beaters; f) forbids it. -/
theorem batida_f_binds :
    let p : Party := ⟨.batida, 8, 0, 0, 0, 1, 3, 0, false, false, false⟩
    p.hunters ≤ 8 ∧ p.beaters ≤ 3 ∧ art20Ok true p = false := by decide

/-- In batida, a full group of 8 hunters can bring at most 2 beaters and secretaries combined. -/
theorem batida_eight_hunters (p : Party) (hm : p.mode = .batida) (h8 : p.hunters = 8)
    (h : art20Ok true p = true) : p.beaters + p.secretaries ≤ 2 := by
  simp [art20Ok, hm, h8] at h
  omega

/-! ## Art. 23 — correction of game density -/

/-- Source: DRR 4/1985/A [corpo] art. 23 n.º 2 (vigor 1900-01-01). The request is deemed granted unless the
applicant receives, within 5 days of `filed`, a duly justified contrary decision. -/
def deemedGranted (filed : Date) (contraryReceived : Option Date) (justified : Bool) : Bool :=
  match contraryReceived with
  | some r => !(justified && decide (r.toDays ≤ filed.toDays + 5))
  | none => true

/-- Source: DRR 4/1985/A [corpo] art. 23 n.º 3 (vigor 1900-01-01). Means usually not permitted may be
authorised at any time of year when the entities judge it convenient and they are the most advisable for a rapid
correction; never toxic products. -/
def exceptionalMeansAuthorisable (toxic convenient mostAdvisable : Bool) : Bool :=
  !toxic && convenient && mostAdvisable

theorem toxic_never (c m : Bool) : exceptionalMeansAuthorisable true c m = false := by
  simp [exceptionalMeansAuthorisable]

/-- A late contrary decision does not undo the tacit approval. -/
theorem late_decision_ineffective (f r : Date) (h : f.toDays + 5 < r.toDays) :
    deemedGranted f (some r) true = true := by
  simp [deemedGranted]; omega

/-! ## Art. 27 — release of reared game -/

/-- Source: DRR 4/1985/A [corpo] art. 27 (vigor 1900-01-01). The notice to the Direcção Regional dos Recursos
Florestais of an intended release is given at least 15 days in advance. -/
def releaseNoticeTimely (notified release : Date) : Bool :=
  notified.toDays + 15 ≤ release.toDays

/-! ## Art. 28 — coima -/

inductive Art19Item | a | b | c | d | e | f | g | h | i
  deriving DecidableEq, Repr

inductive Breach
  | art18
  | art19 (k : Art19Item)
  | art20
  deriving DecidableEq, Repr

/-- Source: DRR 4/1985/A [corpo] art. 28 (vigor 1900-01-01). Breaches covered: arts. 18, 19 a) to g), 20. -/
def art28Covers : Breach → Bool
  | .art18 => true
  | .art19 .h | .art19 .i => false
  | .art19 _ => true
  | .art20 => true

/-- Source: DRR 4/1985/A [corpo] art. 28 (vigor 1900-01-01). Lower and upper bound of the coima, 20000$00 to
50000$00. -/
def coimaMin : Escudos := 20000
/-- Source: DRR 4/1985/A [corpo] art. 28 (vigor 1900-01-01). Upper bound of the coima. -/
def coimaMax : Escudos := 50000

/-- Outcome of an art. 28 breach. -/
structure Sanction where
  coima : Escudos
  interdiction : Bool
  forfeiture : Bool

/-- Source: DRR 4/1985/A [corpo] art. 28 (vigor 1900-01-01). A sanction is lawful under art. 28 iff the breach is
covered, the coima is within the frame and the interdiction of the right to hunt and the forfeiture of
instruments and products are both imposed («acarreta sempre»). -/
def art28Lawful (b : Breach) (s : Sanction) : Bool :=
  art28Covers b && decide (coimaMin ≤ s.coima) && decide (s.coima ≤ coimaMax) && s.interdiction && s.forfeiture

theorem art28_excludes_19h_19i (s : Sanction) :
    art28Lawful (.art19 .h) s = false ∧ art28Lawful (.art19 .i) s = false := by
  simp [art28Lawful, art28Covers]

/-! ## Art. 30 — licence not carried -/

/-- Source: DRR 4/1985/A [corpo] art. 30 n.º 1, n.º 2 (vigor 1900-01-01). A hunter warned at hour `warned` for
not carrying a licence (art. 4) commits a hunting infraction unless he proves he holds it within 48 hours. -/
def art30Infraction (warned : Nat) (proofAt : Option Nat) : Bool :=
  match proofAt with
  | some t => !decide (t ≤ warned + 48)
  | none => true

/-! ## Art. 37 — coima proceedings -/

inductive Route | lawGeneral | regionalForestry
  deriving DecidableEq, Repr

/-- Source: DRR 4/1985/A [corpo] art. 37 n.º 1, n.º 2 (vigor 1900-01-01). Concurrence of crime and
contra-ordenação follows the general law; a breach punished only by coima goes to the Direcção Regional dos
Recursos Florestais. -/
def route (crimeConcurrence : Bool) : Route :=
  if crimeConcurrence then .lawGeneral else .regionalForestry

/-- Source: DRR 4/1985/A [corpo] art. 37 n.º 3 (vigor 1900-01-01). Written challenge within 5 days of receiving
the notification. -/
def challengeTimely (received filed : Date) : Bool := filed.toDays ≤ received.toDays + 5

/-- Source: DRR 4/1985/A [corpo] art. 37 n.º 3, n.º 5 (vigor 1900-01-01). Voluntary payment within the two weeks
(14 days) after receipt; if not paid by then, the case goes to the Ministério Público for enforcement (on day
`today`). -/
def sendToMP (received : Date) (paidOn : Option Date) (today : Date) : Bool :=
  decide (received.toDays + 14 < today.toDays) &&
  match paidOn with
  | some p => !decide (p.toDays ≤ received.toDays + 14)
  | none => true

theorem payment_outlasts_contest (r p : Date) (h1 : r.toDays + 5 < p.toDays) (h2 : p.toDays ≤ r.toDays + 14)
    (today : Date) : challengeTimely r p = false ∧ sendToMP r (some p) today = false := by
  simp [challengeTimely, sendToMP]; omega

inductive Island | saoMiguel | terceira | faial | other
  deriving DecidableEq, Repr

inductive Treasury | secretariaRegionalFinancas | fazendaPublica
  deriving DecidableEq, Repr

/-- Source: DRR 4/1985/A [corpo] art. 37 n.º 4 (vigor 1900-01-01). Voluntary payments are deposited with the
Secretaria Regional de Finanças treasuries on São Miguel, Terceira and Faial, elsewhere with the Fazenda
Pública. -/
def depositTreasury : Island → Treasury
  | .saoMiguel | .terceira | .faial => .secretariaRegionalFinancas
  | .other => .fazendaPublica

/-! ## Art. 39 — court decisions -/

/-- Source: DRR 4/1985/A [corpo] art. 39 (vigor 1900-01-01). The registry sends the final decision within 10 days
of «trânsito em julgado». -/
def decisionSentTimely (finalAt sent : Date) : Bool := sent.toDays ≤ finalAt.toDays + 10

/-! ## Art. 40 — hunting calendars -/

/-- Source: DRR 4/1985/A [corpo] art. 40 n.º 2 (vigor 1900-01-01). Calendars are submitted by 30 April of each
year. -/
def calendarSubmittedTimely (year : Nat) (submitted : Date) : Bool :=
  decide (submitted ≤ (⟨year, 4, 30⟩ : Date))

/-- Source: DRR 4/1985/A [corpo] art. 40 n.º 4 (vigor 1900-01-01). The deliberations produce effects once 15 days
have elapsed after the posting of the editais: from the 16th day after posting. -/
def calendarEffective (posted day : Date) : Bool := posted.toDays + 15 < day.toDays

inductive Governing | current | previous
  deriving DecidableEq, Repr

/-- Source: DRR 4/1985/A [corpo] art. 40 n.º 5 (vigor 1900-01-01). The new calendar governs the season only if it
was approved and is effective on the season's first day; otherwise the previous season's calendar stays in force. -/
def governingCalendar (approved : Bool) (posted : Option Date) (seasonStart : Date) : Governing :=
  match approved, posted with
  | true, some p => if calendarEffective p seasonStart then .current else .previous
  | _, _ => .previous

/-- Editais posted 15 days or less before the season leave the previous calendar in force. -/
theorem late_posting_previous (p s : Date) (h : s.toDays ≤ p.toDays + 15) :
    governingCalendar true (some p) s = .previous := by
  simp [governingCalendar, calendarEffective]; omega

end Law.Acts.DRR_4_1985_A.P007
