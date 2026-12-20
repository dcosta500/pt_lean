import Law.Common

/-!
# Portaria 207-A/2008 [anexo], batch 007: tender regulation for the DTT multiplexers B to F (pay-TV)

## Articles formalized
* art. 3 (requisitos): minimum capital; the four barred categories of n.º 3 with "influência significativa" at
  20 % of imputed votes (n.º 5); the eight-year interdiction, its maintenance and early suppression (n.ºs 6, 7).
* art. 4 (consulta): when the caderno de encargos may be consulted at the seat.
* art. 5 (caução provisória): amount, release, forfeiture, ANACOM's 10 working-day diligence period.
* art. 6 (esclarecimentos): request window, ERC 5 days, ANACOM 10 days; the reply always arrives by the deadline.
* art. 8 (apresentação): 40 working days after entry into force; reception hours.
* art. 9 (instrução): documents required, with the dispensations of n.ºs 3 and 5.
* art. 11 (acto público): date and hour, at most three representatives, committee (5 days, 3 members, one by ERC),
  supplement period of at most 15 working days.
* art. 12 (admissão/exclusão): conditional proposals, discretionary rejection, mandatory exclusion, conditional
  admission with the proof deadline of n.º 5.
* art. 13 (apreciação): the weighted criteria and sub-criteria, the formula (3a + 2b)/5, the tie-breakers, the
  5 + 20 working-day exchange with ERC.
* art. 15 (decisão final): 40 working-day report period, extension, 10-day homologation after prior hearing.
* art. 16 (caução definitiva): reinforcement to 2 500 000 EUR within 10 working days; 42-month maximum; release.
* art. 17 (títulos): 25 working days; fallback to the next-ranked proposal and revocation.
* art. 18 (obrigações): coverage of 75 % (or the more demanding commitment) at 42 months; capital changes during the
  interdiction need prior authorisation.
* art. 19 (prazo): 15 years for both titles.

## Modelling choices and readings
* Working-day periods: a day is its ordinal in the calendar of working days (`WD`); holidays are not in the act, so
  "n dias úteis após x" is `x + n`. Clock times are minutes after midnight; "entre as 9 e as 16 horas" is inclusive.
* Month and year periods use `addMonths` on `Date`, clamping the day to the month's end.
* Percentages are `Rate` (milli-percent). Scores in art. 13 are integers on any common scale; the weighted scores are
  kept multiplied by 100 per weighting level so the formula is exact (`aScaled`, `bScaled` = 10000 x score).
* Art. 6 n.º 4: "a data de recepção referida no número anterior" is the receipt of ERC's answer when ERC is heard,
  otherwise the receipt of the request; ERC forwarding "de imediato" is taken as the same working day.
* Art. 3 n.º 3: the relations of domination (CVM art. 21) are `Bool` inputs; influence is the imputed vote share.
* Art. 13 n.º 5 a): "maior participação de operadores de televisão que utilizem o espectro hertziano" is an input
  measure (`terrestrialParticipation`); the act does not define how to measure it.
* Judgment terms ("motivo justificado", "repartição equilibrada", "supríveis", "desenvolvimentos ... que o
  justifiquem") are `Bool` inputs.

## Findings
* Art. 16 n.º 2 / art. 18 n.º 2 (depends on the reading): the definitive caução lasts "por um
  período máximo de 42 meses", with no stated start, while the final coverage is due "42 meses após
  a emissão dos respectivos títulos habilitantes", and titles are issued only after the caução is
  reinforced (art. 17 n.º 1, up to 25 working days later). If the 42 months of art. 16 n.º 2 run
  from the reinforcement, the caução lapses at or before the final coverage date
  (`caucao_ends_no_later_than_coverage_due`), strictly before it when the titles are issued later
  (`caucao_lapses_before_coverage_example`), and does not secure that milestone. If they run from
  the issue of the titles, like those of the coverage it guarantees, both end on the same day and
  there is no gap.

## Notes (not findings)
* Art. 5 n.º 3 lets a candidate whose proposal "não tenha sido admitida" withdraw the caução, n.º 4 forfeits it on
  exclusion under art. 12 n.º 4; the special rule is read to prevail (`cautionFate`).
* Art. 6: the worst case (request on the last allowed day, ERC heard) ends exactly on the deadline
  (`clarification_reply_by_deadline`, `clarification_worst_case_tight`).
* Art. 13: every set of weights sums to 100 % (`aScaled_normalised`, `bScaled_normalised`, `final_normalised`).
  After the three tie-breakers of n.º 5 a tie may remain; the act has no further rule (`tie_may_survive`).
* Art. 11 n.º 3 b), c) refer to "n.º 10" and "n.os 8 e 9 do artigo anterior" (art. 10, not in this batch);
  not checked here.

## Left out
* means of delivery and form of documents (art. 8 n.º 1, art. 9 n.ºs 6 to 8), the content of the
  caderno de encargos and the annex area of Multiplexers D to F.
-/

namespace Law.Acts.Portaria_207_A_2008.P007

open Law

/-- Euros as cents. -/
def euro (n : Int) : Cents := n * 100

/-- A working day, as its ordinal in the calendar of working days. -/
local notation "WD" => Nat

/-- Minutes after midnight. -/
local notation "Minute" => Nat

def hour (h : Nat) : Minute := h * 60

/-- Add `k` months, clamping the day to the last day of the target month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let n := t.m - 1 + k
  let y := t.y + n / 12
  let m := n % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

theorem addMonths_mono (r t : Date) (k : Nat)
    (hr1 : 1 ≤ r.m) (hr2 : r.m ≤ 12) (ht1 : 1 ≤ t.m) (ht2 : t.m ≤ 12)
    (hrd : r.d ≤ 31) (htd : t.d ≤ 31) (h : r ≤ t) : addMonths r k ≤ addMonths t k := by
  show (addMonths r k).key ≤ (addMonths t k).key
  have h' : r.key ≤ t.key := h
  unfold addMonths Date.key at *
  simp only
  by_cases hs : r.y = t.y ∧ r.m = t.m
  · obtain ⟨hy, hm⟩ := hs
    rw [hy, hm] at h' ⊢
    generalize Date.daysInMonth _ _ = D
    omega
  · generalize Date.daysInMonth _ _ = D1
    generalize Date.daysInMonth _ _ = D2
    have : r.y * 12 + r.m < t.y * 12 + t.m := by
      rcases Nat.lt_or_ge r.y t.y with hy | hy
      · omega
      · have : r.y = t.y := by omega
        omega
    omega

/-! ## Art. 3 — Requisitos dos concorrentes -/

/-- Source: Portaria 207-A/2008 [anexo] art. 3 n.º 1 (vigor 1900-01-01). Minimum share capital of 5 000 000 EUR. -/
def minCapital : Cents := euro 5000000

/-- Source: Portaria 207-A/2008 [anexo] art. 3 n.º 3 a) (vigor 1900-01-01). Market-share bar of 50 % (inclusive). -/
def marketShareBar : Rate := 50000

/-- Source: Portaria 207-A/2008 [anexo] art. 3 n.º 5 (vigor 1900-01-01). "Influência significativa": at least 20 % of
imputed votes. -/
def significantInfluence : Rate := 20000

/-- Applicant profile. `a*` refer to an entity A holding a pay-TV share ≥ 50 % (if any); `parent*` to an entity that
dominates the candidate. -/
structure Applicant where
  commercialCompany : Bool
  tvMainObject : Bool
  capital : Cents
  toBeConstituted : Bool
  provisionalCard : Bool          -- art. 3 n.º 2
  ownShare : Rate                 -- candidate's own pay-TV market share
  aExists : Bool                  -- some other entity A has share ≥ 50 %
  aDominatesCand : Bool
  aVotesInCand : Rate
  candDominatesA : Bool
  candVotesInA : Rate
  parentDominatesA : Bool
  parentVotesInA : Rate
  parentDominatesCand : Bool

/-- Source: Portaria 207-A/2008 [anexo] art. 3 n.ºs 1 e 2 (vigor 1900-01-01). Who may bid: a commercial company with
television as main object and capital ≥ 5 M EUR; one to be constituted needs a provisional identification card. -/
def mayBid (a : Applicant) : Bool :=
  a.commercialCompany && a.tvMainObject && decide (a.capital ≥ minCapital) &&
  (!a.toBeConstituted || a.provisionalCard)

/-- Source: Portaria 207-A/2008 [anexo] art. 3 n.ºs 3 a 5 (vigor 1900-01-01). The interdiction: a) share ≥ 50 %;
b) dominated or significantly influenced by A; c) dominating or significantly influencing A; d) dominated by an entity
that dominates or significantly influences A. -/
def barred (a : Applicant) : Bool :=
  decide (a.ownShare ≥ marketShareBar) ||
  (a.aExists &&
    (a.aDominatesCand || decide (a.aVotesInCand ≥ significantInfluence) ||
     a.candDominatesA || decide (a.candVotesInA ≥ significantInfluence) ||
     (a.parentDominatesCand &&
       (a.parentDominatesA || decide (a.parentVotesInA ≥ significantInfluence)))))

/-- Source: Portaria 207-A/2008 [anexo] art. 3 n.º 2 (vigor 1900-01-01). Titles for an entity to be constituted issue
only after proof of the registrations. -/
def titlesIssuable (a : Applicant) (awarded registrationsProved : Bool) : Bool :=
  awarded && (!a.toBeConstituted || registrationsProved)

/-- Source: Portaria 207-A/2008 [anexo] art. 3 n.º 6 (vigor 1900-01-01). Eight-year term from attribution. -/
def interdictionInitialEnd (attribution : Date) : Date := addMonths attribution 96

/-- Source: Portaria 207-A/2008 [anexo] art. 3 n.ºs 6 e 7 (vigor 1900-01-01). Interdiction in force at `t`: within the
eight years or a maintenance decided by ICP-ANACOM and ERC, unless suppressed earlier on market grounds. -/
def interdictionInForce (attribution t : Date) (maintainedUntil suppressedFrom : Option Date) : Bool :=
  let base := decide (attribution ≤ t) &&
    (decide (t < interdictionInitialEnd attribution) ||
     match maintainedUntil with | some e => decide (t < e) | none => false)
  base && match suppressedFrom with | some s => decide (t < s) | none => true

/-- Raising any vote share never lifts the bar (monotonicity in a). -/
theorem barred_mono_ownShare (a : Applicant) (s : Rate) (hs : a.ownShare ≤ s) (hb : barred a = true) :
    barred { a with ownShare := s } = true := by
  unfold barred at *
  simp only [Bool.or_eq_true, decide_eq_true_eq] at *
  rcases hb with h | h
  · left; exact Int.le_trans h hs
  · right; exact h

/-! ## Art. 4 — Consulta do caderno de encargos -/

/-- Source: Portaria 207-A/2008 [anexo] art. 4 (vigor 1900-01-01). Consultation at the seat: working days, 9h-16h,
until the day and hour of the public act (art. 11 n.º 1). -/
def consultationOpen (w : WD) (t : Minute) (publicActDay : WD) (publicActTime : Minute) : Bool :=
  decide (hour 9 ≤ t) && decide (t ≤ hour 16) &&
  (decide (w < publicActDay) || (decide (w = publicActDay) && decide (t ≤ publicActTime)))

/-! ## Art. 8 and art. 11 — Deadline and public act -/

/-- Source: Portaria 207-A/2008 [anexo] art. 8 n.º 3 (vigor 1900-01-01). Last day for candidacies: 40 working days
after entry into force. -/
def candidacyDeadline (entry : WD) : WD := entry + 40

/-- Source: Portaria 207-A/2008 [anexo] art. 8 n.ºs 2 e 3 (vigor 1900-01-01). A candidacy delivered on working day `w`
at time `t` is received: within the period and between 9h and 16h. -/
def candidacyReceived (entry w : WD) (t : Minute) : Bool :=
  decide (entry ≤ w) && decide (w ≤ candidacyDeadline entry) && decide (hour 9 ≤ t) && decide (t ≤ hour 16)

/-- Source: Portaria 207-A/2008 [anexo] art. 11 n.º 1 (vigor 1900-01-01). Public act: 10h on the first working day after
the end of the candidacy period. -/
def publicActDay (entry : WD) : WD := candidacyDeadline entry + 1

def publicActTime : Minute := hour 10

/-- Source: Portaria 207-A/2008 [anexo] art. 11 n.ºs 2 e 3 (vigor 1900-01-01). Representatives (≤ 3, credentialed),
committee appointed within 5 working days of entry into force with three members, one indicated by ERC. -/
def representativesOk (n : Nat) (credentialed : Bool) : Bool := decide (n ≤ 3) && credentialed

/-- Source: Portaria 207-A/2008 [anexo] art. 11 n.º 3 (vigor 1900-01-01). Committee validly formed. -/
def committeeOk (entry appointedOn : WD) (members ercIndicated : Nat) : Bool :=
  decide (appointedOn ≤ entry + 5) && decide (members = 3) && decide (ercIndicated = 1)

/-- Source: Portaria 207-A/2008 [anexo] art. 11 n.º 3 e) (vigor 1900-01-01). Supplement period: only for curable
defects, at most 15 working days. -/
def supplementPeriodOk (curable : Bool) (days : Nat) : Bool := curable && decide (days ≤ 15)

/-- Consultation of the caderno ends exactly at the public act: open at 10h on that day, closed one minute later. -/
theorem consultation_until_public_act (entry : WD) :
    consultationOpen (publicActDay entry) publicActTime (publicActDay entry) publicActTime = true ∧
    consultationOpen (publicActDay entry) (publicActTime + 1) (publicActDay entry) publicActTime = false := by
  simp [consultationOpen, publicActTime, hour]

/-! ## Art. 6 — Pedidos de esclarecimento -/

/-- Source: Portaria 207-A/2008 [anexo] art. 6 n.º 1 (vigor 1900-01-01). Requests during the candidacy period and up to
15 working days before its end. -/
def clarificationAllowed (entry w : WD) : Bool :=
  decide (entry ≤ w) && decide (w + 15 ≤ candidacyDeadline entry)

/-- Source: Portaria 207-A/2008 [anexo] art. 6 n.ºs 3 e 4 (vigor 1900-01-01). Latest dispatch of ANACOM's reply: ERC
answers within 5 working days when heard; ANACOM replies within 10 working days of the receipt. -/
def clarificationReplyBy (request : WD) (ercHeard : Bool) : WD :=
  (if ercHeard then request + 5 else request) + 10

/-- Source: Portaria 207-A/2008 [anexo] art. 6 n.º 8 (vigor 1900-01-01). Operators must answer ANACOM's requests within
the period fixed by it. -/
def operatorAnswerOnTime (requested fixedDays answered : WD) : Bool := decide (answered ≤ requested + fixedDays)

/-- Every allowed request is answered by the end of the candidacy period. -/
theorem clarification_reply_by_deadline (entry w : WD) (ercHeard : Bool)
    (h : clarificationAllowed entry w = true) :
    clarificationReplyBy w ercHeard ≤ candidacyDeadline entry := by
  unfold clarificationAllowed candidacyDeadline at h
  unfold clarificationReplyBy candidacyDeadline
  simp only [Bool.and_eq_true, decide_eq_true_eq] at h
  obtain ⟨_, h2⟩ := h
  cases ercHeard
  · show w + 10 ≤ entry + 40; omega
  · show w + 5 + 10 ≤ entry + 40; omega

/-- The bound is tight: a request on the last day with ERC heard is answered on the last day. -/
theorem clarification_worst_case_tight (entry : WD) :
    clarificationAllowed entry (entry + 25) = true ∧
    clarificationReplyBy (entry + 25) true = candidacyDeadline entry := by
  simp [clarificationAllowed, clarificationReplyBy, candidacyDeadline]

/-! ## Art. 5 — Caução provisória -/

/-- Source: Portaria 207-A/2008 [anexo] art. 5 n.º 1 (vigor 1900-01-01). Provisional caução of 750 000 EUR. -/
def provisionalCaution : Cents := euro 750000

inductive Outcome
  | noProposal | notAdmitted | excludedArt12n4 | notAwarded | awarded
  deriving DecidableEq, Repr

inductive CautionFate
  | releasable | forfeited | retained
  deriving DecidableEq, Repr

/-- Source: Portaria 207-A/2008 [anexo] art. 5 n.ºs 3 e 4 (vigor 1900-01-01). Release when no proposal, not admitted or
not awarded; forfeiture on exclusion under art. 12 n.º 4 (special rule prevails); retained for the winner. -/
def cautionFate : Outcome → CautionFate
  | .noProposal | .notAdmitted | .notAwarded => .releasable
  | .excludedArt12n4 => .forfeited
  | .awarded => .retained

/-- Source: Portaria 207-A/2008 [anexo] art. 5 n.º 5 (vigor 1900-01-01). ANACOM's diligences for the release within the
10 following working days. -/
def releaseDiligenceOnTime (event done : WD) : Bool := decide (done ≤ event + 10)

/-! ## Art. 9 — Instrução do pedido -/

inductive Doc
  | a | b | c | d | e | f | g | h | i | j | k | l
  | protocol | draftStatutes | provisionalCard
  deriving DecidableEq, Repr

/-- Source: Portaria 207-A/2008 [anexo] art. 9 n.ºs 1, 3 e 5 (vigor 1900-01-01). Documents required: n.º 1 a) to l)
(m is optional); entities to be constituted are dispensed of a, b, c, f, g and add protocol, draft statutes and
provisional card; companies constituted in the 90 days before delivery are dispensed of f, g. -/
def requiredDocs (toBeConstituted : Bool) (daysSinceConstitution : Nat) : List Doc :=
  let base := [Doc.a, .b, .c, .d, .e, .f, .g, .h, .i, .j, .k, .l]
  if toBeConstituted then
    base.filter (fun x => x ∉ [Doc.a, .b, .c, .f, .g]) ++ [.protocol, .draftStatutes, .provisionalCard]
  else if daysSinceConstitution ≤ 90 then base.filter (fun x => x ∉ [Doc.f, .g])
  else base

/-- Source: Portaria 207-A/2008 [anexo] art. 9 (vigor 1900-01-01). File complete. -/
def fileComplete (toBeConstituted : Bool) (daysSinceConstitution : Nat) (given : List Doc) : Bool :=
  (requiredDocs toBeConstituted daysSinceConstitution).all (· ∈ given)

/-- The caução proof (d) and the capital-composition document (e) are never dispensed. -/
theorem d_e_always_required (tbc : Bool) (n : Nat) :
    Doc.d ∈ requiredDocs tbc n ∧ Doc.e ∈ requiredDocs tbc n := by
  unfold requiredDocs
  cases tbc <;> by_cases h : n ≤ 90 <;> simp [h] <;> decide

/-! ## Art. 12 — Admissão e exclusão -/

structure Candidacy where
  conditional : Bool
  breachesArts8to10or14 : Bool
  breachesConditions : Bool
  usesDVBT : Bool
  meetsCoverage : Bool            -- art. 18 n.º 2
  barredAtSubmission : Bool       -- art. 3 n.º 3
  proofDay : Option WD            -- day of proof of non-interdiction (art. 12 n.º 5)

/-- Source: Portaria 207-A/2008 [anexo] art. 12 n.º 5 (vigor 1900-01-01). Proof of non-interdiction by 10 working days
before the end of the appraisal period of art. 15 n.º 1. -/
def proofDeadline (appraisalEnd : WD) : WD := appraisalEnd - 10

/-- Source: Portaria 207-A/2008 [anexo] art. 12 n.º 5 (vigor 1900-01-01). Condition of n.º 5 met. -/
def conditionN5Met (c : Candidacy) (appraisalEnd : WD) : Bool :=
  !c.barredAtSubmission ||
  match c.proofDay with | some d => decide (d ≤ proofDeadline appraisalEnd) | none => false

/-- Source: Portaria 207-A/2008 [anexo] art. 12 n.º 4 (vigor 1900-01-01). Mandatory exclusion: no DVB-T, coverage not
met, or condition of n.º 5 not met. -/
def excluded (c : Candidacy) (appraisalEnd : WD) : Bool :=
  !c.usesDVBT || !c.meetsCoverage || !conditionN5Met c appraisalEnd

/-- Source: Portaria 207-A/2008 [anexo] art. 12 n.ºs 2 e 3 (vigor 1900-01-01). Conditional proposals are not admitted;
breaches of arts. 8, 9, 10, 14 or of the conditions allow (not oblige) rejection at any stage. -/
def notAdmissible (c : Candidacy) : Bool := c.conditional

def rejectionGround (c : Candidacy) : Bool := c.breachesArts8to10or14 || c.breachesConditions

/-! ## Art. 13 — Apreciação -/

structure AScores where
  a11 : Int
  a12 : Int
  a21 : Int
  a22 : Int
  a23 : Int
  a24 : Int
  a25 : Int
  a31 : Int
  a32 : Int
  a33 : Int
  a34 : Int
  a35 : Int
  a36 : Int
  a41 : Int
  a42 : Int
  a43 : Int

structure BScores where
  b11 : Int
  b12 : Int
  b13 : Int
  b14 : Int
  b2 : Int
  b3 : Int

/-- Source: Portaria 207-A/2008 [anexo] art. 13 n.º 3 (vigor 1900-01-01). Criterion a1 (36 %): a1.1 38 %, a1.2 62 %
(x100). -/
def a1Scaled (s : AScores) : Int := 38 * s.a11 + 62 * s.a12

/-- Source: Portaria 207-A/2008 [anexo] art. 13 n.º 3 (vigor 1900-01-01). Criterion a (x10000): a1 36 %, a2 22 %
(3/40/34/9/14), a3 33 % (12/18/8/36/22/4), a4 9 % (52/32/16). -/
def aScaled (s : AScores) : Int :=
  36 * a1Scaled s +
  22 * (3 * s.a21 + 40 * s.a22 + 34 * s.a23 + 9 * s.a24 + 14 * s.a25) +
  33 * (12 * s.a31 + 18 * s.a32 + 8 * s.a33 + 36 * s.a34 + 22 * s.a35 + 4 * s.a36) +
  9 * (52 * s.a41 + 32 * s.a42 + 16 * s.a43)

/-- Source: Portaria 207-A/2008 [anexo] art. 13 n.º 4 (vigor 1900-01-01). Criterion b (x10000): b1 60 % (70/10/10/10),
b2 20 %, b3 20 %. -/
def bScaled (s : BScores) : Int :=
  60 * (70 * s.b11 + 10 * s.b12 + 10 * s.b13 + 10 * s.b14) + 20 * 100 * s.b2 + 20 * 100 * s.b3

/-- Source: Portaria 207-A/2008 [anexo] art. 13 n.º 2 (vigor 1900-01-01). Final classification (3a + 2b)/5, kept as
50000 x final score. -/
def finalScaled (a : AScores) (b : BScores) : Int := 3 * aScaled a + 2 * bScaled b

theorem aScaled_normalised (x : Int) :
    aScaled ⟨x, x, x, x, x, x, x, x, x, x, x, x, x, x, x, x⟩ = 10000 * x := by
  simp only [aScaled, a1Scaled]; omega

theorem bScaled_normalised (x : Int) : bScaled ⟨x, x, x, x, x, x⟩ = 10000 * x := by
  simp only [bScaled]; omega

theorem final_normalised (x : Int) :
    finalScaled ⟨x, x, x, x, x, x, x, x, x, x, x, x, x, x, x, x⟩ ⟨x, x, x, x, x, x⟩ = 50000 * x := by
  simp only [finalScaled, aScaled, a1Scaled, bScaled]; omega

/-- Ranking key of a candidacy. -/
structure RankKey where
  final : Int
  terrestrialParticipation : Rate
  a1 : Int
  b11 : Int

def rankKey (a : AScores) (b : BScores) (terrestrial : Rate) : RankKey :=
  ⟨finalScaled a b, terrestrial, a1Scaled a, b.b11⟩

/-- Source: Portaria 207-A/2008 [anexo] art. 13 n.ºs 2 e 5 (vigor 1900-01-01). `x` ranks above `y`: higher final
score, then a) terrestrial operators' participation, b) criterion a1, c) sub-criterion b1.1. -/
def ranksAbove (x y : RankKey) : Bool :=
  decide (x.final > y.final) ||
  (decide (x.final = y.final) &&
    (decide (x.terrestrialParticipation > y.terrestrialParticipation) ||
     (decide (x.terrestrialParticipation = y.terrestrialParticipation) &&
       (decide (x.a1 > y.a1) || (decide (x.a1 = y.a1) && decide (x.b11 > y.b11))))))

/-- After all tie-breakers two candidacies may still be level: neither ranks above the other. -/
theorem tie_may_survive (k : RankKey) : ranksAbove k k = false := by
  simp [ranksAbove]

/-- Source: Portaria 207-A/2008 [anexo] art. 13 n.ºs 8 e 9 (vigor 1900-01-01). Latest day of ERC's deliberation on
criterion b: committee sends within 5 working days of the admission deliberation, ERC answers within 20 of receipt. -/
def ercCriterionBBy (admissionDeliberation : WD) : WD := admissionDeliberation + 5 + 20

/-! ## Art. 15 — Decisão final -/

/-- Source: Portaria 207-A/2008 [anexo] art. 15 n.ºs 1 e 2 (vigor 1900-01-01). End of the period for the final report:
40 working days from the close of the public act or of the supplement period, plus any exceptional extension. -/
def appraisalEnd (publicActClose : WD) (supplementEnd : Option WD) (extension : Nat) : WD :=
  (match supplementEnd with | some s => s | none => publicActClose) + 40 + extension

/-- Source: Portaria 207-A/2008 [anexo] art. 15 n.º 3 (vigor 1900-01-01). Homologation within 10 working days, after
the prior hearing of the interested parties. -/
def homologationValid (proposal homologated : WD) (priorHearing : Bool) : Bool :=
  priorHearing && decide (homologated ≤ proposal + 10)

/-! ## Art. 16 — Caução definitiva -/

/-- Source: Portaria 207-A/2008 [anexo] art. 16 n.º 1 (vigor 1900-01-01). Definitive caução of 2 500 000 EUR. -/
def definitiveCaution : Cents := euro 2500000

/-- Source: Portaria 207-A/2008 [anexo] art. 16 n.º 1 (vigor 1900-01-01). The reinforcement is the difference to the
provisional caução, due within 10 working days of receipt of the award communication. -/
def reinforcement : Cents := definitiveCaution - provisionalCaution

def reinforcementOnTime (received done : WD) : Bool := decide (done ≤ received + 10)

theorem reinforcement_value : reinforcement = euro 1750000 := by decide

/-- Source: Portaria 207-A/2008 [anexo] art. 16 n.º 2 (vigor 1900-01-01). Latest end of the definitive caução: 42
months, read from the reinforcement. -/
def cautionMaxEnd (reinforcedOn : Date) : Date := addMonths reinforcedOn 42

/-- Source: Portaria 207-A/2008 [anexo] art. 16 n.º 2 (vigor 1900-01-01). Amount still held at `t`: released in
proportion to the coverage phasing fulfilled (input, milli-percent), nothing after the 42 months. -/
def cautionHeld (reinforcedOn t : Date) (fulfilled : Rate) : Int :=
  if t < cautionMaxEnd reinforcedOn then
    (definitiveCaution * (100000 - max 0 (min 100000 fulfilled))) / 100000
  else 0

/-! ## Art. 17 — Emissão dos títulos -/

/-- Source: Portaria 207-A/2008 [anexo] art. 17 n.ºs 1 e 2 (vigor 1900-01-01). Titles issued within 25 working days of
the reinforcement; ERC's title also needs compliance with art. 11 n.º 5 of the Lei da Televisão (input). -/
def anacomTitleOnTime (reinforced issued : WD) : Bool := decide (reinforced ≤ issued) && decide (issued ≤ reinforced + 25)

def ercTitleOnTime (reinforced lawTvCompliance issued : WD) : Bool :=
  decide (max reinforced lawTvCompliance ≤ issued) && decide (issued ≤ max reinforced lawTvCompliance + 25)

/-- Source: Portaria 207-A/2008 [anexo] art. 17 n.ºs 4 e 5 (vigor 1900-01-01). When the winner fails to reinforce
without justified reason, the next proposal in the ranking that meets the conditions is homologated (revoking the
earlier award). `ranking` is the list after the winner, best first. -/
def fallbackAwardee {α : Type} (winnerReinforced justified : Bool) (ranking : List α) (meets : α → Bool) :
    Option α :=
  if winnerReinforced || justified then none else ranking.find? meets

/-! ## Art. 18 — Obrigações do titular -/

/-- Source: Portaria 207-A/2008 [anexo] art. 18 n.º 2 (vigor 1900-01-01). Final coverage 75 % unless the winning
proposal committed to more. -/
def requiredCoverage (committed : Rate) : Rate := max 75000 committed

inductive Mux | B | C | D | E | F
  deriving DecidableEq, Repr

/-- Source: Portaria 207-A/2008 [anexo] art. 18 n.º 2 (vigor 1900-01-01). B and C: national population with balanced
distribution over districts and Autonomous Regions; D, E, F: population of the annexed area. -/
def coverageMet (mx : Mux) (committed achieved : Rate) (balanced : Bool) : Bool :=
  decide (achieved ≥ requiredCoverage committed) &&
  match mx with | .B | .C => balanced | _ => true

/-- Source: Portaria 207-A/2008 [anexo] art. 18 n.º 2 (vigor 1900-01-01). Final coverage due 42 months after title
issue. -/
def coverageDue (titlesIssued : Date) : Date := addMonths titlesIssued 42

/-- Source: Portaria 207-A/2008 [anexo] art. 18 n.º 3 (vigor 1900-01-01). A change of capital composition or ownership
during the interdiction of art. 3 n.º 3 needs prior authorisation of ICP-ANACOM and ERC. -/
def capitalChangeLawful (interdictionInForce anacomAuth ercAuth : Bool) : Bool :=
  !interdictionInForce || (anacomAuth && ercAuth)

/-- Finding (depends on the reading): with the 42 months of the definitive caução counted from the
reinforcement, it lapses at or before the final coverage date (titles follow the reinforcement). -/
theorem caucao_ends_no_later_than_coverage_due (r t : Date)
    (hr1 : 1 ≤ r.m) (hr2 : r.m ≤ 12) (ht1 : 1 ≤ t.m) (ht2 : t.m ≤ 12)
    (hrd : r.d ≤ 31) (htd : t.d ≤ 31) (h : r ≤ t) : cautionMaxEnd r ≤ coverageDue t :=
  addMonths_mono r t 42 hr1 hr2 ht1 ht2 hrd htd h

/-- Concrete case, in the same reading: reinforcement on 2008-10-01, titles on 2008-11-05 (within 25
working days): the caução ends 2012-04-01, before the coverage date 2012-05-05, and nothing is held
on the day coverage is due. -/
theorem caucao_lapses_before_coverage_example :
    cautionMaxEnd ⟨2008, 10, 1⟩ < coverageDue ⟨2008, 11, 5⟩ ∧
    cautionHeld ⟨2008, 10, 1⟩ (coverageDue ⟨2008, 11, 5⟩) 0 = 0 := by
  decide

/-! ## Art. 19 — Prazo dos títulos -/

/-- Source: Portaria 207-A/2008 [anexo] art. 19 n.ºs 1 e 2 (vigor 1900-01-01). Both titles last 15 years (renewable
under Lei 5/2004 and, for the distributor licence, for equal periods). -/
def titleExpiry (issued : Date) : Date := addMonths issued 180

/-- The coverage date falls inside the 15-year title. -/
theorem coverage_within_title (t : Date) (hd : t.d ≤ 31) :
    coverageDue t < titleExpiry t := by
  show (addMonths t 42).key < (addMonths t 180).key
  unfold addMonths Date.key
  simp only
  generalize Date.daysInMonth _ _ = D1
  generalize Date.daysInMonth _ _ = D2
  omega

end Law.Acts.Portaria_207_A_2008.P007
