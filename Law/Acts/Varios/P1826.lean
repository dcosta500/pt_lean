import Law.Common
import Law.Prazos.Auxiliares

/-!
# Varios — batch 1826

## Articles formalized
* DL 128/2006 [corpo] arts. 17, 26, 27, 31-B, 32 (vehicle registration: validity of the special matrícula,
  30-working-day deadline after tax validation, limits on manufacturer certification, split of
  coima proceeds, coima frame for missing the art. 26 deadline).
* DL 101/2006 [corpo] arts. 13, 15, 17, 21, 37, 44 (continuing-care network RNCCI: expected stay of each
  inpatient unit, respite stays, day-unit opening hours, promoters' 30/90-day notice duties, 30-day closure notice).
* DL 37/2007 [decreto] arts. 5, 16 (centralized public procurement: mandatory centralization, nullity,
  exclusions from art. 22 DL 197/99; 90-day deadline for implementing regulations).
* DL 272/2009 [corpo] arts. 2, 6, 7, 8, 44 (high-performance sport: escalão definitions, levels A/B/C for
  Olympic, non-Olympic and disability sports, transitional registration request within 3 months).
* DL 49-A/2012 [decreto] art. 6 (DGRM revenue: share of port revenue up to 3 %).
* DL 171/2015 [corpo] arts. 15, 19 (criminal-records certificates: 3-month validity, access codes up to one
  year, who may request them, 60-day trigger for requests to foreign central authorities).


## Modelling choices and readings
* In periods in days the day of the event is not counted; months use `Law.Prazos.addMonths`
  (CC 279 c)). The last day counts. A lack exists only once it has passed (`emFalta`, with `hoje`).
* DL 128/2006 art. 26: the request goes to a public service and the diploma has no counting rule, so
  the 30 days are working days (CPA art. 87 c), `fimDiasUteis`). The other reading, 30 consecutive
  days with the end passed from a Sunday or holiday (`fimDoPrazo`), ends earlier.
* Periods for an act in consecutive days or months pass their end from a Sunday or holiday (CC 279
  e)): art. 27 b) of DL 128/2006, DL 37/2007 art. 16 and DL 272/2009 art. 44 (its n.º 4 sends to CC
  279 as a whole). Antecedences, durations, validities and waiting times do not pass.
* DL 128/2006 art. 27 b) names no start for the three weeks: they are counted from the request.
* DL 101/2006 art. 44 n.º 3 «se mantém durante 30 dias»: the day of posting is not counted (CC 279
  b)), so the notice may be removed from the day after the thirtieth. Counting the posting day as
  the first of the thirty, the other reading, allows it one day earlier.
* DL 171/2015 art. 19 n.º 6: the 60 days have passed only after the sixtieth day.
* DL 128/2006 art. 17 n.º 2 "prorrogada por igual período" is read as a single extension of 180 days.
  The tax authorities' ceiling (n.º 3) is a parameter. Art. 27 b) "três semanas" = 21 days.
* DL 128/2006 art. 31-B: shares kept exact as `amount × percent` (units of 1/100 cent).
* DL 101/2006 arts. 13/15/17: `unitForExpectedStay` encodes only the bounds that these articles give
  to the expected length of stay: convalescença ≤ 30, média duração 31–89, longa duração > 90 days.
  The criteria of referral and admission are in Portaria 174/2014 (art. 32 n.º 10; see Findings).
  Art. 21 n.º 3 "oito horas por dia, no mínimo nos dias úteis" read as: every working day ≥ 8 hours.
* DL 37/2007 art. 5 n.º 4: the exception needs both a prior express authorization and the grounded
  proposal that must precede it. N.º 8 a) "não exceda" is ≤ 100 000 € in every later year.
* DL 272/2009 arts. 6–8: a result is (escalão, event kind, position, number of participants);
  "1.º terço" is `3·pos ≤ n`, "1.ª metade" is `2·pos ≤ n`: in a table of 10, 4th place is outside
  the third. Rounding the third (or the half of an odd table) up is the other reading. In art. 8,
  "campeonatos do mundo, campeonatos da Europa e taças do mundo de boccia" is one event kind
  (`champ`); the "desde que, uns e outros, correspondam ao 1.º terço" clause is applied to every
  limb of the alínea. Level-C participation (portaria of art. 9) and
  qualification for the Games are `Bool` inputs. The athlete's level is the best level any limb gives.
* DL 272/2009 art. 44 n.º 1 «não constem, durante aquele período de tempo, ainda que parcialmente,
  do registo»: being left out of the register in part of the period is enough, as n.ºs 2 d), 3 and 5
  speak of the years that are missing. The other reading asks for never having been in it during the
  period; then every year would always be missing.
* DL 171/2015 art. 19 n.º 4 "até ao limite máximo de um ano" = 12 months (CC 279 c)).

## Theorems
* `matricula_le_360`, `matricula_le_taxCap` (DL 128/2006 art. 17).
* `coima_only_if_validation`, `coima_only_if_late` (arts. 26/32 fit together); `split_total` (art. 31-B).
* `stay_gap_exactly_90`: exactly 90 days is the only expected length of stay outside the bounds of
  DL 101/2006 arts. 13/15/17. See Findings.
* `authorization_without_proposal_no_cure` (DL 37/2007 art. 5 n.ºs 4/6).
* `half_of_third`, `art7_never_better_than_art6` (a result never earns a higher level in a
  non-Olympic sport than in an Olympic one), `art8_team_games_monotone` (a better Paralympic team position
  never yields a lower level for the same event).
* `art44_deadline_example`, `electronic_channel_narrower`, `code_outlives_certificate` (DL 171/2015).

## Findings
* The bounds of DL 101/2006 art. 15 n.º 3 («superior a 30 e inferior a 90 dias consecutivos») and
  art. 17 n.º 2 («superior a 90 dias consecutivos») do not meet: exactly 90 days is in neither
  (`stay_gap_exactly_90`). A stay of 90 days still has a unit: art. 32 n.º 10 leaves the rules
  of referral and admission to a portaria, and Portaria 174/2014, art. 19 n.º 4, refers to média
  duração the cases «com previsibilidade de ganhos funcionais atingíveis até 90 dias consecutivos»,
  which include exactly 90.

## Notes
* DL 128/2006 art. 32 only bites when the matrícula depends on prior tax validation (art. 26 applies only then).
* DL 171/2015 art. 15 n.º 3 sets no validity for certificates issued by using an access code; each use issues
  a new certificate (n.º 2 c)), so the code (up to one year) outlives a 3-month certificate.

## Left out
* DL 128/2006 art. 17 n.º 1 (no type approval needed, no condition to test), art. 27 n.º 1, body
  (the duty to issue the certification), art. 32 n.º 2 (competence).
* DL 101/2006 art. 13 n.ºs 1, 2, 4, art. 15 n.ºs 1, 2, 4, 5, art. 17 n.º 1 and art. 21 n.ºs 1, 2
  (description and purpose of the units, coexistence), art. 37 a), b) (obligations without numbers),
  art. 44 n.ºs 1, 2 (publication and communications of the regulator).
* DL 37/2007 art. 5 n.ºs 1, 2, 3, 5, 7 (forms of centralized contracting, who bears the expense,
  categories fixed by portaria, delegation, safeguard of other regimes).
* DL 272/2009 art. 2 a)–e), h), i) (definitions with no decidable content), art. 44 n.º 5 (how the
  elements of the request are arranged).
* DL 49-A/2012 art. 6 n.ºs 1, 2 a)–d), f), 3 (revenues without numbers, fixing of the amounts).
  Arts. 3, 4, 9 are triaged (organisational).
* DL 171/2015 art. 15 n.ºs 1, 2 (when a certificate is issued), n.ºs 4, 5 (revoked), art. 19 n.ºs 5,
  7, 8 (content of the certificate, handing over the code, requests from abroad).
-/

namespace Law.Acts.Varios.P1826

open Law Law.Date
open Law.Prazos (emFalta fimDoPrazo fimDiasUteis passaFim)

/-! ## DL 128/2006 — vehicle registration -/

/-- Source: DL 128/2006 [corpo] art. 17 n.º 2 (vigor 1900-01-01). Base maximum validity of the matrícula (days). -/
def matriculaBaseDays : Nat := 180

/-- Source: DL 128/2006 [corpo] art. 17 n.ºs 2–3 (vigor 1900-01-01). Maximum validity in days: 180, doubled by one
extension "por igual período" when duly justified, never beyond the ceiling `taxCap` set by the tax authorities. -/
def matriculaMaxValidity (justifiedExtension : Bool) (taxCap : Nat) : Nat :=
  min (if justifiedExtension then 2 * matriculaBaseDays else matriculaBaseDays) taxCap

theorem matricula_le_360 (j : Bool) (c : Nat) : matriculaMaxValidity j c ≤ 360 := by
  unfold matriculaMaxValidity matriculaBaseDays; cases j <;> simp <;> omega

theorem matricula_le_taxCap (j : Bool) (c : Nat) : matriculaMaxValidity j c ≤ c := by
  unfold matriculaMaxValidity; exact Nat.min_le_right _ _

/-- Last day to request the identification document after the prior tax validation: 30 working days
(CPA art. 87 c)). Read as 30 consecutive days it would be `fimDoPrazo validation 30`.

Source: DL 128/2006 [corpo] art. 26 (vigor 1900-01-01). -/
def art26Deadline (validation : Date) : Date := fimDiasUteis validation 30

/-- On `hoje`, the deadline has passed without a request by it: a late one, or none at all. Only
when the matrícula depends on prior validation.

Source: DL 128/2006 [corpo] art. 26 (vigor 1900-01-01). -/
def art26Late (needsValidation : Bool) (validation hoje : Date) (request : Option Date) : Bool :=
  needsValidation && emFalta (art26Deadline validation) hoje request

/-- Source: DL 128/2006 [corpo] art. 27 n.º 1 a)–d) (vigor 2006-07-10). Manufacturer certification practice. -/
structure CertPractice where
  requiresTechInspection : Bool
  identificationDoubts : Bool
  requested : Date
  issued : Option Date   -- `none`: not yet issued
  fee : Cents
  requiresInvoiceOrVat : Bool

/-- On `hoje`: no technical inspection unless identity is doubtful, issue not overdue after three
weeks from the request, fee ≤ 100 €, and no invoice/VAT proof demanded.

Source: DL 128/2006 [corpo] art. 27 n.º 1 a)–d) (vigor 2006-07-10). -/
def certPracticeLawful (hoje : Date) (p : CertPractice) : Bool :=
  (!p.requiresTechInspection || p.identificationDoubts) &&
    !emFalta (fimDoPrazo p.requested 21) hoje p.issued &&
    decide (p.fee ≤ 10000) && !p.requiresInvoiceOrVat

/-- Requested on 20 May 2026, the three weeks end on the holiday of 10 June and pass to the 11th. -/
example : [11, 12].map (fun d => certPracticeLawful ⟨2026, 6, 30⟩
    ⟨false, false, ⟨2026, 5, 20⟩, some ⟨2026, 6, d⟩, 10000, false⟩) = [true, false] := by
  decide +kernel

/-- Source: DL 128/2006 [corpo] art. 31-B a)–c) (vigor 2018-01-11). Split of coima proceeds, in units of 1/100 cent:
60 % State, 20 % IMT, 20 % supervising entity. -/
structure Split where
  estado : Int
  imt : Int
  fiscalizadora : Int

/-- Source: DL 128/2006 [corpo] art. 31-B a)–c) (vigor 2018-01-11). -/
def coimaSplit (x : Cents) : Split := ⟨x * 60, x * 20, x * 20⟩

theorem split_total (x : Cents) :
    (coimaSplit x).estado + (coimaSplit x).imt + (coimaSplit x).fiscalizadora = 100 * x := by
  simp only [coimaSplit]; omega

/-- Source: DL 128/2006 [corpo] art. 32 n.º 1 (vigor 2018-01-11). Missing the art. 26 deadline is a
contraordenação punished with a coima from 50 € to 250 € (cents). -/
def art32Coima (needsValidation : Bool) (validation hoje : Date) (request : Option Date) :
    Option (Cents × Cents) :=
  if art26Late needsValidation validation hoje request then some (5000, 25000) else none

theorem coima_only_if_validation (v hoje : Date) (r : Option Date) :
    art32Coima false v hoje r = none := by
  simp [art32Coima, art26Late]

theorem coima_only_if_late (b : Bool) (v hoje r : Date) (h : r ≤ art26Deadline v) :
    art32Coima b v hoje (some r) = none := by
  simp [art32Coima, art26Late, emFalta, h]

/-- Validation on Monday 2 March 2026: the thirtieth working day is 14 April, and the thirtieth
consecutive one 1 April. Never requesting is punishable from 15 April. -/
example : art26Deadline ⟨2026, 3, 2⟩ = ⟨2026, 4, 14⟩ ∧
    fimDoPrazo ⟨2026, 3, 2⟩ 30 = ⟨2026, 4, 1⟩ ∧
    art32Coima true ⟨2026, 3, 2⟩ ⟨2026, 4, 14⟩ none = none ∧
    art32Coima true ⟨2026, 3, 2⟩ ⟨2026, 4, 15⟩ none = some (5000, 25000) := by
  decide +kernel

/-- Validation on 6 March 2026: even in consecutive days the end is not Sunday 5 April. -/
example : fimDoPrazo ⟨2026, 3, 6⟩ 30 = ⟨2026, 4, 6⟩ := by decide +kernel

/-! ## DL 101/2006 — continuing-care network -/

inductive CareUnit | convalescenca | mediaDuracao | longaDuracao
  deriving DecidableEq, Repr

/-- Source: DL 101/2006 [corpo] art. 13 n.º 3 (vigor 1900-01-01). Convalescença: expected stay up to 30 days.
Source: DL 101/2006 [corpo] art. 15 n.º 3 (vigor 1900-01-01). Média duração: more than 30 and less than 90 days.
Source: DL 101/2006 [corpo] art. 17 n.º 2 (vigor 1900-01-01). Longa duração: more than 90 consecutive days. -/
def unitForExpectedStay (d : Nat) : Option CareUnit :=
  if d ≤ 30 then some .convalescenca
  else if d < 90 then some .mediaDuracao
  else if 90 < d then some .longaDuracao
  else none

/-- Finding: exactly 90 days is outside the bounds of art. 15 n.º 3 («inferior a 90») and of art. 17
n.º 2 («superior a 90»). Such a stay still has a unit: Portaria 174/2014 art. 19 n.º 4 refers the
cases «até 90 dias» to média duração. -/
theorem stay_gap_exactly_90 (d : Nat) : unitForExpectedStay d = none ↔ d = 90 := by
  unfold unitForExpectedStay
  constructor
  · intro h; split at h <;> (try split at h) <;> (try split at h) <;> first | omega | cases h
  · intro h; subst h; decide

/-- Source: DL 101/2006 [corpo] art. 17 n.º 3 (vigor 1900-01-01). Shorter (respite) stay in a longa-duração unit:
only for difficulties in family support or carer's rest, up to 90 days per year. -/
def longaRespiteOk (familySupportDifficulty carerRest : Bool) (usedThisYear requested : Nat) : Bool :=
  (familySupportDifficulty || carerRest) && decide (usedThisYear + requested ≤ 90)

/-- Source: DL 101/2006 [corpo] art. 21 n.º 3 (vigor 1900-01-01). The day unit opens eight hours a day, at least
on every working day. -/
def dayUnitScheduleOk (isWorkingDay : Nat → Bool) (hours : Nat → Nat) (days : List Nat) : Bool :=
  days.all fun d => !isWorkingDay d || decide (8 ≤ hours d)

/-- Source: DL 101/2006 [corpo] art. 37 c) (vigor 1900-01-01). Internal regulation (with maps and staff) sent to the
regional coordination team at least 30 days before it enters into force. -/
def regulationSentOnTime (sent entryIntoForce : Date) : Bool := sent.toDays + 30 ≤ entryIntoForce.toDays

/-- Source: DL 101/2006 [corpo] art. 37 d) (vigor 1900-01-01). Cessation of activity communicated at least 90 days
in advance. -/
def cessationNoticeOk (notice cessation : Date) : Bool := notice.toDays + 90 ≤ cessation.toDays

/-- On closure of a unit (or end of a team), the notice naming the substitute stays on the main door
for 30 days after the day it is posted: it may be removed from the next day on.

Source: DL 101/2006 [corpo] art. 44 n.º 3 (vigor 2015-08-27). -/
def closureNoticeRemovable (closure : Bool) (posted today : Date) : Bool :=
  !closure || decide (posted.toDays + 30 < today.toDays)

/-- Posted on 2 March 2026, the thirtieth day is 1 April. -/
example : [1, 2].map (fun d => closureNoticeRemovable true ⟨2026, 3, 2⟩ ⟨2026, 4, d⟩) =
    [false, true] := by
  decide +kernel

/-! ## DL 37/2007 — centralized procurement -/

/-- Source: DL 37/2007 [decreto] art. 5 n.º 4 (vigor 2024-01-30). Facts of a direct procurement. -/
structure Procurement where
  boundEntity : Bool
  inCentralCategory : Bool
  directContracting : Bool
  priorExpressAuthorization : Bool
  groundedProposal : Bool

/-- Source: DL 37/2007 [decreto] art. 5 n.º 4 (vigor 2024-01-30). A bound entity contracting directly in a
centralized category without prior express authorization preceded by a grounded proposal violates n.º 4. -/
def art5Violation (p : Procurement) : Bool :=
  p.boundEntity && p.inCentralCategory && p.directContracting &&
    !(p.priorExpressAuthorization && p.groundedProposal)

/-- Source: DL 37/2007 [decreto] art. 5 n.º 6 (vigor 2024-01-30). Contracts concluded in breach of n.º 4 are null. -/
def contractNull (p : Procurement) : Bool := art5Violation p

theorem authorization_without_proposal_no_cure (p : Procurement)
    (h : p.boundEntity ∧ p.inCentralCategory ∧ p.directContracting) (hp : p.groundedProposal = false) :
    contractNull p = true := by
  obtain ⟨a, b, c⟩ := h
  simp [contractNull, art5Violation, a, b, c, hp]

/-- Source: DL 37/2007 [decreto] art. 5 n.º 8 a) (vigor 2024-01-30). Art. 22 DL 197/99 does not apply to multi-year
charges under an ANCP framework agreement not exceeding 100 000 € in each following economic year. -/
def art22Excluded_a (underANCPFramework multiYear : Bool) (laterYearCharges : List Cents) : Bool :=
  underANCPFramework && multiYear && laterYearCharges.all (· ≤ 10000000)

/-- Source: DL 37/2007 [decreto] art. 5 n.º 8 b) (vigor 2024-01-30). Nor to multi-year PVE charges centralized by
ESPAP, registered in the DGO systems and compliant with the despacho of art. 9 n.º 1 DL 170/2008. -/
def art22Excluded_b (pve multiYear espap dgo despacho : Bool) : Bool :=
  pve && multiYear && espap && dgo && despacho

/-- Portarias and regulation approved within 90 days of the decree-law's entry into force (a
parameter); the end passes from a Sunday or holiday.

Source: DL 37/2007 [decreto] art. 16 (vigor 1900-01-01). -/
def art16Deadline (entryIntoForce : Date) : Date := fimDoPrazo entryIntoForce 90

/-! ## DL 272/2009 — high-performance sport -/

/-- Source: DL 272/2009 [corpo] art. 2 f), g) (vigor 1900-01-01). Escalão absoluto: senior, no maximum age;
escalão imediatamente inferior: the one just before, with maximum age not above 19. -/
inductive Escalao | absoluto | inferior | outro
  deriving DecidableEq, Repr

/-- Source: DL 272/2009 [corpo] art. 2 f), g) (vigor 1900-01-01). Classify an escalão from its data. -/
def classifyEscalao (senior precedesAbsolute : Bool) (maxAge : Option Nat) : Escalao :=
  match senior, maxAge with
  | true, none => .absoluto
  | _, some a => if precedesAbsolute && decide (a ≤ 19) then .inferior else .outro
  | _, _ => .outro

/-- A ranked result: escalão, whether it is a world/European championship (art. 8: also boccia world cups),
whether it is the Paralympic/Deaflympic Games (art. 8), position and number of participants. -/
structure Result where
  esc : Escalao
  champ : Bool
  games : Bool
  pos : Nat
  n : Nat

def Result.third (r : Result) : Bool := decide (3 * r.pos ≤ r.n)
def Result.half (r : Result) : Bool := decide (2 * r.pos ≤ r.n)
def Result.abs (r : Result) : Bool := r.esc == .absoluto
def Result.inf (r : Result) : Bool := r.esc == .inferior

/-- Level ranks: 3 = A, 2 = B, 1 = C, 0 = none. -/
def lvl (a b : Bool) : Nat := if a then 3 else if b then 2 else 0

/-- Source: DL 272/2009 [corpo] art. 6 a) i)–ii) (vigor 1900-01-01). Olympic individual: A = 1st third (absolute)
or top 3 (junior) at WC/EC; B = 1st half (absolute or junior). -/
def art6Ind (r : Result) : Nat :=
  lvl (r.champ && ((r.abs && r.third) || (r.inf && decide (r.pos ≤ 3))))
      (r.champ && (r.abs || r.inf) && r.half)

/-- Source: DL 272/2009 [corpo] art. 6 b) i)–ii) (vigor 1900-01-01). Olympic team: A = 1st half (absolute) or top 3
(junior); B = any participation (absolute) or 1st half (junior). -/
def art6Coll (r : Result) : Nat :=
  lvl (r.champ && ((r.abs && r.half) || (r.inf && decide (r.pos ≤ 3))))
      (r.champ && (r.abs || (r.inf && r.half)))

/-- Source: DL 272/2009 [corpo] art. 7 a) i)–ii) (vigor 1900-01-01). Non-Olympic individual: A = ≤ 8th and 1st third
(absolute) or ≤ 3rd with ≥ 24 participants (junior); B = 1st third (absolute) or ≤ 8th with ≥ 24 (junior). -/
def art7Ind (r : Result) : Nat :=
  lvl (r.champ && ((r.abs && decide (r.pos ≤ 8) && r.third) || (r.inf && decide (r.pos ≤ 3) && decide (24 ≤ r.n))))
      (r.champ && ((r.abs && r.third) || (r.inf && decide (r.pos ≤ 8) && decide (24 ≤ r.n))))

/-- Source: DL 272/2009 [corpo] art. 7 b) i)–ii) (vigor 1900-01-01). Non-Olympic team: A = ≤ 8th and 1st third
(absolute) or ≤ 3rd with ≥ 16 (junior); B = 1st third (absolute) or ≤ 8th and 1st third (junior). -/
def art7Coll (r : Result) : Nat :=
  lvl (r.champ && ((r.abs && decide (r.pos ≤ 8) && r.third) || (r.inf && decide (r.pos ≤ 3) && decide (16 ≤ r.n))))
      (r.champ && ((r.abs && r.third) || (r.inf && decide (r.pos ≤ 8) && r.third)))

/-- Source: DL 272/2009 [corpo] art. 8 a) i)–ii) (vigor 1900-01-01). Disability individual (all limbs in 1st third):
A = ≤ 8th at the Games or ≤ 3rd at WC/EC/boccia WC, absolute; B = 4th–6th absolute or ≤ 3rd junior at
WC/EC/boccia WC (Games qualification handled in `levelOf`). -/
def art8Ind (r : Result) : Nat :=
  lvl (r.third && r.abs && ((r.games && decide (r.pos ≤ 8)) || (r.champ && decide (r.pos ≤ 3))))
      (r.third && r.champ && ((r.abs && decide (4 ≤ r.pos) && decide (r.pos ≤ 6)) ||
        (r.inf && decide (r.pos ≤ 3))))

/-- Source: DL 272/2009 [corpo] art. 8 b) i)–ii) (vigor 1900-01-01). Disability team (all limbs in 1st third):
A = ≤ 4th at the Games or ≤ 3rd at WC/EC/boccia WC, absolute; B = 5th–8th at the Games, 4th–6th absolute or
≤ 3rd junior at WC/EC/boccia WC. -/
def art8Coll (r : Result) : Nat :=
  lvl (r.third && r.abs && ((r.games && decide (r.pos ≤ 4)) || (r.champ && decide (r.pos ≤ 3))))
      (r.third && ((r.abs && r.games && decide (5 ≤ r.pos) && decide (r.pos ≤ 8)) ||
        (r.champ && r.abs && decide (4 ≤ r.pos) && decide (r.pos ≤ 6)) || (r.champ && r.inf && decide (r.pos ≤ 3))))

inductive Sport | olympic | nonOlympic | disability
  deriving DecidableEq, Repr

/-- Source: DL 272/2009 [corpo] art. 6 (vigor 1900-01-01). Olympic qualification gives A; a semifinal-equivalent
result gives B (individual); level C by high-level national representation.
Source: DL 272/2009 [corpo] art. 7 (vigor 1900-01-01). Non-Olympic levels.
Source: DL 272/2009 [corpo] art. 8 (vigor 1900-01-01). Disability levels; Games qualification gives B (individual).
The athlete's rank is the best over all results and flags. -/
def levelOf (s : Sport) (collective : Bool) (rs : List Result)
    (gamesQualified semifinalEquivalent nationalRepHighLevel : Bool) : Nat :=
  let per : Result → Nat := fun r =>
    match s, collective with
    | .olympic, false => art6Ind r
    | .olympic, true => art6Coll r
    | .nonOlympic, false => art7Ind r
    | .nonOlympic, true => art7Coll r
    | .disability, false => art8Ind r
    | .disability, true => art8Coll r
  let flags : Nat :=
    match s, collective with
    | .olympic, false => if gamesQualified then 3 else if semifinalEquivalent then 2 else 0
    | .olympic, true => if gamesQualified then 3 else 0
    | .disability, false => if gamesQualified then 2 else 0
    | _, _ => 0
  let c : Nat := if nationalRepHighLevel then 1 else 0
  rs.foldl (fun m r => max m (per r)) (max flags c)

theorem half_of_third (r : Result) (ht : r.third = true) :
    r.half = true := by
  simp [Result.third, Result.half] at *; omega

theorem art7_never_better_than_art6 (r : Result) :
    art7Ind r ≤ art6Ind r ∧ art7Coll r ≤ art6Coll r := by
  obtain ⟨e, c, g, p, n⟩ := r
  cases e <;> cases c <;>
    simp [art7Ind, art6Ind, art7Coll, art6Coll, lvl, Result.third, Result.half, Result.abs, Result.inf] <;>
    (constructor <;> split <;> (try split) <;> (try split) <;> (try split) <;> omega)

theorem art8_team_games_monotone (n p q : Nat) (hpq : p ≤ q) (hp : 1 ≤ p) :
    art8Coll ⟨.absoluto, false, true, q, n⟩ ≤ art8Coll ⟨.absoluto, false, true, p, n⟩ := by
  simp [art8Coll, lvl, Result.third, Result.abs, Result.inf]
  split <;> (try split) <;> (try split) <;> (try split) <;> omega

/-- At least 12 years as non-professional high-competition athlete at the entry into force of DL
10/2009, and left out of the IDP register in at least part of that period (`omittedInPeriod`).

Source: DL 272/2009 [corpo] art. 44 n.º 1 (vigor 1900-01-01). -/
def art44Eligible (years : Nat) (omittedInPeriod : Bool) : Bool :=
  decide (12 ≤ years) && omittedInPeriod

/-- Three months from the decree-law's entry into force, under CC 279: the corresponding day,
passed from a Sunday or holiday to the next working day.

Source: DL 272/2009 [corpo] art. 44 n.ºs 1, 4 (vigor 1900-01-01). -/
def art44Deadline (entryIntoForce : Date) : Date :=
  passaFim (Law.Prazos.addMonths entryIntoForce 3)

/-- Source: DL 272/2009 [corpo] art. 44 n.ºs 1–4 (vigor 1900-01-01). Request admissible: eligible, filed by the
deadline (otherwise the right lapses), instructed with elements a)–d) confirmed by the federation. -/
def art44Admissible (years : Nat) (omittedInPeriod : Bool) (entryIntoForce request : Date)
    (elementsComplete federationConfirms : Bool) : Bool :=
  art44Eligible years omittedInPeriod && decide (request ≤ art44Deadline entryIntoForce) &&
    elementsComplete && federationConfirms

/-- Three months from 30 November 2009 end on Sunday 28 February 2010, and pass to 1 March. -/
theorem art44_deadline_example : art44Deadline ⟨2009, 11, 30⟩ = ⟨2010, 3, 1⟩ := by
  decide +kernel

/-- Left out of the register in some year only, the athlete may still ask, until 1 March. -/
example : [1, 2].map (fun d => art44Admissible 12 true ⟨2009, 11, 30⟩ ⟨2010, 3, d⟩ true true) =
    [true, false] := by
  decide +kernel

/-! ## DL 49-A/2012 — DGRM revenue -/

/-- Source: DL 49-A/2012 [decreto] art. 6 n.º 2 e) (vigor 2012-11-05). The DGRM share of a port's operating revenue
is at most 3 %. -/
def portShareOk (portRevenue share : Cents) : Bool := decide (share * 100 ≤ portRevenue * 3)

/-! ## DL 171/2015 — criminal-records certificates -/

/-- Source: DL 171/2015 [corpo] art. 15 n.º 3 (vigor 2019-09-17). Certificates not issued through the use of an access
code are valid three months from issue; for code-use certificates the article sets no validity (`none`). -/
def certificateExpiry (issuedByCodeUse : Bool) (issue : Date) : Option Date :=
  if issuedByCodeUse then none else some (Law.Prazos.addMonths issue 3)

inductive Holder | natural | legal
  deriving DecidableEq, Repr

inductive Requester | holder | legitimateRep | legalRep | authorizedThirdParty
  deriving DecidableEq, Repr

/-- Source: DL 171/2015 [corpo] art. 19 n.ºs 1–3 (vigor 2022-10-31). Who may request an access code, in person
(`electronic = false`) or through the Ministry of Justice platform (`electronic = true`). -/
def mayRequestCode (h : Holder) (r : Requester) (electronic : Bool) (writtenAuthorization : Bool) : Bool :=
  match electronic, h, r with
  | false, .natural, .holder => true
  | false, .natural, .legitimateRep => true
  | false, .legal, .legalRep => true
  | false, .legal, .authorizedThirdParty => writtenAuthorization
  | true, .natural, .holder => true
  | true, .legal, .legalRep => true
  | _, _, _ => false

theorem electronic_channel_narrower :
    mayRequestCode .legal .authorizedThirdParty false true = true ∧
    mayRequestCode .legal .authorizedThirdParty true true = false ∧
    mayRequestCode .natural .legitimateRep true true = false := by decide

/-- Source: DL 171/2015 [corpo] art. 19 n.º 4 (vigor 2022-10-31). The access code's validity, chosen by the
requester, ends at most one year after the request. -/
def codeValidityOk (request chosenEnd : Date) : Bool :=
  decide (chosenEnd ≤ Law.Prazos.addMonths request 12)

/-- A request to a foreign central authority follows a code-use certificate only once 60 days have
passed since the last certificate received from it (or since the end of its legal deadline when none
was received): from the sixty-first day on.

Source: DL 171/2015 [corpo] art. 19 n.º 6 (vigor 2022-10-31). -/
def foreignRequestDue (anchor today : Date) : Bool := decide (anchor.toDays + 60 < today.toDays)

/-- Last certificate received on 2 March 2026: the sixtieth day is 1 May. -/
example : [1, 2].map (fun d => foreignRequestDue ⟨2026, 3, 2⟩ ⟨2026, 5, d⟩) = [false, true] := by
  decide +kernel

theorem code_outlives_certificate :
    codeValidityOk ⟨2025, 1, 10⟩ ⟨2026, 1, 10⟩ = true ∧
    certificateExpiry false ⟨2025, 1, 10⟩ = some ⟨2025, 4, 10⟩ := by decide

end Law.Acts.Varios.P1826
