import Law.Common
import Law.Prazos.Counting

/-!
# Portaria n.º 243/2013 (licensing of electricity generation in the special regime), batch 007

## Articles formalized
Art. 3 (competence split at 10 MVA), art. 9 (30-day opinion of the RESP operator, suspensions), art. 10 (reservation
of the reception point, 30-day caução of 5 000 EUR per MW, selection of competing requests, return of the caução,
n.º 14 exemption), art. 11 (4/24-month period to request the production licence, 2/12-month extensions, discount
route), art. 13 (20-day conformity check, 10-day correction, rejection, éditos, 10-day objections), art. 14 (20/30-day
consultations, suspension), art. 15 (30-day decision, favourable decision = licence granted), art. 16 n.os 4-7 (RECAPE
condition, works bar, suspension of the start-up period capped at 5 months), art. 19 n.os 1 a), g), 2-3 (30-day caução
of 2 % capped at 10 M EUR, forfeiture/release), art. 20 (2/3/5/6-year execution periods, two extensions of up to half
the initial period, discount condition), art. 21 (20-day decision, refusal grounds, 90-day provisional exploitation),
art. 22 (30 days from the later of two events), art. 25 (classification of alterations into authorisation / prior
communication with deadline / mere prior communication, wind exclusion, 20-day tacit effect, operator opinion),
art. 25-A (discount of at least 5 %, base tariff on change, shorter guarantee period, exemptions), art. 27 and art. 28
(caps per technology on power increases, cumulative), art. 32 (caducity grounds, 6-month renunciation notice,
forfeiture of the caução), art. 33 (revocation grounds, 6-month interruption, at least 10 days to answer).

## Modelling choices and readings
* Day periods are elapsed day counts (`Nat`) from the triggering event; the portaria does not say whether they are
  business days, so the unit is left to the caller. Month periods are counted in months; art. 16/20 dates use
  `addMonths` (day clamped to the month's length).
* Power is in kW (MW × 1000) and apparent power in kVA. Money in cents, rates in milli-percent (`Law.Rate`).
* Art. 10 n.º 12 «5.000 por cada MW» is read pro rata (5 EUR per kW); a per-started-MW reading would round up.
* Art. 11 n.º 1: a different initial period fixed by the Contrato/adjudication replaces the default; the extension cap
  of n.º 3 then follows the n.º 1/n.º 2 class of the project. The n.º 4 discount route is an alternative to the n.º 3
  extension «até ao mesmo limite temporal», not additional (`art11_max_total`); in art. 20 n.º 4 it is an additional
  extension (`art20_max_total_twice_initial`).
* Art. 15 n.º 1 counts from the end of the last art. 14 n.º 1/2 consultation period; when neither consultation is made,
  the 30 days are counted from the regular instruction of the request (reading; the text is silent).
* Art. 20 n.º 2: the special cases a)-c) can overlap (a public-procurement promoter of a hydro plant, offshore plant).
  The text does not rank them; `art20MaxMonths` takes the longest applicable period (`art20_cases_overlap`). Not a
  finding: the most specific/longer case is the natural reading.
* Art. 25 n.º 1 lists alterations «nomeadamente»; a change of reception point that affects the location of an
  installed plant is `unlisted` (no regime given by these articles).
* Art. 25-A n.º 5 lets the discount be replaced by a financial contribution of unspecified amount, subject to the
  minister's acceptance; modelled as an alternative to the 5 % floor.
* Art. 27 n.º 2 d) iii) / art. 28 n.º 3 c): hydro plants above 10 MW fall in «outras tecnologias» (cap set by despacho:
  a parameter). For art. 28 the 10 MW «total» is read on the resulting injection power.
* A notice due some months or years before an act is counted back from the act
  (`Law.Prazos.mesesAntes`): the last day is the corresponding one, or the end of that month.

## Notes (not findings)
* Art. 25-A n.º 3 «tem de ser inferior à mais baixa» is implied by the 5 % floor of n.º 1 for any positive tariff
  (`art25A_n3_implied_by_floor`); the exemption in n.º 6 for alterations under art. 25 n.os 5 and 7 is redundant, since
  n.º 1 only covers art. 25 n.º 1 alterations.
* Art. 32 n.º 3 exception for case d) (caução already returned under art. 19 n.º 3) cannot occur: art. 19 n.º 3
  returns it only when exploitation starts in time, which requires the works to be concluded in time
  (`art32_d_exception_unreachable`).
* Art. 28 n.º 3 d) ends with a stray «~» in the DB text.

## Findings
* `art10_n14_crossref_readings_differ`: art. 10 n.º 14 «O disposto no n.º 9 não se aplica aos
  requerentes que, no âmbito de procedimento concursal, prestem caução que contemple a situação de
  incumprimento do prazo para apresentação do pedido de licença de produção». N.º 9 is the DGEG
  internal evaluation form for missing information; the caução is in n.º 11. Only the reference is
  wrong: n.º 13 («A caução prestada nos termos do n.º 11») and art. 32 n.º 3 («caução prevista no
  n.º 11 do artigo 10.º») have the right number, and the exemption is from that caução. The theorem
  compares this with the letter alone. The wording before Portaria 133/2015 is not in the DB.

## Left out
Art. 3 n.º 1 b)-d), n.º 3 (pure competences, folded into `Authority`); art. 10 n.os 1, 4-5 (content, references to
DL 172/2006 art. 33.º-F not read); art. 14 n.os 4-5; art. 15 n.os 4-5; art. 16 n.os 1-3 (contents of the licence);
art. 19 n.º 1 b)-f), h)-k) (general duties, no decidable condition); art. 21 n.os 2, 7; art. 22 n.º 1;
art. 25-A n.º 2 (DGEG assessment: input); art. 33 n.º 3 (weighing of cure: judgment).
-/

namespace Law.Acts.Portaria_243_2013.P007

open Law
open Law.Prazos (mesesAntes)

/-! ## Shared helpers -/

/-- Add `k` calendar months, clamping the day to the target month's length. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  let y := t.y + m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Days elapsed from `a` to `b` (0 if `b` is before `a`). -/
def daysBetween (a b : Date) : Nat := b.toDays - a.toDays

/-- A period that may be suspended: request made within `window` days suspends it by the waiting time. -/
def suspendedPeriod (base window : Nat) (requestDay : Option Nat) (suspension : Nat) : Nat :=
  match requestDay with
  | some r => if r ≤ window then base + suspension else base
  | none => base

/-! ## Art. 3 — competence -/

inductive Authority | ministerEnergy | directorGeneralDGEG
  deriving DecidableEq, Repr

inductive Act3
  | productionLicence          -- grant/extinction of the production licence
  | capacityTender             -- n.º 1 b)
  | tariffReduction            -- n.º 1 d)
  | experimentalExploitation   -- n.º 2
  | alterationAuthorisation    -- n.º 2
  | exploitationLicence        -- n.º 2
  | priorCommunication         -- n.º 2
  | coordinatingEntity         -- n.º 3 a)
  deriving DecidableEq, Repr

/-- Source: Portaria 243/2013 [decreto] art. 3 (vigor 2015-05-18). Competent authority: the production licence goes to
the minister above 10 MVA and to the DGEG director-general at or below; the other n.º 2/3 acts always to DGEG. -/
def competentAuthority (act : Act3) (maxInstalledKVA : Nat) : Authority :=
  match act with
  | .productionLicence => if maxInstalledKVA > 10000 then .ministerEnergy else .directorGeneralDGEG
  | .capacityTender | .tariffReduction => .ministerEnergy
  | _ => .directorGeneralDGEG

/-- Source: Portaria 243/2013 [decreto] art. 3 n.º 1 c), n.º 3 b) (vigor 2015-05-18). The State is represented in the
capacity-reservation contract by the minister, or by DGEG where that does not fall to the minister (a fact input). -/
def contractRepresentative (ministerSigns : Bool) : Authority :=
  if ministerSigns then .ministerEnergy else .directorGeneralDGEG

/-- The 10 MVA line leaves no gap: exactly at 10 MVA the licence is DGEG's, just above it the minister's. -/
theorem art3_threshold_edge :
    competentAuthority .productionLicence 10000 = .directorGeneralDGEG ∧
    competentAuthority .productionLicence 10001 = .ministerEnergy := by decide

/-! ## Art. 9 — opinion of the RESP operator -/

/-- Source: Portaria 243/2013 [decreto] art. 9 n.os 1-3 (vigor 2015-05-18). Operator's deadline, in days from the
information request: 30 days, suspended until the last answer when clarifications are asked within 10 days of receipt,
and while the applicant's (at most 5-day) comment is pending. -/
def art9OperatorDeadline (clarificationDay : Option Nat) (clarificationWait applicantCommentDays : Nat) : Nat :=
  suspendedPeriod 30 10 clarificationDay clarificationWait + min applicantCommentDays 5

/-- A clarification asked after day 10 does not suspend the 30 days. -/
theorem art9_late_clarification_no_suspension (r w : Nat) (h : 10 < r) :
    art9OperatorDeadline (some r) w 0 = 30 := by
  have : ¬ r ≤ 10 := by omega
  simp [art9OperatorDeadline, suspendedPeriod, this]

/-! ## Art. 10 — reservation of the reception point and caução -/

/-- Source: Portaria 243/2013 [decreto] art. 10 n.os 2, 8 (vigor 2015-05-18). The applicant must answer requests for
complementary information within at most 15 days. -/
def art10AnswerInTime (daysToAnswer : Nat) : Bool := decide (daysToAnswer ≤ 15)

/-- Source: Portaria 243/2013 [decreto] art. 10 n.º 12 (vigor 2015-05-18). Caução of 5 000 EUR per MW of injection
capacity requested, pro rata (500 cents per kW). -/
def art10Caucao (requestedKW : Nat) : Cents := (requestedKW : Int) * 500

/-- Source: Portaria 243/2013 [decreto] art. 10 n.os 7, 9, 10 (vigor 2015-05-18). Selection of competing requests:
the tender documents' own solution if any; otherwise rank by the DL 172/2006 art. 33.º-K criterion (scores, using the
DGEG internal form when the applicant did not answer in 15 days); if that cannot rank, first request wins.
Returns `true` when request A beats request B. -/
def art10APrevails (tenderSolution : Option Bool) (scoreA scoreB : Option Nat) (filedA filedB : Nat) : Bool :=
  match tenderSolution with
  | some aWins => aWins
  | none =>
    match scoreA, scoreB with
    | some a, some b => if a ≠ b then decide (a > b) else decide (filedA < filedB)
    | _, _ => decide (filedA < filedB)

/-- Source: Portaria 243/2013 [decreto] art. 10 n.os 3, 11, 14 (vigor 2015-05-18), literal reading. The reservation
of a favourable technical information becomes effective once the caução is posted within 30 days of notification.
N.º 14 exempts only from n.º 9, so the caução is always required. -/
def art10ReservationEffectiveLiteral (favourable : Bool) (caucaoPostedDay : Option Nat)
    (_tenderCaucaoCoversDeadline : Bool) : Bool :=
  favourable && match caucaoPostedDay with
    | some d => decide (d ≤ 30)
    | none => false

/-- Source: Portaria 243/2013 [decreto] art. 10 n.os 3, 11, 14 (vigor 2015-05-18), corrected reading (n.º 14 read as
"n.º 11"): a tender bidder whose tender caução covers the licence-request deadline need not post the n.º 11 caução. -/
def art10ReservationEffectiveCorrected (favourable : Bool) (caucaoPostedDay : Option Nat)
    (tenderCaucaoCoversDeadline : Bool) : Bool :=
  favourable && (tenderCaucaoCoversDeadline || match caucaoPostedDay with
    | some d => decide (d ≤ 30)
    | none => false)

/-- Finding: art. 10 n.º 14 cites n.º 9 instead of n.º 11. With the right reference, a tender bidder
with a covering caução need not post the n.º 11 caução; by the letter alone it would have to. -/
theorem art10_n14_crossref_readings_differ :
    art10ReservationEffectiveLiteral true none true = false ∧
    art10ReservationEffectiveCorrected true none true = true := by decide

/-- Source: Portaria 243/2013 [decreto] art. 10 n.º 13 (vigor 2015-05-18). The caução is returned once the licence
request deadline (art. 11, Contrato or adjudication) is met, unless the applicant elects to count it towards the
art. 19 n.º 1 a) caução. -/
inductive Art10CaucaoFate | returned | countedTowardsArt19 | retained
  deriving DecidableEq, Repr

def art10CaucaoFate (deadlineMet electsArt19 : Bool) : Art10CaucaoFate :=
  if !deadlineMet then .retained else if electsArt19 then .countedTowardsArt19 else .returned

/-! ## Art. 11 — period to request the production licence -/

structure Art11Facts where
  /-- n.º 2 a)-e): AIA, AIncA, water-domain title, maritime-space title or public procurement required -/
  specialProcedure : Bool
  /-- n.º 1: initial period (months) fixed by the Contrato or adjudication decision, if any -/
  contractMonths : Option Nat

/-- Source: Portaria 243/2013 [decreto] art. 11 n.os 1-2 (vigor 2015-05-18). Initial period in months from the end of
the caução period: 4, or 24 when a n.º 2 procedure applies, unless the Contrato fixes another. -/
def art11InitialMonths (f : Art11Facts) : Nat :=
  match f.contractMonths with
  | some m => m
  | none => if f.specialProcedure then 24 else 4

/-- Source: Portaria 243/2013 [decreto] art. 11 n.os 3-6 (vigor 2015-05-18). Maximum extension (months): 2 or 12,
granted either for a non-imputable delay (n.º 3) or, failing that, for a tariff discount (final tariff not above the
last published one) and/or financial contribution accepted by the minister (n.os 4-6). -/
def art11ExtensionMonths (f : Art11Facts) (requested : Nat) (nonImputableAccepted : Bool)
    (discountedTariff lastPublishedTariff : Int) (offersDiscount offersContribution ministerAccepts : Bool) : Nat :=
  let cap := if f.specialProcedure then 12 else 2
  let discountOk := !offersDiscount || decide (discountedTariff ≤ lastPublishedTariff)
  let paidRoute := (offersDiscount || offersContribution) && discountOk && ministerAccepts
  if nonImputableAccepted || paidRoute then min requested cap else 0

/-- Source: Portaria 243/2013 [decreto] art. 11 (vigor 2015-05-18). Total months available to request the licence. -/
def art11TotalMonths (f : Art11Facts) (ext : Nat) : Nat := art11InitialMonths f + ext

/-- Without a Contrato period the maximum is 6 months (ordinary) or 36 months (n.º 2 procedures). -/
theorem art11_max_total (f : Art11Facts) (hc : f.contractMonths = none) (req : Nat) (b : Bool) (t p : Int)
    (o1 o2 o3 : Bool) :
    art11TotalMonths f (art11ExtensionMonths f req b t p o1 o2 o3) ≤ (if f.specialProcedure then 36 else 6) := by
  unfold art11TotalMonths art11InitialMonths art11ExtensionMonths
  rw [hc]
  cases f.specialProcedure <;> simp <;> split <;> omega

/-! ## Art. 13 — conformity of the instruction -/

inductive Art13Outcome | rejected | awaitingFee | proceed
  deriving DecidableEq, Repr

/-- Source: Portaria 243/2013 [decreto] art. 13 n.os 1-3 (vigor 1900-01-01). DGEG checks within 20 days; missing
elements must be supplied within 10 days of the request or the request is rejected; then the fee; then éditos and
consultations. -/
def art13Outcome (elementsRequested : Bool) (daysToSupply : Option Nat) (feePaid : Bool) : Art13Outcome :=
  let instructed := !elementsRequested || match daysToSupply with
    | some d => decide (d ≤ 10)
    | none => false
  if !instructed then .rejected else if feePaid then .proceed else .awaitingFee

/-- Source: Portaria 243/2013 [decreto] art. 13 n.º 1 (vigor 1900-01-01). The conformity check is due within 20 days of
the request. -/
def art13CheckInTime (daysAfterRequest : Nat) : Bool := decide (daysAfterRequest ≤ 20)

/-- Source: Portaria 243/2013 [decreto] art. 13 n.º 3 a) (vigor 1900-01-01). National-newspaper éditos at the
applicant's expense only when the project is not subject to AIA or AIncA. -/
def art13NewspaperEditosRequired (subjectToAIA subjectToAIncA : Bool) : Bool := !(subjectToAIA || subjectToAIncA)

/-- Source: Portaria 243/2013 [decreto] art. 13 n.º 5 (vigor 1900-01-01). Suggestions or complaints within 10 days of
the publication or posting through which the interested party learned of the request. -/
def art13ObjectionInTime (daysFromKnownEdito : Nat) : Bool := decide (daysFromKnownEdito ≤ 10)

/-! ## Art. 14 and 15 — consultations and decision -/

/-- Source: Portaria 243/2013 [decreto] art. 14 n.os 1-3 (vigor 2015-05-18). End (days after regular instruction) of
each consultation: operator 20 days; other entities at most 30 days, suspended when they ask for clarifications within
10 days. -/
def art14OperatorEnd (requestDay : Nat) : Nat := requestDay + 20

def art14EntityEnd (requestDay : Nat) (clarificationDay : Option Nat) (wait : Nat) : Nat :=
  requestDay + suspendedPeriod 30 10 clarificationDay wait

/-- Source: Portaria 243/2013 [decreto] art. 15 n.º 1 (vigor 1900-01-01). Decision due 30 days after the last of the
art. 14 n.os 1-2 periods ends (from instruction, day 0, if no consultation). -/
def art15DecisionDeadline (operatorEnd entityEnd : Option Nat) : Nat :=
  max (operatorEnd.getD 0) (entityEnd.getD 0) + 30

inductive Art15Decision | favourable | conditionallyFavourable | refused
  deriving DecidableEq, Repr

/-- Source: Portaria 243/2013 [decreto] art. 15 n.º 2 (vigor 1900-01-01). A favourable or conditionally favourable
final decision means the production licence is granted. -/
def art15LicenceGranted : Art15Decision → Bool
  | .favourable | .conditionallyFavourable => true
  | .refused => false

/-! ## Art. 16 and 20 — start-up period -/

/-- Source: Portaria 243/2013 [decreto] art. 16 n.os 4-5 (vigor 2015-05-18). When the DIA was issued on a study or
draft project, the licence is conditional on a favourable RECAPE opinion and works may start only after the AIA
authority's conformity decision. -/
def art16WorksMayStart (diaOnPreliminaryProject conformityDecisionIssued : Bool) : Bool :=
  !diaOnPreliminaryProject || conformityDecisionIssued

/-- Source: Portaria 243/2013 [decreto] art. 16 n.os 6-7 (vigor 2015-05-18). Days of suspension of the start-up period:
from licence issue to the AIA conformity decision, when required, capped at 5 months. -/
def art16SuspensionDays (required : Bool) (issue decision : Date) : Nat :=
  if required then min (daysBetween issue decision) (daysBetween issue (addMonths issue 5)) else 0

theorem art16_suspension_capped (r : Bool) (i d : Date) :
    art16SuspensionDays r i d ≤ daysBetween i (addMonths i 5) := by
  unfold art16SuspensionDays; split <;> omega

inductive Art20Case | general | publicProcurement | offshore | hydro
  deriving DecidableEq, Repr

/-- Source: Portaria 243/2013 [decreto] art. 20 n.os 1-2 (vigor 2015-05-18). Maximum start-up period in months: 24,
36 (public procurement), 60 (offshore), 72 (hydro); the longest applicable case when several apply. -/
def art20MaxMonths (procurement offshore hydro : Bool) : Nat :=
  max 24 (max (if procurement then 36 else 0) (max (if offshore then 60 else 0) (if hydro then 72 else 0)))

/-- Source: Portaria 243/2013 [decreto] art. 20 n.º 1 (vigor 2015-05-18). The period fixed in the licence must not
exceed the maximum. -/
def art20FixedPeriodValid (fixedMonths : Nat) (procurement offshore hydro : Bool) : Bool :=
  decide (fixedMonths ≤ art20MaxMonths procurement offshore hydro)

/-- Overlap: a hydro plant built by a public-procurement promoter falls under both a) and c). -/
theorem art20_cases_overlap : art20MaxMonths true false true = 72 ∧ art20MaxMonths true false false = 36 := by decide

/-- Source: Portaria 243/2013 [decreto] art. 20 n.os 3-6 (vigor 2015-05-18). Extensions in months: first, up to half
the initial period, if the grounds are not imputable to the holder nor to market evolution; additional (if the first
was refused or insufficient), up to half the initial period, against a discount (final tariff not above the last
published) and/or financial contribution accepted by the minister. -/
def art20Extensions (initial req1 req2 : Nat) (groundsAccepted : Bool) (discountedTariff lastPublished : Int)
    (offersDiscount offersContribution ministerAccepts : Bool) : Nat :=
  let first := if groundsAccepted then min req1 (initial / 2) else 0
  let discountOk := !offersDiscount || decide (discountedTariff ≤ lastPublished)
  let second := if (offersDiscount || offersContribution) && discountOk && ministerAccepts
    then min req2 (initial / 2) else 0
  first + second

theorem art20_max_total_twice_initial (i r1 r2 : Nat) (g : Bool) (t p : Int) (a b c : Bool) :
    i + art20Extensions i r1 r2 g t p a b c ≤ 2 * i := by
  unfold art20Extensions; dsimp only; split <;> split <;> omega

/-- Source: Portaria 243/2013 [decreto] art. 20 n.º 1 and art. 16 n.º 6 (vigor 2015-05-18). Start-up deadline: issue
date plus the fixed period and extensions, plus the art. 16 suspension. -/
def art20Deadline (issue : Date) (months : Nat) (suspensionDays : Nat) : Date :=
  Date.addDays (addMonths issue months) suspensionDays

/-! ## Art. 19 — caução of the licence holder -/

/-- Source: Portaria 243/2013 [decreto] art. 19 n.º 2 (vigor 1900-01-01). Caução: 2 % of the planned investment, not
more than 10 million EUR. -/
def art19Caucao (investment : Int) : Int := min (investment * 2 / 100) 1000000000

/-- The 10 M EUR cap does not bind up to 500 M EUR of investment (amounts in cents). -/
theorem art19_cap_idle_up_to_500M (inv : Int) (h : inv ≤ 50000000000) :
    art19Caucao inv = inv * 2 / 100 := by
  unfold art19Caucao; apply Int.min_eq_left; omega

theorem art19_caucao_monotone (a b : Int) (h : a ≤ b) : art19Caucao a ≤ art19Caucao b := by
  unfold art19Caucao
  have : a * 2 / 100 ≤ b * 2 / 100 := by omega
  simp only [Int.min_def]; split <;> split <;> omega

/-- Source: Portaria 243/2013 [decreto] art. 19 n.º 1 a) (vigor 1900-01-01). The caução is due within 30 days of the
grant of the licence. -/
def art19CaucaoInTime (daysAfterGrant : Nat) : Bool := decide (daysAfterGrant ≤ 30)

/-- Source: Portaria 243/2013 [decreto] art. 19 n.º 1 g) (vigor 1900-01-01). Monthly data for month `m` (1..12) are due
by the end of month `m + 2`; annual data by the end of March of the next year. Returns (year, month) of the due date. -/
def art19MonthlyDataDue (y m : Nat) : Nat × Nat := if m + 2 ≤ 12 then (y, m + 2) else (y + 1, m + 2 - 12)

def art19AnnualDataDue (y : Nat) : Nat × Nat := (y + 1, 3)

/-- Source: Portaria 243/2013 [decreto] art. 19 n.º 3 (vigor 1900-01-01). The caução is forfeited (paid to the RNT
operator for the global-use tariff) when exploitation does not start by the licence deadline or extension; released
when it starts in time. -/
def art19CaucaoForfeited (deadline : Date) (start : Option Date) : Bool :=
  match start with
  | some s => decide (deadline < s)
  | none => true

/-! ## Art. 21 and 22 — exploitation licence and grid connection -/

/-- Source: Portaria 243/2013 [decreto] art. 21 n.os 1, 3 (vigor 1900-01-01). DGEG decides within 20 days of receiving
the inspection report. -/
def art21DecisionInTime (daysAfterReport : Nat) : Bool := decide (daysAfterReport ≤ 20)

/-- Source: Portaria 243/2013 [decreto] art. 21 n.º 4 (vigor 1900-01-01). Refusal (after hearing) only on
nonconformity with the production licence/DIA/RECAPE/DIncA, or with legal and regulatory conditions. -/
def art21MayRefuse (nonconformLicence nonconformRules hearingHeld : Bool) : Bool :=
  hearingHeld && (nonconformLicence || nonconformRules)

/-- Source: Portaria 243/2013 [decreto] art. 21 n.os 5-6 (vigor 1900-01-01). Provisional exploitation for at most 90
days when DGEG has not inspected within 30 days or authorises on minimal conformity. -/
def art21ProvisionalAllowed (daysSinceRequestWithoutInspection : Option Nat) (minimalConformityAuthorised : Bool)
    (provisionalDays : Nat) : Bool :=
  let noInspection := match daysSinceRequestWithoutInspection with
    | some d => decide (d > 30)
    | none => false
  (noInspection || minimalConformityAuthorised) && decide (provisionalDays ≤ 90)

/-- Source: Portaria 243/2013 [decreto] art. 22 n.os 2-3 (vigor 1900-01-01). Injection may start once exploitation may
start (even provisionally); connection procedures must end within 30 days of the later of the notification of the
exploitation licence to the operator and the completion of the connection line. -/
def art22ConnectionDeadline (licenceNotified lineCompleted : Date) : Date :=
  Date.addDays (if licenceNotified ≤ lineCompleted then lineCompleted else licenceNotified) 30

def art22InjectionMayStart (licensed provisionalAllowed : Bool) : Bool := licensed || provisionalAllowed

/-! ## Art. 25 and 25-A — alterations -/

inductive Alteration
  | installedPowerIncrease          -- n.º 1 b)
  | injectionPowerIncrease          -- n.º 1 c)
  | receptionPointChange            -- n.º 1 d), not affecting an installed/under-construction plant's location
  | receptionPointChangeRelocating  -- outside the n.º 1 d) list
  | powerReduction                  -- n.º 5 a)
  | componentReplacement            -- n.º 5 b), without power increase
  | voltageNeutralShortCircuit      -- n.º 7 a)
  | relocationSameZone              -- n.º 7 b)
  deriving DecidableEq, Repr

inductive AlterationRegime | authorisation | priorCommunicationWithDeadline | merePriorCommunication
  | ownDiploma | unlisted
  deriving DecidableEq, Repr

/-- Source: Portaria 243/2013 [decreto] art. 25 n.os 1-5, 7 (vigor 2015-05-18). Regime of each alteration; power
increases of wind plants other than pure uprating follow their own diploma; a power reduction is not a prior
communication when the Contrato provides otherwise. -/
def art25Regime (a : Alteration) (wind upratingOnly contractOtherwise : Bool) : AlterationRegime :=
  match a with
  | .installedPowerIncrease | .injectionPowerIncrease =>
      if wind && !upratingOnly then .ownDiploma else .authorisation
  | .receptionPointChange => .authorisation
  | .receptionPointChangeRelocating => .unlisted
  | .powerReduction => if contractOtherwise then .unlisted else .priorCommunicationWithDeadline
  | .componentReplacement => .priorCommunicationWithDeadline
  | .voltageNeutralShortCircuit | .relocationSameZone => .merePriorCommunication

/-- Source: Portaria 243/2013 [decreto] art. 25 n.º 3 (vigor 2015-05-18). Uprating: rated-power increase by control
parameters, possibly with component changes, never replacing or adding turbines. -/
def art25IsUprating (byControlParameters replacesOrAddsTurbines : Bool) : Bool :=
  byControlParameters && !replacesOrAddsTurbines

/-- Source: Portaria 243/2013 [decreto] art. 25 n.os 6, 8 (vigor 2015-05-18). A prior communication with deadline
takes effect if accompanied by the operator's favourable opinion and DGEG does not object within 20 days. -/
def art25CommunicationEffective (operatorOpinion : Bool) (dgegObjectionDay : Option Nat) (today : Nat) : Bool :=
  operatorOpinion && decide (today > 20) && match dgegObjectionDay with
    | some d => decide (d > 20)
    | none => true

/-- Source: Portaria 243/2013 [decreto] art. 25-A n.os 1, 3 (vigor 2015-05-18). Base tariff for the discount: the
current tariff, or on a change of tariff scheme the lower of origin and destination. -/
def art25ABaseTariff (origin : Int) (destination : Option Int) : Int :=
  match destination with
  | some d => min origin d
  | none => origin

/-- Tariff after a discount of `d` milli-percent, scaled by 100 000 to stay exact. -/
def discountedScaled (base : Int) (d : Rate) : Int := base * (100000 - d)

/-- Source: Portaria 243/2013 [decreto] art. 25-A n.os 1, 3, 5, 6 (vigor 2015-05-18). The authorisation of an art. 25
n.º 1 alteration needs a discount of at least 5 % on the base tariff (resulting tariff below the lower one on a scheme
change), or a financial contribution in its place, accepted by the minister; exempt for reception-point changes due
to planning rules or negative DIA/RECAPE/DIncA. -/
def art25ADiscountConditionMet (exemptReceptionPointChange : Bool) (origin : Int) (destination : Option Int)
    (d : Rate) (offersContribution ministerAccepts : Bool) : Bool :=
  exemptReceptionPointChange ||
    (ministerAccepts &&
      (offersContribution ||
        (decide (d ≥ 5000) &&
          decide (discountedScaled (art25ABaseTariff origin destination) d <
            art25ABaseTariff origin destination * 100000))))

/-- Source: Portaria 243/2013 [decreto] art. 25-A n.º 4 (vigor 2015-05-18). On a scheme change the shorter guarantee
period prevails (and keeps running). -/
def art25AGuaranteeMonths (origin destination : Nat) : Nat := min origin destination

/-- The n.º 3 "below the lower tariff" requirement adds nothing to the 5 % floor for a positive tariff. -/
theorem art25A_n3_implied_by_floor (base : Int) (d : Int) (hb : 0 < base) (hd : 5000 ≤ d) :
    discountedScaled base d < base * 100000 := by
  unfold discountedScaled
  have : 0 < base * d := Int.mul_pos hb (by omega)
  rw [Int.mul_sub]; omega

/-! ## Art. 27 and 28 — power increases -/

inductive Technology | bioWaste | solar | hydroUpTo10MW | other
  deriving DecidableEq, Repr

/-- Source: Portaria 243/2013 [decreto] art. 27 n.º 2 d) and art. 28 n.º 3 (vigor 2015-05-18). Cap (kW) on the
increase by technology: 5 MW bio/waste, 1 MW solar, 2 MW small hydro, despacho value for others. -/
def increaseCapKW (t : Technology) (otherCap : Nat) : Nat :=
  match t with
  | .bioWaste => 5000
  | .solar => 1000
  | .hydroUpTo10MW => 2000
  | .other => otherCap

/-- Source: Portaria 243/2013 [decreto] art. 27 n.os 2-3 and art. 28 n.os 3-4 (vigor 2015-05-18). An increase is within
the caps when the cumulative increases (previous plus requested) do not exceed the technology cap and, for small hydro,
the resulting total does not exceed 10 MW. -/
def increaseWithinCaps (t : Technology) (otherCap baseKW previousKW requestedKW : Nat) : Bool :=
  decide (previousKW + requestedKW ≤ increaseCapKW t otherCap) &&
    (t != .hydroUpTo10MW || decide (baseKW + requestedKW ≤ 10000))

/-- Source: Portaria 243/2013 [decreto] art. 27 n.º 2 and art. 28 n.º 2 (vigor 2015-05-18). Authorisation of a power
increase: DGEG judges it justified and beneficial, the art. 25-A discount condition is met, reception capacity exists
(art. 27 only when injection also rises), and the caps hold. -/
def powerIncreaseAuthorisable (injectionRises capacityAvailable beneficial discountOk withinCaps : Bool) : Bool :=
  beneficial && discountOk && withinCaps && (!injectionRises || capacityAvailable)

/-- A small hydro plant at 9 MW can add at most 1 MW, not 2. -/
theorem art27_hydro_threshold_binds :
    increaseWithinCaps .hydroUpTo10MW 0 9000 0 1000 = true ∧
    increaseWithinCaps .hydroUpTo10MW 0 9000 0 1001 = false := by decide

/-- Splitting requests does not help: cumulative increases beyond the cap are always refused. -/
theorem increase_split_no_gain (t : Technology) (oc b p r : Nat) (h : increaseCapKW t oc < p + r) :
    increaseWithinCaps t oc b p r = false := by
  have : ¬ p + r ≤ increaseCapKW t oc := by omega
  simp [increaseWithinCaps, this]

/-! ## Art. 32 — caducity -/

inductive Art32Ground
  | noLicenceRequest  -- a)
  | noCaucao          -- b)
  | noRecape          -- c)
  | worksLate         -- d)
  | titleExtinct      -- e)
  | ceased            -- f)
  | renounced         -- g)
  | irregularTransfer -- h)
  | dissolution       -- i)
  deriving DecidableEq, Repr

/-- Source: Portaria 243/2013 [decreto] art. 32 n.º 1 g) (vigor 2015-05-18); DL 47344/1966 [anexo]
art. 279 c) (vigor 1900-01-01), counted back. The renunciation takes effect only with written notice
at least six months before the intended date, unless the licensing entity consents to another. -/
def art32RenunciationValid (noticeDate effectDate : Date) (entityConsents : Bool) : Bool :=
  entityConsents || decide (noticeDate ≤ mesesAntes effectDate 6)

/-- Notice on 31 August for 28 February: the last day was 28 August. -/
example : art32RenunciationValid ⟨2025, 8, 31⟩ ⟨2026, 2, 28⟩ false = false := by decide

/-- Source: Portaria 243/2013 [decreto] art. 32 n.º 3 (vigor 2015-05-18). Caducity under a)-e) or g) forfeits the
caução, except under d) if already returned (art. 19 n.º 3) and under g) if, the operator heard, there is no prejudice
to the SEN. -/
def art32CaucaoForfeited (g : Art32Ground) (alreadyReturned noPrejudiceSEN : Bool) : Bool :=
  match g with
  | .noLicenceRequest | .noCaucao | .noRecape | .titleExtinct => true
  | .worksLate => !alreadyReturned
  | .renounced => !noPrejudiceSEN
  | _ => false

/-- The d) exception is unreachable: the art. 19 caução is returned only when exploitation starts by the deadline,
which needs the works finished by then, so works late means it was not returned. -/
theorem art32_d_exception_unreachable (deadline worksDone : Date) (start : Option Date)
    (hLate : deadline < worksDone)
    (hStartAfterWorks : ∀ s, start = some s → worksDone ≤ s) :
    art32CaucaoForfeited .worksLate (!art19CaucaoForfeited deadline start) false = true := by
  cases hs : start with
  | none => simp [art32CaucaoForfeited, art19CaucaoForfeited]
  | some s =>
    have h2 := hStartAfterWorks s hs
    have : deadline < s := by
      show deadline.key < s.key
      have h1 : deadline.key < worksDone.key := hLate
      have h2' : worksDone.key ≤ s.key := h2
      omega
    simp [art32CaucaoForfeited, art19CaucaoForfeited, this]

/-! ## Art. 33 — revocation -/

structure Art33Facts where
  breachOfDuties : Bool            -- a)
  ignoresInspectionOrders : Bool   -- b)
  insuranceNotUpdated : Bool       -- c)
  repeatedReportingFailure : Bool  -- d)
  /-- e): months abandoned or interrupted in the year (continuous or interpolated) -/
  interruptionMonthsInYear : Nat
  interruptionTechnical : Bool
  unauthorisedAlteration : Bool    -- f)

/-- Source: Portaria 243/2013 [decreto] art. 33 n.º 1 (vigor 1900-01-01). Grounds for revoking the production licence;
e) needs at least six months of interruption in a year without technical reasons. -/
def art33RevocationGround (f : Art33Facts) : Bool :=
  f.breachOfDuties || f.ignoresInspectionOrders || f.insuranceNotUpdated || f.repeatedReportingFailure ||
    (decide (f.interruptionMonthsInYear ≥ 6) && !f.interruptionTechnical) || f.unauthorisedAlteration

/-- Source: Portaria 243/2013 [decreto] art. 33 n.º 2 (vigor 1900-01-01). Revocation only after notice of the breach and
a written-answer period of at least 10 days. -/
def art33MayRevoke (f : Art33Facts) (notified : Bool) (answerPeriodDays : Nat) : Bool :=
  art33RevocationGround f && notified && decide (answerPeriodDays ≥ 10)

end Law.Acts.Portaria_243_2013.P007
