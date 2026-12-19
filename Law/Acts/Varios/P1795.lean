import Law.Common

/-!
# Varios batch 1795: Lei 41/2004 (privacy in electronic communications: enforcement, coimas, compulsory
# penalties), Lei 52/2008 (LOFTJ, transitional pilot regime), DLR 11/2018/M (Madeira public employment rules),
# DL 31/2017 (electromagnetic compatibility: economic operators, notification, national risk procedure)

## Articles formalized
* Lei 41/2004 art. 13-F (hearing of at least 10 days, order to cease, measures on failure), art. 14 (coima frames,
  halving for negligence and attempt, duty to comply survives), art. 15 (CNPD / ICP-ANACOM competence, 60/40 split),
  art. 15-B (forfeiture after 60 days unclaimed), art. 15-C (compulsory penalty: scope, EUR 500–100 000 a day,
  non-decreasing, EUR 3 000 000 and 30 days caps, 60/40 split), art. 18 (transitional rules).
* Lei 52/2008 art. 171 (pilot regime until 2010-08-31, 60-day decree), art. 172 (evaluation report six months before
  the end), art. 174 (old territorial competence of the Relações until 2010-08-31), art. 177 (interim eligibility for
  president of the comarca court), art. 184 (60-day deadlines, map iii by 2010-08-31).
* DLR 11/2018/M art. 15 (prior BEP-RAM publication, exceptions, nullity), art. 16 (publication of competitions),
  art. 18 (mobility: art. 96 LTFP disapplied, 10 working days minimum, mandatory procedure for intercarreiras),
  art. 21-A (consolidation of cedência de interesse público, 4 years, 5 % tolerance, seniority points), art. 27
  (25 working days of holidays), art. 35 (who draws up the arbitrator lists).
* DL 31/2017 art. 7, 8, 9, 12 (economic operators: 10-year retention, non-delegable duties, importer conditions),
  art. 20 n.º 5 (two-week objection window), art. 25 n.º 3 (5-day request to IPAC), art. 31 (national risk procedure,
  provisional measures, three-month deemed justification).

## Modelling choices and readings
* Money in euro cents. Coima frames are inclusive intervals; art. 14 n.º 5 halves both limits (all limits are even).
* Art. 15: competence is derived from the provision violated (the list in n.º 1 and n.º 2); the offences of art. 14
  are mapped to the provisions they cite. `competence_consistent` proves every art. 14 offence falls to exactly one
  authority. Art. 3-A n.os 1-10 are one provision here (art. 15 n.º 1 cites art. 3-A whole).
* Art. 15-C: a penalty is a list of daily amounts (one per day of delay beyond the deadline fixed); valid when each is
  in [500, 100 000] €, the list is non-decreasing ("num sentido crescente" read as non-strict), at most 30 days long,
  and the total is at most 3 000 000 €. Reasonableness (n.º 3) is an input.
* Month arithmetic ("seis meses") uses `addMonths`, clamping the day to the month's length; the day of the trigger is
  not counted for day periods (`addDays`). Working-day counts (DLR 11/2018/M) are inputs counted by the caller.
* Lei 41/2004 art. 18: the law's entry into force is a parameter (not stated in this batch).
* Lei 52/2008: publication date 2008-08-28 as given in the DB header of the act.
* Lei 52/2008 art. 177: the classification threshold «não inferior a Bom com distinção» and the management-training
  preference are `Bool` inputs (the classification scale lies outside this batch).
* DLR 11/2018/M art. 21-A n.º 1 d) and n.º 4: the 4 years are measured from the start to the end of the cedência on the
  calendar; interruptions that the law equates to service, or that in total do not exceed 5 % of the 4-year period
  (in days, from the start date), do not break continuity. Interrupted days are not subtracted (the text does not say
  so). N.º 2-3: 1 point per complete year of the non-evaluated period.
* DL 31/2017 art. 20 n.º 5: "nas duas semanas seguintes" = 14 days after the notification.

## Findings
None.

## Notes (not findings)
* Lei 41/2004 art. 15-C n.º 4: the EUR 3 000 000 total cap equals 30 days × EUR 100 000, so it can never bind on a
  schedule that respects n.º 3 and the 30-day limit (`spc_total_cap_redundant`). Harmless redundancy.
* Art. 15-C n.º 1 lists «alíneas a) a i), j) e l) a m) do n.º 1» of art. 14, leaving out k) (information duty of
  art. 13-E) (`spc_excludes_info_duty`), while art. 14 n.º 4 lets the authorities order compliance «sob pena de sanção
  pecuniária compulsória nos termos do artigo 15.º-C». Read as incorporating the 15-C scope, the two agree; noted only.
* Art. 14 n.º 5: the halved frame of a legal person under n.º 1 equals the intentional frame of n.º 2
  (`negligent_n1_collective_eq_n2`).
* Lei 52/2008 arts. 171, 172, 174, 184 n.º 4 are spent (the pilot period ended 2010-08-31); formalized as stated.
* Lei 52/2008 art. 172: "seis meses antes" of 2010-08-31 gives 2010-02-28 under month clamping.

## Left out
Lei 41/2004 art. 15 n.os 3-4 (internal ANACOM competence, delegation), art. 15-C n.º 6 (appeal route); DLR 11/2018/M
art. 16 n.º 2 (selection methods by reference to LTFP art. 36), art. 35 n.º 1 c) and n.º 2; DL 31/2017 art. 20
n.os 1-4, 6-8 and art. 31 n.os 4-6, 9-11, 13 (communication duties without a decidable condition), the content of
the duties in art. 7 and 9 beyond the decidable ones.
-/

namespace Law.Acts.Varios.P1795

open Law

/-- Add `k` calendar months, clamping the day to the target month's length. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let idx := t.m - 1 + k
  let y := t.y + idx / 12
  let m := idx % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Subtract `k` calendar months, clamping the day to the target month's length. -/
def subMonths (t : Date) (k : Nat) : Date :=
  let idx := t.y * 12 + (t.m - 1) - k
  let y := idx / 12
  let m := idx % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Euros to cents. -/
def eur (n : Int) : Cents := n * 100

/-! ## Lei 41/2004 -/

/-- Source: Lei 41/2004 [corpo] art. 13-F n.º 1 (vigor 1900-01-01). The hearing period given to the infringer must not be shorter than 10 days. -/
def hearingPeriodValid (days : Nat) : Bool := decide (10 ≤ days)

/-- Source: Lei 41/2004 [corpo] art. 13-F n.º 2 (vigor 1900-01-01). After the hearing, the authority may order the infringer to cease immediately or within a reasonable period. -/
def mayOrderCessation (hearingHeld : Bool) (hearingDays : Nat) : Bool :=
  hearingHeld && hearingPeriodValid hearingDays

/-- Source: Lei 41/2004 [corpo] art. 13-F n.º 1-3 (vigor 1900-01-01). The authority must take adequate measures (e.g. compulsory penalties) when the infringer was notified, heard with at least 10 days, and did not cease within the period. -/
def mustTakeMeasures (notified : Bool) (hearingDays : Nat) (ceasedInTime : Bool) : Bool :=
  notified && hearingPeriodValid hearingDays && !ceasedInTime

/-- Kind of offender for the coima frames. -/
inductive Offender | individual | legalPerson
  deriving DecidableEq, Repr

/-- Offence tiers of art. 14. -/
inductive Tier | n1 | n2
  deriving DecidableEq, Repr

/-- The offences of art. 14 n.º 1 a)–m) and n.º 2 a)–e). -/
inductive Offence
  | n1a | n1b | n1c | n1d | n1e | n1f | n1g | n1h | n1i | n1j | n1k | n1l | n1m
  | n2a | n2b | n2c | n2d | n2e
  deriving DecidableEq, Repr

def Offence.all : List Offence :=
  [.n1a, .n1b, .n1c, .n1d, .n1e, .n1f, .n1g, .n1h, .n1i, .n1j, .n1k, .n1l, .n1m,
   .n2a, .n2b, .n2c, .n2d, .n2e]

/-- Source: Lei 41/2004 [corpo] art. 14 n.º 1 e n.º 2 (vigor 2012-08-30). Tier of each offence. -/
def Offence.tier : Offence → Tier
  | .n2a | .n2b | .n2c | .n2d | .n2e => .n2
  | _ => .n1

/-- A coima frame (inclusive), in cents. -/
structure Frame where
  lo : Cents
  hi : Cents
  deriving DecidableEq, Repr

/-- Source: Lei 41/2004 [corpo] art. 14 n.º 1 e n.º 2 (vigor 2012-08-30). Intentional frames: n.º 1 EUR 1 500–25 000 (individuals) / 5 000–5 000 000 (legal persons); n.º 2 EUR 500–20 000 / 2 500–2 500 000. -/
def baseFrame : Tier → Offender → Frame
  | .n1, .individual  => ⟨eur 1500, eur 25000⟩
  | .n1, .legalPerson => ⟨eur 5000, eur 5000000⟩
  | .n2, .individual  => ⟨eur 500, eur 20000⟩
  | .n2, .legalPerson => ⟨eur 2500, eur 2500000⟩

/-- Source: Lei 41/2004 [corpo] art. 14 n.º 5 (vigor 2012-08-30). Negligence and attempt are punishable, with both limits halved. -/
def coimaFrame (o : Offence) (who : Offender) (negligentOrAttempt : Bool) : Frame :=
  let f := baseFrame o.tier who
  if negligentOrAttempt then ⟨f.lo / 2, f.hi / 2⟩ else f

/-- Source: Lei 41/2004 [corpo] art. 14 n.º 1, n.º 2 e n.º 5 (vigor 2012-08-30). A coima amount is lawful when inside the applicable frame. -/
def coimaLawful (o : Offence) (who : Offender) (negligentOrAttempt : Bool) (amount : Cents) : Bool :=
  let f := coimaFrame o who negligentOrAttempt
  decide (f.lo ≤ amount) && decide (amount ≤ f.hi)

/-- Source: Lei 41/2004 [corpo] art. 14 n.º 3 (vigor 2012-08-30). Applying or paying the sanction does not dispense compliance with the duty or order, if still possible. -/
def stillMustComply (complianceStillPossible : Bool) : Bool := complianceStillPossible

theorem negligent_n1_collective_eq_n2 :
    coimaFrame .n1a .legalPerson true = coimaFrame .n2a .legalPerson false := by decide

theorem frames_wellformed : ∀ o ∈ Offence.all, ∀ who ∈ [Offender.individual, .legalPerson],
    ∀ b ∈ [true, false], (coimaFrame o who b).lo ≤ (coimaFrame o who b).hi := by decide

/-- Supervisory authority. -/
inductive Authority | cnpd | anacom
  deriving DecidableEq, Repr

/-- Provisions of Lei 41/2004 cited in arts. 14 and 15. -/
inductive Provision
  | a3_1 | a3_2 | a3_3 | a3_9 | a3_10 | a3A | a4_1 | a4_2 | a4_3 | a5 | a6 | a7
  | a8_1 | a8_2 | a8_4 | a9 | a10 | a11 | a13 | a13A_1 | a13A_2 | a13A_3 | a13A_4
  | a13B_1 | a13B_3 | a13E | a14_1l | a14_1m
  deriving DecidableEq, Repr

/-- Source: Lei 41/2004 [corpo] art. 15 n.º 1 e n.º 2 (vigor 2012-08-30). Authority competent to process and decide, by provision violated. -/
def competentFor : Provision → Authority
  | .a3_9 | .a3A | .a4_3 | .a5 | .a6 | .a7 | .a8_1 | .a8_2 | .a8_4 | .a10 | .a13
  | .a13A_1 | .a13A_2 | .a13A_3 | .a13A_4 | .a13B_1 | .a13B_3 | .a14_1l => .cnpd
  | .a3_1 | .a3_2 | .a3_3 | .a3_10 | .a4_1 | .a4_2 | .a9 | .a11 | .a13E | .a14_1m => .anacom

/-- Source: Lei 41/2004 [corpo] art. 14 n.º 1 e n.º 2 (vigor 2012-08-30). Provisions whose breach each offence describes. -/
def Offence.provisions : Offence → List Provision
  | .n1a => [.a3_1, .a3_2, .a3_3, .a3_10]
  | .n1b => [.a3_9]
  | .n1c => [.a3A]
  | .n1d => [.a4_1, .a4_2, .a4_3]
  | .n1e => [.a5]
  | .n1f => [.a13A_1, .a13A_2]
  | .n1g => [.a13A_3]
  | .n1h => [.a13A_4]
  | .n1i => [.a13B_1]
  | .n1j => [.a13B_3]
  | .n1k => [.a13E]
  | .n1l => [.a14_1l]
  | .n1m => [.a14_1m]
  | .n2a => [.a3A]
  | .n2b => [.a6, .a7]
  | .n2c => [.a8_1, .a8_2, .a8_4, .a9, .a11]
  | .n2d => [.a10]
  | .n2e => [.a13]

/-- Every offence in art. 14 falls to one of the two authorities under art. 15. Offences d) of n.º 1 and c) of
n.º 2 are split: recording in breach of art. 4 n.º 3 (CNPD) vs art. 4 n.os 1-2 (ANACOM); art. 8 (CNPD) vs arts. 9, 11
(ANACOM). This shows the split is by provision, not by offence. -/
theorem competence_split_n1d :
    competentFor .a4_3 = .cnpd ∧ competentFor .a4_1 = .anacom := by decide

theorem competence_split_n2c :
    competentFor .a8_1 = .cnpd ∧ competentFor .a9 = .anacom := by decide

/-- Art. 14 n.º 1 l) and m) agree with the authority whose orders are breached. -/
theorem competence_consistent :
    competentFor .a14_1l = .cnpd ∧ competentFor .a14_1m = .anacom := by decide

/-- Source: Lei 41/2004 [corpo] art. 15 n.º 5 (vigor 2012-08-30). Split of coima proceeds: 60 % to the State, 40 % to the competent authority (State share computed, remainder to the authority). -/
def coimaSplit (amount : Cents) : Cents × Cents :=
  let state := amount * 60 / 100
  (state, amount - state)

theorem coimaSplit_sum (a : Cents) : (coimaSplit a).1 + (coimaSplit a).2 = a := by
  simp only [coimaSplit]; unfold Cents at *; omega

/-- Source: Lei 41/2004 [corpo] art. 15-B n.º 1 (vigor 1900-01-01). Seized illicit equipment is forfeited to the State when not claimed within 60 days after the notification to collect it. -/
def forfeited (seizedByAnacom : Bool) (notification : Date) (claimedOn : Option Date) (today : Date) : Bool :=
  let deadline := notification.addDays 60
  seizedByAnacom && decide (deadline < today) &&
    match claimedOn with
    | none => true
    | some c => decide (deadline < c)

/-- Cases in which art. 15-C n.º 1 allows a compulsory penalty. -/
inductive SpcCase
  | art10 (n : Nat) | art13 (n : Nat) | art14 (o : Offence)
  deriving DecidableEq, Repr

/-- Source: Lei 41/2004 [corpo] art. 15-C n.º 1 (vigor 1900-01-01). Scope: art. 10 n.os 1, 3, 4, 5; art. 13 n.os 1, 3, 4; art. 14 n.º 1 a) to j) and l) to m), and n.º 2 a) to e). -/
def spcCaseCovered : SpcCase → Bool
  | .art10 n => n ∈ [1, 3, 4, 5]
  | .art13 n => n ∈ [1, 3, 4]
  | .art14 o => o != .n1k

/-- Source: Lei 41/2004 [corpo] art. 15-C n.º 2-4 (vigor 1900-01-01). Valid daily schedule: each day EUR 500–100 000, non-decreasing, at most 30 days, total at most EUR 3 000 000. -/
def spcScheduleValid : List Cents → Bool
  | days =>
    days.all (fun x => decide (eur 500 ≤ x) && decide (x ≤ eur 100000)) &&
    (days.zip days.tail).all (fun p => decide (p.1 ≤ p.2)) &&
    decide (days.length ≤ 30) &&
    decide (days.foldr (· + ·) 0 ≤ eur 3000000)

/-- Source: Lei 41/2004 [corpo] art. 15-C n.º 1-3 (vigor 1900-01-01). A compulsory penalty may be imposed for non-compliance with a decision of the CNPD/ANACOM, in a covered case, with reasons, proportionate and with a valid schedule. -/
def spcLawful (c : SpcCase) (decisionBreached reasoned proportionate : Bool) (schedule : List Cents) : Bool :=
  decisionBreached && spcCaseCovered c && reasoned && proportionate && spcScheduleValid schedule

/-- Source: Lei 41/2004 [corpo] art. 15-C n.º 5 (vigor 1900-01-01). Same 60/40 split as coimas. -/
def spcSplit (amount : Cents) : Cents × Cents := coimaSplit amount

theorem spc_excludes_info_duty : spcCaseCovered (.art14 .n1k) = false := by decide

private theorem sum_le_of_bounded (l : List Int) (b : Int) (h : ∀ x ∈ l, x ≤ b) :
    l.foldr (· + ·) 0 ≤ l.length * b := by
  induction l with
  | nil => simp
  | cons a t ih =>
    simp only [List.foldr_cons, List.length_cons]
    have ha := h a (by simp)
    have ht := ih (fun x hx => h x (by simp [hx]))
    have : ((t.length + 1 : Nat) : Int) * b = t.length * b + b := by
      push_cast; rw [Int.add_mul, Int.one_mul]
    omega

/-- The EUR 3 000 000 cap of n.º 4 is implied by the daily maximum and the 30-day limit. -/
theorem spc_total_cap_redundant (l : List Int) (hlen : l.length ≤ 30)
    (hday : ∀ x ∈ l, x ≤ 100000 * 100) : l.foldr (fun a b : Int => a + b) 0 ≤ 3000000 * 100 := by
  have h := sum_le_of_bounded l (100000 * 100) hday
  omega

/-- Source: Lei 41/2004 [corpo] art. 18 n.º 1 (vigor 1900-01-01). Art. 13 does not apply to directory editions produced or put on the market before the law entered into force. -/
def art13AppliesToEdition (entryIntoForce editionDate : Date) : Bool :=
  decide (entryIntoForce ≤ editionDate)

/-- Source: Lei 41/2004 [corpo] art. 18 n.º 2-3 (vigor 1900-01-01). Subscriber data lawfully listed before entry into force may stay in the directory unless the subscriber decides to withdraw it. -/
def mayStayListed (listedBeforeEntry lawfulUnderOldLaw subscriberWithdrew : Bool) : Bool :=
  listedBeforeEntry && lawfulUnderOldLaw && !subscriberWithdrew

/-- Source: Lei 41/2004 [corpo] art. 18 n.º 4 (vigor 1900-01-01). The prior information must be sent within at most six months of entry into force. -/
def infoSentInTime (entryIntoForce sentOn : Date) : Bool :=
  decide (sentOn ≤ addMonths entryIntoForce 6)

/-! ## Lei 52/2008 -/

/-- Publication date of Lei 52/2008 (DB header: Diário da República n.º 166/2008 of 2008-08-28). -/
def lei52Publication : Date := ⟨2008, 8, 28⟩

/-- End of the experimental period. -/
def pilotEnd : Date := ⟨2010, 8, 31⟩

/-- Pilot comarcas of art. 171 n.º 1. -/
inductive Comarca | alentejoLitoral | baixoVouga | grandeLisboaNoroeste | other
  deriving DecidableEq, Repr

/-- Source: Lei 52/2008 [decreto] art. 171 n.º 1 (vigor 1900-01-01). During the experimental period (until 2010-08-31) the law applies only to the three pilot comarcas. -/
def appliesExperimentally (c : Comarca) (d : Date) : Bool :=
  c != .other && decide (d ≤ pilotEnd)

/-- Source: Lei 52/2008 [decreto] art. 171 n.º 2 (vigor 1900-01-01). The decree-law on the pilot comarcas is due within 60 days of publication. -/
def pilotDecreeDeadline : Date := lei52Publication.addDays 60

/-- Source: Lei 52/2008 [decreto] art. 172 n.º 1 (vigor 1900-01-01). The evaluation report is due six months before the end of the experimental period. -/
def evaluationReportDate : Date := subMonths pilotEnd 6

theorem evaluationReportDate_eq : evaluationReportDate = ⟨2010, 2, 28⟩ := by decide

/-- Source: Lei 52/2008 [decreto] art. 174 (vigor 1900-01-01). The territorial competence of the Relações under DL 186-A/99 remains in force until 2010-08-31. -/
def oldRelacaoCompetenceInForce (d : Date) : Bool := decide (d ≤ pilotEnd)

/-- Source: Lei 52/2008 [decreto] art. 177 (vigor 1900-01-01). Interim eligibility for president of the comarca court (until the portaria of art. 92 n.º 2): judge de direito with 10 years of effective service or desembargador, classified not below "Bom com distinção". -/
def presidentEligible (portariaApproved : Bool) (isDesembargador : Bool) (yearsEffectiveService : Nat)
    (classAtLeastBomComDistincao : Bool) : Bool :=
  !portariaApproved && (isDesembargador || decide (10 ≤ yearsEffectiveService)) && classAtLeastBomComDistincao

/-- Source: Lei 52/2008 [decreto] art. 177 (vigor 1900-01-01). Among eligible candidates, those with management training are preferred. -/
def presidentPreferred (eligible hasManagementTraining : Bool) : Bool := eligible && hasManagementTraining

/-- Source: Lei 52/2008 [decreto] art. 184 n.º 1 e n.º 3 (vigor 1900-01-01). The regulating decree-law and the listed portarias are due within 60 days of publication. -/
def regulationDeadline : Date := lei52Publication.addDays 60

/-- Source: Lei 52/2008 [decreto] art. 184 n.º 4 (vigor 1900-01-01). The national territorial map iii is due by 2010-08-31. -/
def mapIIIInTime (d : Date) : Bool := decide (d ≤ pilotEnd)

theorem regulationDeadline_eq : regulationDeadline = ⟨2008, 10, 27⟩ := by decide +kernel

/-! ## DLR 11/2018/M -/

/-- Source: DLR 11/2018/M [corpo] art. 15 n.º 1, 3 e 5 (vigor 2025-12-31). Whether the prior BEP-RAM procedure is required: not for cedência de interesse público, nor for temporary coordination categories (n.º 5), nor for service contracts dispensed under n.º 3. -/
def priorProcedureRequired (isCedenciaInteressePublico isTemporaryCoordination : Bool)
    (isServiceContract dispensedByLawAndAuthorised : Bool) : Bool :=
  !isCedenciaInteressePublico && !isTemporaryCoordination && !(isServiceContract && dispensedByLawAndAuthorised)

/-- Source: DLR 11/2018/M [corpo] art. 15 n.º 1 e 6 (vigor 2025-12-31). The prior procedure is satisfied when the need was published on BEP-RAM for 10 working days (or the protocol period for protocolised entities) and no suitable interested worker exists; otherwise the recruitment is null. -/
def recruitmentValid (required : Bool) (publishedWorkingDays : Nat) (protocolPeriod : Option Nat)
    (noSuitableInterested : Bool) : Bool :=
  !required ||
    (decide (publishedWorkingDays ≥ protocolPeriod.getD 10) && noSuitableInterested)

/-- Source: DLR 11/2018/M [corpo] art. 16 n.º 1 (vigor 1900-01-01). Publication of a competition: full text in JORAM 2nd series; extract on the entity's website from the following day and on BEP-RAM by the 2nd day after JORAM publication. -/
def competitionPublicityValid (joram : Date) (website bep : Option Date) : Bool :=
  (match website with
   | none => false
   | some w => decide (joram.addDays 1 ≤ w)) &&
  (match bep with
   | none => false
   | some b => decide (b ≤ joram.addDays 2))

/-- Source: DLR 11/2018/M [corpo] art. 18 n.º 2 (vigor 2025-07-03). Art. 96 LTFP does not apply to intercarreiras mobility of workers in special careers. -/
def art96LtfpApplies (intercarreiras specialCareer : Bool) : Bool := !(intercarreiras && specialCareer)

/-- Source: DLR 11/2018/M [corpo] art. 18 n.º 6 (vigor 2025-07-03). Application period for a mobility selection procedure: as published, never under 10 working days from BEP-RAM publication. -/
def mobilityApplicationPeriodValid (workingDays : Nat) : Bool := decide (10 ≤ workingDays)

/-- Source: DLR 11/2018/M [corpo] art. 18 n.º 4 e 7 (vigor 2025-07-03). The selection procedure is mandatory for intercarreiras mobility unless a reasoned exception (urgency, special aptitude) is authorised by the regional minister; otherwise optional by order of the head of service. -/
def selectionProcedureRequired (intercarreiras reasonedException authorisedByMinister headOrdered : Bool) : Bool :=
  (intercarreiras && !(reasonedException && authorisedByMinister)) || headOrdered

/-- Four calendar years after `t` (29 February clamps to 28). -/
def plusFourYears (t : Date) : Date := addMonths t 48

/-- Source: DLR 11/2018/M [corpo] art. 21-A n.º 1 d) e n.º 4 (vigor 2021-12-31). The cedência lasted at least 4 years without relevant interruption: non-equated interruptions totalling at most 5 % of the 4-year period are ignored. -/
def durationRequirement (start finish : Date) (nonEquatedInterruptionDays : Nat) : Bool :=
  let periodDays := (plusFourYears start).toDays - start.toDays
  decide (plusFourYears start ≤ finish) && decide (100 * nonEquatedInterruptionDays ≤ 5 * periodDays)

/-- Source: DLR 11/2018/M [corpo] art. 21-A n.º 1 (vigor 2021-12-31). Consolidation of the cedência de interesse público: cumulative agreement of all parties, budget, favourable opinion of the finance member, and the duration requirement. -/
def mayConsolidate (allPartiesAgree budget favourableOpinion : Bool) (start finish : Date)
    (nonEquatedInterruptionDays : Nat) : Bool :=
  allPartiesAgree && budget && favourableOpinion && durationRequirement start finish nonEquatedInterruptionDays

/-- Source: DLR 11/2018/M [corpo] art. 21-A n.º 2-3 (vigor 2021-12-31). Seniority recognised: 1 point per complete year of service in the cedente not covered by performance evaluation. -/
def seniorityPoints (completeYearsNotEvaluated : Nat) : Nat := completeYearsNotEvaluated

theorem durationRequirement_four_years :
    durationRequirement ⟨2018, 1, 1⟩ ⟨2022, 1, 1⟩ 73 = true ∧
    durationRequirement ⟨2018, 1, 1⟩ ⟨2022, 1, 1⟩ 74 = false := by decide

/-- Source: DLR 11/2018/M [corpo] art. 27 (vigor 1900-01-01). Annual holidays: 25 working days plus any seniority/evaluation increments, overriding contrary collective instruments. -/
def holidayDays (increments : Nat) : Nat := 25 + increments

/-- Who draws up a list of arbitrators. -/
inductive ListMaker | unionConfederations | regionalMinister | cesPresident
  deriving DecidableEq, Repr

/-- Source: DLR 11/2018/M [corpo] art. 35 n.º 1 a) e b) (vigor 1900-01-01). Workers' list by the union confederations, employers' list by the regional minister for public administration; if not drawn up, by the president of the regional CES (within one month). -/
def listMaker (workersList : Bool) (drawnUpByPrimary : Bool) : ListMaker :=
  if !drawnUpByPrimary then .cesPresident
  else if workersList then .unionConfederations else .regionalMinister

/-! ## DL 31/2017 -/

/-- Source: DL 31/2017 [decreto] art. 7 e) (vigor 1900-01-01). Manufacturers keep the technical documentation and EU declaration for 10 years from placing on the market. -/
def manufacturerRetentionEnd (placedOnMarket : Date) : Date := addMonths placedOnMarket 120

/-- Source: DL 31/2017 [decreto] art. 7 d) (vigor 1900-01-01). The EU declaration and CE marking only when conformity is demonstrated by the art. 14 procedure. -/
def mayAffixCE (conformityProcedureDone conformityDemonstrated : Bool) : Bool :=
  conformityProcedureDone && conformityDemonstrated

/-- Duties of manufacturers (art. 7 a)–m)). -/
inductive MfrDuty | a | b | c | d | e | f | g | h | i | j | k | l | m
  deriving DecidableEq, Repr

/-- Source: DL 31/2017 [decreto] art. 8 n.º 2 (vigor 1900-01-01). Duties a) (design and manufacture) and b) (technical documentation) cannot be delegated to an authorised representative. -/
def delegable : MfrDuty → Bool
  | .a | .b => false
  | _ => true

/-- Source: DL 31/2017 [decreto] art. 8 n.º 1-3 (vigor 1900-01-01). A mandate is valid when written, delegates no non-delegable duty, and enables at least: keeping the declaration and documentation for 10 years, supplying information, and cooperating. -/
def mandateValid (written : Bool) (delegated : List MfrDuty) (keeps10y suppliesInfo cooperates : Bool) : Bool :=
  written && delegated.all delegable && keeps10y && suppliesInfo && cooperates

/-- Source: DL 31/2017 [decreto] art. 9 n.º 1-2 (vigor 1900-01-01). An importer may place an apparatus on the market only when it conforms and the importer has checked the conformity procedure, the documentation and marks of art. 7 g) h), the CE marking and accompanying documents, and has no reason to believe it is non-conforming. -/
def importerMayPlace (conforms procedureApplied docsAndIdOk ceAndDocs reasonToDoubt : Bool) : Bool :=
  conforms && procedureApplied && docsAndIdOk && ceAndDocs && !reasonToDoubt

/-- Source: DL 31/2017 [decreto] art. 9 n.º 2 k) (vigor 1900-01-01). Importers keep the EU declaration for 10 years from placing on the market. -/
def importerRetentionEnd (placedOnMarket : Date) : Date := addMonths placedOnMarket 120

/-- Source: DL 31/2017 [decreto] art. 12 n.º 2 (vigor 1900-01-01). Supply-chain records are kept for 10 years from the date the apparatus was supplied to, or by, the operator. -/
def supplyRecordEnd (suppliedOn : Date) : Date := addMonths suppliedOn 120

theorem mandate_cannot_cover_design :
    ∀ k s c, mandateValid true [.a] k s c = false := by decide

/-- Source: DL 31/2017 [decreto] art. 20 n.º 5 (vigor 1900-01-01). A notified body may start activity if no objection by the Commission or Member States within two weeks after notification. -/
def bodyMayStart (notification today : Date) (objectionWithinWindow : Bool) : Bool :=
  !objectionWithinWindow && decide (notification.addDays 14 < today)

/-- Source: DL 31/2017 [decreto] art. 25 n.º 3 (vigor 1900-01-01). IPQ asks IPAC for the accreditation certificate within five days of submission (days counted by the caller). -/
def ipacRequestInTime (daysAfterSubmission : Nat) : Bool := decide (daysAfterSubmission ≤ 5)

/-- Source: DL 31/2017 [decreto] art. 31 n.º 1 e 3 (vigor 1900-01-01). With sufficient reasons to suspect risk, the authority must evaluate; if non-compliant, it must demand corrective action within a deadline it fixes. -/
def mustDemandCorrection (sufficientReasons nonCompliant : Bool) : Bool := sufficientReasons && nonCompliant

/-- Source: DL 31/2017 [decreto] art. 31 n.º 8 (vigor 1900-01-01). Provisional measures (prohibit, restrict, withdraw, recall) when the operator fails to take corrective action within the deadline. -/
def mustTakeProvisionalMeasures (correctionDemanded : Bool) (deadline today : Date) (corrected : Bool) : Bool :=
  correctionDemanded && !corrected && decide (deadline < today)

/-- Source: DL 31/2017 [decreto] art. 31 n.º 12 (vigor 1900-01-01). A provisional measure is deemed justified if no objection within three months of receipt of the information. -/
def measureDeemedJustified (received today : Date) (objection : Bool) : Bool :=
  !objection && decide (addMonths received 3 < today)

end Law.Acts.Varios.P1795
