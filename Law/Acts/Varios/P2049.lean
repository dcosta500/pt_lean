import Law.Common
import Law.Majorias.Votes

/-!
# Varios batch 2049 — regional (Azores/Madeira) and assorted national provisions

## Articles formalized (text read from `data/dre.sqlite3`)
* `DLR 20/2021/A [corpo] art. 8` — cessation of the Provedor's mandate (a)–e)), with the
  two-thirds dismissal majority under two readings of its base (`provedorCeases`).
* `DLR 6/2022/M [corpo] art. 8` — 10/10/20/60 % split of coimas (first sale of fresh fish, RAM).
* `DLR 12/2022/M [corpo] art. 5, 7, 11, 15, 17` — gym technical directors (DT/TEF): analysis,
  correction and issuance deadlines; cancellation and replacement of the DT; 15 working days to
  send autos to ARAE; 60/40 coima split; transitional routes for holders under DLR 12/96/M and
  Lei 39/2012, incl. the 90-day window for the provisional TEF title.
* `DLR 18/2022/M [corpo] art. 2, 2-A` — PRR support: formalisation by protocol/contract, 20/8-year
  lock on the financed purpose; extension of financing contracts to 2026-06-30.
* `DL 192/1983 [corpo] art. 1` — EPS art. 30 n.ºs 8–11: provisional survivor pension (half the
  retirement pension, 60 days), 15-day biographical note, 60 days from coexistence, 10 % cap on
  monthly recovery of overpayments.
* `DL 6/1984 [corpo] art. 2` — maximum loan terms 3 / 5 / 15 years; capitalisation of deferred
  interest.
* `DL 238/1986 [corpo] art. 6` — entry into force 1986-11-01; 18-month exemption from art. 2.
* `DL 30/1988 [decreto] art. 2, 3` — substitute issuance of certificates after 30 days' delay or
  refusal; 20 days for the opinion of the original entity.
* `DL 64/1993 [corpo] art. 2, 6` — concept of posting (≤ 12 months expected), maximum duration
  12 + 12 months, special authorisation beyond 24 months.
* `DL 324/1994 [anexo] Bases XIII, XV, XVII` — concession term ≤ 75 years incl. extensions,
  reversion and the last-10-years indemnity exception, resgate after half the term with ≥ 1 year
  notice.
* `DL 212/1994 [corpo] art. 7` — Zona Franca da Madeira registry acts: JORAM only, 5 days.
* `DL 282/1995 [corpo] art. 1` — medicines marketing tax 0,4 % of sales at reference price.

## Triaged
`DL 78/1975 art. 3` (open-textured), `DL 30/1988 art. 7` (spent review duty), `DL 64/1993
art. 12` (regulation by portaria).

## Modelling choices
* Deadlines are encoded on the elapsed count of days of the kind the text names (dias úteis,
  dias seguidos, dias, meses, anos) supplied as input; the business-day calendar is not computed.
* Rates in milli-percent (`Law.Common`); split amounts are exact (`scaled`), no rounding (the
  texts give none).
* DLR 12/2022/M entered into force on 2022-05-31: art. 22 "no dia seguinte ao da sua
  publicação", publication 2022-05-30 (DB header).
* DLR 20/2021/A art. 8 b) "maioria qualificada de dois terços" does not say of whom: both
  readings (present / in office) are given, reusing `Law.Majorias.Votes`.
* DLR 18/2022/M art. 2-A n.º 3 "até às datas nelas estabelecidas": "nelas" (feminine) is read as
  the new EU-determined alterations; the date is an input.

## Theorems
* `dismissal_inOffice_imp_present`, `dismissal_readings_differ`.
* `coimaSplit6_total`, `coimaSplit12_total`: each split exhausts the coima exactly.
* `art5_analysis_readings`: art. 5 n.º 3 "prorrogado até ao máximo de 60 dias seguidos" read as a
  total ceiling vs an additional period; the second is strictly wider.
* `art7_max_gap`: on-time cancellation + replacement leaves at most 8 working days.
* `art17_level6_literal`: read literally ("nível 5"), a Lei 39/2012 holder with level 6 fails
  n.º 2 and falls to the provisional route of n.º 3; under the "at least" reading he does not.
* `disaffect_cliff`: works need 12 more years than other financed items.
* `signed_on_cutoff_uncovered`: a contract signed on 2025-12-31 itself is outside art. 2-A n.º 1
  ("antes de") and amendments signed that day are outside n.º 2 ("após").
* `recovery_lower_bound`: with the 10 % cap, recovering a debt D from a pension P takes at least
  10·D/P months; `n9_payment_bound`.
* `concession_total_le_75`, `resgate_readings_differ` (half-term at notice vs at resgate).
* `art2_applies_after_transition`.

## Notes (not findings)
* DLR 6/2022/M art. 8 and DLR 12/2022/M art. 15 split differently, but their scopes differ
  (DLR 6/2022/M art. 1: first sale of fresh fish) — no conflict.
* EPS art. 30 n.º 8 sets 60 days from death, not from the request; a request filed after day 60
  makes the deadline unmeetable (`n8_deadline_before_request`). A drafting gap with no rule removed.
* DLR 12/2022/M art. 17 n.º 3: "válido por um ano e prorrogável no máximo até três anos" read as a
  total of 3 years. Art. 17 n.º 1 does not cover DLR 12/96/M holders who are not licensed in the
  named areas.
* DLR 18/2022/M art. 2-A: the one-day gap at 2025-12-31 is a drafting slip with no visible effect.
* DL 64/1993: a posting expected to last 13–24 months is temporary only by reasoned recognition
  (art. 2 n.º 3), while art. 6 n.º 1 extends a 12-month posting to 24 — consistent (extension vs
  initial qualification).

## Findings
None.
-/

namespace Law.Acts.Varios.P2049

open Law
open Law.Majorias.Votes

/-! ## DLR 20/2021/A art. 8 -/

/-- Base of the "maioria qualificada de dois terços" (the text does not say). -/
inductive MajorityBase | present | inOffice
  deriving DecidableEq, Repr

/-- Source: DLR 20/2021/A [corpo] art. 8 n.º 1 b) (vigor 1900-01-01). Two-thirds majority in
plenary: `E` members in office, `p` present, `f` in favour. -/
def dismissalMajority (b : MajorityBase) (E p f : Nat) : Prop :=
  match b with
  | .present => twoThirdsPresent p f
  | .inOffice => twoThirdsEff E f

structure ProvedorFacts where
  death : Bool
  permanentPhysicalIncapacity : Bool
  /-- destituição fundamentada voted in plenary session -/
  dismissalReasoned : Bool
  plenarySession : Bool
  inOffice : Nat
  present : Nat
  votesFor : Nat
  /-- renúncia by letter addressed to the President of the Assembly -/
  resignationLetterToPresident : Bool
  lostEligibility : Bool
  supervenientIncompatibility : Bool
  /-- end of the legislature (art. 7) -/
  termEnded : Bool

/-- Source: DLR 20/2021/A [corpo] art. 8 n.º 1 a)–e) (vigor 1900-01-01). The mandate ceases. -/
def provedorCeases (b : MajorityBase) (x : ProvedorFacts) : Prop :=
  x.death = true ∨ x.permanentPhysicalIncapacity = true ∨
  (x.dismissalReasoned = true ∧ x.plenarySession = true ∧
    dismissalMajority b x.inOffice x.present x.votesFor) ∨
  x.resignationLetterToPresident = true ∨
  x.lostEligibility = true ∨ x.supervenientIncompatibility = true ∨
  x.termEnded = true

theorem dismissal_inOffice_imp_present (E p f : Nat) (h : p ≤ E) :
    dismissalMajority .inOffice E p f → dismissalMajority .present E p f := by
  simp only [dismissalMajority, twoThirdsEff, twoThirdsPresent]; omega

/-- 20 of 30 present out of 57 in office: two thirds of those present, not of those in office. -/
theorem dismissal_readings_differ :
    dismissalMajority .present 57 30 20 ∧ ¬ dismissalMajority .inOffice 57 30 20 := by
  simp only [dismissalMajority, twoThirdsEff, twoThirdsPresent]; omega

/-! ## DLR 6/2022/M art. 8 -/

/-- Source: DLR 6/2022/M [corpo] art. 8 a)–d) (vigor 1900-01-01). Shares (milli-percent) of the
coima: autuante 10 %, instrutora 10 %, decisora 20 %, RAM 60 %. -/
def coimaShares6 : List Rate := [10000, 10000, 20000, 60000]

theorem coimaSplit6_total (x : Cents) :
    (coimaShares6.map (scaled x)).foldl (· + ·) 0 = scaled x 100000 := by
  simp [coimaShares6, scaled, List.foldl]; omega

/-! ## DLR 12/2022/M -/

/-- Source: DLR 12/2022/M [corpo] art. 5 n.º 1 (vigor 1900-01-01). The decision (conformity or
corrections) is communicated within 10 working days of receipt. -/
def analysisBaseOnTime (workingDaysSinceReceipt : Nat) : Prop := workingDaysSinceReceipt ≤ 10

/-- Reading of art. 5 n.º 3 "prorrogado até ao máximo de 60 dias seguidos". -/
inductive ExtReading | totalCeiling | additional
  deriving DecidableEq, Repr

/-- Source: DLR 12/2022/M [corpo] art. 5 n.ºs 1 e 3 (vigor 1900-01-01). Analysis on time: within
10 working days, or, if extended with due justification, within 60 consecutive days — as a total
ceiling from receipt, or added to the calendar span `baseSpan` of the 10 working days. -/
def analysisOnTime (r : ExtReading) (justifiedExtension : Bool)
    (workingDays calendarDays baseSpan : Nat) : Prop :=
  analysisBaseOnTime workingDays ∨
  (justifiedExtension = true ∧
    match r with
    | .totalCeiling => calendarDays ≤ 60
    | .additional => calendarDays ≤ baseSpan + 60)

theorem art5_analysis_readings (w c s : Nat) :
    (analysisOnTime .totalCeiling true w c s → analysisOnTime .additional true w c s) ∧
    (analysisOnTime .additional true 20 70 14 ∧ ¬ analysisOnTime .totalCeiling true 20 70 14) := by
  refine ⟨?_, ?_⟩
  · intro h
    rcases h with h | ⟨h1, h2⟩
    · exact Or.inl h
    · exact Or.inr ⟨h1, show c ≤ s + 60 by have : c ≤ 60 := h2; omega⟩
  · refine ⟨Or.inr ⟨rfl, show 70 ≤ 14 + 60 by omega⟩, ?_⟩
    rintro (h | ⟨_, h⟩)
    · exact absurd (show 20 ≤ 10 from h) (by omega)
    · exact absurd (show 70 ≤ 60 from h) (by omega)

/-- Source: DLR 12/2022/M [corpo] art. 5 n.º 2 (vigor 1900-01-01). The candidacy is rejected if
deficiencies are not cured within 10 working days of the invitation. -/
def correctionRejected (cured : Bool) (workingDaysSinceInvitation : Nat) : Prop :=
  cured = false ∨ workingDaysSinceInvitation > 10

/-- Source: DLR 12/2022/M [corpo] art. 5 n.º 4 (vigor 1900-01-01). Titles issued within 30
working days counted from the end of the periods of n.ºs 1–3 (not from the decision). -/
def issuanceOnTime (workingDaysAfterEndOfPeriods : Nat) : Prop :=
  workingDaysAfterEndOfPeriods ≤ 30

/-- Source: DLR 12/2022/M [corpo] art. 7 n.º 1 (vigor 1900-01-01). The gym or the DT asks for
cancellation within 3 working days of the DT ceasing functions. -/
def cancellationOnTime (workingDaysSinceCessation : Nat) : Prop := workingDaysSinceCessation ≤ 3

/-- Source: DLR 12/2022/M [corpo] art. 7 n.º 2 (vigor 1900-01-01). The gym replaces the DT and
files a new candidacy within 5 working days of the cancellation. -/
def replacementOnTime (workingDaysSinceCancellation : Nat) : Prop :=
  workingDaysSinceCancellation ≤ 5

theorem art7_max_gap (a b : Nat) (ha : cancellationOnTime a) (hb : replacementOnTime b) :
    a + b ≤ 8 := by
  simp only [cancellationOnTime, replacementOnTime] at *; omega

/-- Source: DLR 12/2022/M [corpo] art. 11 (vigor 1900-01-01). Autos de notícia sent to ARAE
within 15 working days. -/
def autoSentOnTime (workingDays : Nat) : Prop := workingDays ≤ 15

/-- Source: DLR 12/2022/M [corpo] art. 15 a)–b) (vigor 1900-01-01). Coima proceeds: 60 % to the
Governo Regional, 40 % to ARAE. -/
def coimaShares12 : List Rate := [60000, 40000]

theorem coimaSplit12_total (x : Cents) :
    (coimaShares12.map (scaled x)).foldl (· + ·) 0 = scaled x 100000 := by
  simp [coimaShares12, scaled, List.foldl]; omega

/-- Source: DLR 12/2022/M [corpo] art. 22 (vigor 1900-01-01). Entry into force "no dia seguinte
ao da sua publicação" (published 2022-05-30, DR n.º 104/2022). -/
def dlr12EntryIntoForce : Date := ⟨2022, 5, 31⟩

inductive PriorRegime | dlr12_96 | lei39_2012
  deriving DecidableEq, Repr

structure TechHolder where
  regime : PriorRegime
  registrationValid : Bool
  licensedSportArea : Bool
  qnqLevel : Nat
  eqfLevel : Nat
  cnqHoursMet : Bool

inductive Route | dtOrTef | tef | provisionalTef | uncovered
  deriving DecidableEq, Repr

/-- Reading of "nível 5" in art. 17 n.º 2 a)–b). -/
inductive LevelReading | exact | atLeast
  deriving DecidableEq, Repr

def levelOk : LevelReading → Nat → Bool
  | .exact, n => n == 5
  | .atLeast, n => 5 ≤ n

/-- Source: DLR 12/2022/M [corpo] art. 17 n.ºs 1–3 (vigor 2022-05-31). Route to the professional
title at the end of a valid prior registration. -/
def art17Route (lr : LevelReading) (h : TechHolder) : Route :=
  if h.registrationValid = false then .uncovered else
  match h.regime with
  | .dlr12_96 => if h.licensedSportArea then .dtOrTef else .uncovered
  | .lei39_2012 =>
      if levelOk lr h.qnqLevel && levelOk lr h.eqfLevel && h.cnqHoursMet then .tef
      else .provisionalTef

/-- Source: DLR 12/2022/M [corpo] art. 17 n.º 3 (vigor 2022-05-31). The provisional title must be
requested within 90 days of entry into force (`daysSinceEntry` counted from 2022-05-31). -/
def provisionalRequestOnTime (daysSinceEntry : Nat) : Prop := daysSinceEntry ≤ 90

/-- Source: DLR 12/2022/M [corpo] art. 17 n.º 3 (vigor 2022-05-31). Provisional title valid one
year, extendable to at most three years in total, only with proof of attending training. -/
def provisionalValidityOk (totalMonths : Nat) (trainingAttended : Bool) : Prop :=
  totalMonths ≤ 12 ∨ (trainingAttended = true ∧ totalMonths ≤ 36)

theorem art17_level6_literal :
    let h : TechHolder := ⟨.lei39_2012, true, true, 6, 6, true⟩
    art17Route .exact h = .provisionalTef ∧ art17Route .atLeast h = .tef := by decide

/-! ## DLR 18/2022/M art. 2 and 2-A -/

inductive Executor | publicBody | privateBody
  deriving DecidableEq, Repr

inductive Instrument | protocol | contractAfterSelection
  deriving DecidableEq, Repr

/-- Source: DLR 18/2022/M [corpo] art. 2 n.º 3 a)–b) (vigor 1900-01-01). Public bodies: protocol;
private bodies: contract after the candidacy selection procedure. -/
def instrument : Executor → Instrument
  | .publicBody => .protocol
  | .privateBody => .contractAfterSelection

/-- Source: DLR 18/2022/M [corpo] art. 2 n.º 8 a)–b) (vigor 1900-01-01). Years before the financed
item may be taken from its purpose: 20 for new build, extension or remodelling of infrastructure,
8 otherwise. -/
def lockYears (works : Bool) : Nat := if works then 20 else 8

def mayDisaffect (works : Bool) (yearsSinceAvailable : Nat) : Prop :=
  lockYears works ≤ yearsSinceAvailable

theorem disaffect_cliff (y : Nat) :
    (mayDisaffect false y ∧ ¬ mayDisaffect true y) ↔ 8 ≤ y ∧ y < 20 := by
  simp [mayDisaffect, lockYears]

/-- Source: DLR 18/2022/M [corpo] art. 2-A n.º 1 (vigor 2026-06-19). Cut-off date. -/
def cutoff : Date := ⟨2025, 12, 31⟩

structure FinContract where
  signed : Date
  revokedByAgreement : Bool
  /-- a new EU-determined execution date (n.º 3), if any -/
  euDate : Option Date

/-- Source: DLR 18/2022/M [corpo] art. 2-A n.ºs 1, 3, 4 (vigor 2026-06-19). Date until which a
financing contract stays in force under the article; `none` when the article does not apply. -/
def extendedUntil (c : FinContract) : Option Date :=
  if c.revokedByAgreement then none
  else if c.signed < cutoff then some (c.euDate.getD ⟨2026, 6, 30⟩)
  else none

/-- Source: DLR 18/2022/M [corpo] art. 2-A n.º 2 (vigor 2026-06-19). Amendments signed after the
cut-off take effect on signature; `none` when n.º 2 is silent. -/
def amendmentInForce (signedOn : Date) : Option Date :=
  if cutoff < signedOn then some signedOn else none

theorem signed_on_cutoff_uncovered :
    extendedUntil ⟨cutoff, false, none⟩ = none ∧ amendmentInForce cutoff = none := by decide

/-! ## DL 192/1983 art. 1 (EPS art. 30 n.ºs 8–11) -/

/-- Source: DL 192/1983 [corpo] art. 1 n.º 8 (vigor 1983-05-22). On death of a pensioner, the
provisional survivor pension is half the retirement pension: in units of 10⁻⁵ cent. -/
def provisionalRetiree (retirementPension : Cents) : Int := scaled retirementPension 50000

/-- Source: DL 192/1983 [corpo] art. 1 n.º 8 (vigor 1983-05-22). Paid within 60 days of the
death, to the requester with certificate of herdeiro hábil. -/
def n8PaidOnTime (certificate : Bool) (daysSinceDeath : Nat) : Prop :=
  certificate = true ∧ daysSinceDeath ≤ 60

theorem n8_deadline_before_request (reqDay : Nat) (h : reqDay > 60) (payDay : Nat)
    (hp : reqDay ≤ payDay) : ¬ n8PaidOnTime true payDay := by
  simp only [n8PaidOnTime]; omega

/-- Source: DL 192/1983 [corpo] art. 1 n.º 9 (vigor 1983-05-22). Active subscriber: the services
send the biographical note within 15 days of death; payment within 60 days of the day request and
note are both at the Montepio. Days counted from death. -/
def n9NoteOnTime (noteDay : Nat) : Prop := noteDay ≤ 15

def n9PaymentDeadline (requestDay noteDay : Nat) : Nat := max requestDay noteDay + 60

theorem n9_payment_bound (r n : Nat) (h : n9NoteOnTime n) :
    n9PaymentDeadline r n ≤ max r 15 + 60 := by
  simp only [n9NoteOnTime, n9PaymentDeadline] at *; omega

/-- Source: DL 192/1983 [corpo] art. 1 n.º 11 (vigor 1983-05-22). A monthly deduction for an
overpayment may not exceed 10 % of the pension. -/
def deductionOk (pension d : Cents) : Prop := 0 ≤ d ∧ 10 * d ≤ pension

theorem recovery_lower_bound (pension : Cents) :
    ∀ ds : List Cents, (∀ d ∈ ds, deductionOk pension d) →
      10 * ds.foldr (· + ·) 0 ≤ ds.length * pension := by
  intro ds
  induction ds with
  | nil => intro _; simp
  | cons d ds ih =>
    intro h
    have hd := h d (by simp)
    have := ih (fun x hx => h x (by simp [hx]))
    simp only [deductionOk, List.foldr, List.length_cons, Cents] at *
    rw [Int.natCast_add, Int.add_mul]
    omega

/-! ## DL 6/1984 art. 2 -/

inductive LoanPurpose
  | landImmediateResidentialSinglePayment  -- n.º 1
  | municipalAcquisitionInfraImmediate     -- n.º 2
  | urbanReserve                           -- n.º 3 a)
  | surfaceRightPeriodic                   -- n.º 3 b)
  | infraSurfaceRightPeriodic              -- n.º 3 c)
  | infraClandestineAreas                  -- n.º 3 d)
  deriving DecidableEq, Repr

/-- Source: DL 6/1984 [corpo] art. 2 n.ºs 1–3 (vigor 1988-04-04). Maximum loan term in years. -/
def maxLoanYears : LoanPurpose → Nat
  | .landImmediateResidentialSinglePayment => 3
  | .municipalAcquisitionInfraImmediate => 5
  | _ => 15

/-- Source: DL 6/1984 [corpo] art. 2 n.º 4 (vigor 1988-04-04). Deferred interest due is
capitalised immediately. -/
def capitalise (principal deferredInterest : Cents) : Cents := principal + deferredInterest

/-! ## DL 238/1986 art. 6 -/

/-- Source: DL 238/1986 [corpo] art. 6 n.º 1 (vigor 1900-01-01). Entry into force. -/
def dl238Entry : Date := ⟨1986, 11, 1⟩

/-- Source: DL 238/1986 [corpo] art. 6 n.º 2 (vigor 1900-01-01). Last day of the 18 months after
publication (1986-08-19, DR n.º 189/1986), corresponding-day count. -/
def dl238TransitionEnd : Date := ⟨1988, 2, 19⟩

/-- Source: DL 238/1986 [corpo] art. 6 n.ºs 1–2 (vigor 1900-01-01). Art. 2 applies to a written
information on date `t`; products/services existing on the market at publication are exempt
during the 18 months. -/
def art2Applies (existedAtPublication : Bool) (t : Date) : Bool :=
  decide (dl238Entry ≤ t) && (!existedAtPublication || decide (dl238TransitionEnd < t))

theorem art2_applies_after_transition (e : Bool) (t : Date) (h : dl238TransitionEnd < t) :
    art2Applies e t = true := by
  have h1 : dl238Entry ≤ t := by
    show dl238Entry.key ≤ t.key
    have : dl238TransitionEnd.key < t.key := h
    simp [dl238Entry, dl238TransitionEnd, Date.key] at *; omega
  simp [art2Applies, h1, h]

/-! ## DL 30/1988 art. 2–3 -/

inductive Activity | industrial | commercial | agricultural
  deriving DecidableEq, Repr
inductive Place | mainland | azores | madeira
  deriving DecidableEq, Repr
inductive Issuer | ministerEconomy | ministerAgriculture | regionalGovernmentServices
  deriving DecidableEq, Repr

/-- Source: DL 30/1988 [decreto] art. 2 n.º 3 (vigor 2011-12-01). Demora: certificate not
delivered within 30 days of the request. -/
def delay (delivered : Bool) (daysSinceRequest : Nat) : Prop :=
  delivered = false ∧ daysSinceRequest > 30

/-- Source: DL 30/1988 [decreto] art. 2 n.ºs 1–2 (vigor 2011-12-01). Substitute issuer. -/
def substituteIssuer : Place → Activity → Issuer
  | .mainland, .agricultural => .ministerAgriculture
  | .mainland, _ => .ministerEconomy
  | _, _ => .regionalGovernmentServices

/-- Source: DL 30/1988 [decreto] art. 2 n.º 1 (vigor 2011-12-01). The substitute may issue on
delay or refusal, "quando tal se justifique" (judgment input). -/
def substituteMayIssue (delivered refused justified : Bool) (days : Nat) : Prop :=
  (delay delivered days ∨ refused = true) ∧ justified = true

/-- Source: DL 30/1988 [decreto] art. 3 (vigor 2011-12-01). The original entity is heard and
should give its opinion within 20 days. -/
def opinionOnTime (daysSinceConsultation : Nat) : Prop := daysSinceConsultation ≤ 20

/-! ## DL 64/1993 art. 2 and 6 -/

/-- Source: DL 64/1993 [corpo] art. 2 n.ºs 1–4 (vigor 1900-01-01). Posting: sent abroad by the
employer for temporary activity (expected ≤ 12 months, or recognised on reasoned grounds), not
replacing a worker who exhausted the posting period. -/
def isPosting (sentByEmployer : Bool) (expectedMonths : Nat) (reasonedRecognition : Bool)
    (replacesExhausted : Bool) : Prop :=
  sentByEmployer = true ∧ (expectedMonths ≤ 12 ∨ reasonedRecognition = true) ∧
  replacesExhausted = false

/-- Source: DL 64/1993 [corpo] art. 6 n.ºs 1–2 (vigor 1993-06-30). Months covered without national
social security: 12, +12 on the employer's request, beyond 24 only under special authorisation
(renewable yearly; `authorisedYears` granted). -/
def exemptMonthsCap (extensionRequested : Bool) (authorisedYears : Nat) : Nat :=
  if extensionRequested then 24 + 12 * authorisedYears else 12

theorem posting_13_24_needs_recognition (m : Nat) (h : 12 < m) :
    isPosting true m false false → False := by
  simp [isPosting]; omega

/-! ## DL 324/1994 Bases XIII, XV, XVII -/

/-- Source: DL 324/1994 [anexo] art. Base XIII n.ºs 1–3 (vigor 2024-11-30). Initial term plus
extensions may not exceed 75 years (in months). -/
def concessionTermOk (initialMonths extensionMonths : Nat) : Prop :=
  initialMonths ≤ 75 * 12 ∧ initialMonths + extensionMonths ≤ 75 * 12

theorem concession_total_le_75 (i e : Nat) (h : concessionTermOk i e) : i + e ≤ 900 := by
  simp only [concessionTermOk] at h; omega

/-- Source: DL 324/1994 [anexo] art. Base XV n.ºs 1–2 (vigor 1900-01-01). At the end of the
term goods revert free; an investment in replacement/upgrade equipment is indemnified (at net
book value) only if made in the last 10 years with express approval and an indemnity commitment.
`investMonth` and `termMonths` counted from the start. -/
def reversionIndemnified (termMonths investMonth : Nat) (approved committed : Bool) : Prop :=
  termMonths ≤ investMonth + 120 ∧ investMonth ≤ termMonths ∧ approved = true ∧ committed = true

/-- When the half-term condition of Base XVII n.º 1 must hold. -/
inductive ResgateReading | atNotice | atResgate
  deriving DecidableEq, Repr

/-- Source: DL 324/1994 [anexo] art. Base XVII n.º 1 (vigor 1900-01-01). Resgate for public
interest after half the term, with written notice at least one year (12 months) before. -/
def resgateOk (r : ResgateReading) (publicInterest : Bool) (termMonths noticeMonth resgateMonth : Nat) :
    Prop :=
  publicInterest = true ∧ noticeMonth + 12 ≤ resgateMonth ∧
  match r with
  | .atNotice => termMonths ≤ 2 * noticeMonth
  | .atResgate => termMonths ≤ 2 * resgateMonth

theorem resgate_readings_differ :
    resgateOk .atResgate true 900 440 452 ∧ ¬ resgateOk .atNotice true 900 440 452 := by
  refine ⟨⟨rfl, by omega, show 900 ≤ 2 * 452 by omega⟩, ?_⟩
  rintro ⟨_, _, h⟩
  exact absurd (show 900 ≤ 2 * 440 from h) (by omega)

theorem resgate_atNotice_imp_atResgate (t n m : Nat) :
    resgateOk .atNotice true t n m → resgateOk .atResgate true t n m := by
  intro ⟨h1, h2, h3⟩
  exact ⟨h1, h2, show t ≤ 2 * m by have : t ≤ 2 * n := h3; omega⟩

/-! ## DL 212/1994 art. 7 -/

/-- Source: DL 212/1994 [corpo] art. 7 n.ºs 1–2 (vigor 1900-01-01). Zona Franca registry acts are
published only in JORAM 4.ª série; the extract is sent ex officio within 5 days. -/
def zfmPublicationOk (onlyJoram4 : Bool) (daysToSendExtract : Nat) : Prop :=
  onlyJoram4 = true ∧ daysToSendExtract ≤ 5

/-! ## DL 282/1995 art. 1 -/

/-- Source: DL 282/1995 [corpo] art. 1 n.ºs 1, 3, 4 (vigor 2015-01-01). Marketing tax on the first
onerous sale in national territory: 0,4 % of sales volume at the reference retail price (max
margins applied), in units of 10⁻⁵ cent; zero if the sale is not a first onerous sale. -/
def marketingTax (firstOnerousSaleInPT : Bool) (units : Nat) (refPrice : Cents) : Int :=
  if firstOnerousSaleInPT then scaled ((units : Int) * refPrice) 400 else 0

theorem marketingTax_mono (u v : Nat) (p : Cents) (hp : 0 ≤ p) (h : u ≤ v) :
    marketingTax true u p ≤ marketingTax true v p := by
  simp only [marketingTax, if_true, scaled]
  have : (u : Int) * p ≤ (v : Int) * p := Int.mul_le_mul_of_nonneg_right (by omega) hp
  omega

end Law.Acts.Varios.P2049
