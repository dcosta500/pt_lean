import Law.Common
import Law.Prazos.Counting

/-!
# DL 3/2004 — CIRVER licensing (hazardous-waste recovery centres), batch 013

## Articles formalized ([corpo])
3 i) (armazenagem ≤ 18 months), 10 (candidate form, capital ≥ max(10 % of investment, 2 500 000 €), groupings),
20 (written hearing, 10 days), 24 (clarifications, ≥ 5 days, exclusion), 25 (date of acts, 5-day confirmation,
justo impedimento), 28 (opening committee: full quorum, majority, no abstentions), 34 (≥ 40-day submission
period), 37 (provisional caução 50 000 €, valuation of securities, release / forfeiture), 40 (public act at 10h of
the next business day, ≤ 3 representatives, ≤ 2 business days to cure, exclusion grounds), 41 (conditional
admission, ≥ 2 days), 43 (technical capacity ≥ 50 000 t in 5 years, hearing period = art. 20), 44 (analysis
committee 5 + 5, ≤ 1/3 from the opening committee), 45 (quorum > 2/3, casting vote), 50 (3-year maintenance,
tacit 6-month extensions), 51 (rubric by majority, conditional admission ≤ 15 days, exclusion), 60 (installation
caução 10 %), 61 (exploration caução 3 %, use and refund), 63 (caducidade, 10 working days, 30 days),
65 (preconditions of the two alvarás, 30 / 80 / 60-day periods, provisional operation), 68 (licence terms, one
≤ 1-year extension, 5-year renewals), 69 (renewal request ≥ 1 year ahead, ≤ half of 10 years, 3-month decision),
71 (subjective change: prior authorisation, 30 days, caução reinforcement), 74 (project changes after 2 years,
60 days), 75 (adjustments: 30-day call-in, effective after 45 days).

## Modelling choices and readings
* Money in cents, rates in milli-percent (`Law.Common`); percentages kept exact with `Law.scaled`.
* Periods: art. 22 n.º 1 says «Com excepção do disposto no número seguinte, os prazos estabelecidos
  no presente diploma contam-se nos termos do artigo 72.º do Código do Procedimento Administrativo».
  Under that article (CPA of 1991, DL 442/1991; now art. 87 of the CPA of 2015, with the same rules)
  the day of the event is not counted, the period «suspende-se nos sábados, domingos e feriados» and
  an end on a day when the service is closed passes to the next working day (`Law.Prazos.cpaEnd`).
  Days are day numbers (`Date.toDays`) and `C : Cal` is any calendar.
* Art. 22 n.º 2: the periods «para a apresentação de candidaturas e de projectos e para a manutenção
  dos projectos apresentados não se suspendem nos sábados, domingos e feriados». The 40 days of art.
  34 and the maintenance of art. 50, with the eight days before its end, are therefore continuous.
  The other reading of those eight days (art. 50 n.º 2): opposing the extension is an act of the
  candidate and not the maintenance itself, so by n.º 1 they would be eight working days and an
  opposition lodged a few days earlier would also count.
  The periods to complete or adapt what was already presented (arts. 41, 51 n.º 5 and 63 n.º 3) are
  not for the presentation itself, so n.º 1 is applied to them; a wide reading of n.º 2 would make
  them continuous.
* Where a definition only takes or gives a number of days (arts. 20, 24, 41, 43, 51, 65, 71, 74),
  they are days counted under art. 22 n.º 1. The 45 days of art. 75 n.º 3 are the time after which
  the communication has effect: they are counted likewise, without the transfer of the end, which is
  for acts before a service.
* Periods in months or years are month counts. Those over six months include weekends and holidays
  (CPA art. 72 n.º 2). For the three months of art. 69 n.º 2 the CPA would also suspend the count on
  those days, but it does not say how in a period of months; the month count gives the earliest end.
  A month count cannot show the transfer of an end that falls on a closed day: the period may then
  end up to the next working day.
* Judgment calls (justo impedimento, "manifesta impossibilidade", supervening facts recognised as justifying,
  "meros ajustamentos", "falhas de pormenor") are `Bool` inputs.
* Art. 37 n.º 5 / 60 n.º 6: securities are worth their nominal value unless the 3-month average quotation is
  below par, then 90 % of that average × nominal. Quotations are in milli-percent of par (par = 100000);
  values are returned ×10¹⁰ to stay exact (`securitiesValue`).
* Art. 50 n.º 2 "não se opuserem … dentro dos oito dias anteriores ao termo": main reading (`project50Extended`)
  = only an opposition lodged in that 8-day window prevents extension; the alternative (any opposition up to the
  term) is `project50ExtendedAny`; `project50_readings_differ` shows an early opposition separates them.
* Art. 63 n.º 1 b) "no prazo de três anos" has no stated start; the months elapsed are an input.
* Art. 69 n.º 2 counts the decision period from receipt of the plan of art. 68 n.º 3 b); art. 68 n.º 3 and 69
  n.º 1 are read cumulatively (`renewalAdmissible`).

## Notes (not findings)
* Art. 60 n.º 4 (deposit "à ordem da entidade coordenadora") vs n.º 5 (guarantee "à ordem do INR"): the same
  body, since art. 7 n.º 1 makes the INR the entidade coordenadora.
* Art. 40 n.º 3 e) (≤ 2 business days to cure omissions) and art. 41 (≥ 2 days for missing art. 36
  documents) can be met together: two days counted under art. 22 n.º 1 are two business days, if the
  service is open on the last one (`cure_periods_compatible`).
* Art. 68 n.º 3 fixes renewals "por períodos de cinco anos"; art. 69 n.º 1 allows "não superior a metade" of
  10 years: the 68 period is exactly the 69 ceiling (`renewal68_is_69_max`). Art. 68 n.º 3 b) asks for the plan
  ≥ 6 months ahead, art. 69 n.º 1 for the request ≥ 1 year ahead: different documents, read cumulatively.
* Art. 37 n.º 5 has a cliff at par: a 3-month average of 99,999 % values a security at under 90 % of nominal,
  par at 100 %, and an average above par is ignored (`securities_cliff_at_par`, `securities_premium_ignored`).
* Art. 28: with the 3 members of art. 27 n.º 1, full quorum and no abstentions, a tie is impossible
  (`abertura_no_tie`); art. 45 needs the casting vote because 4 of 5 is a quorum (`analise_quorum_iff`,
  `analise_tie_possible`).
* Art. 75 vs art. 74 n.º 1: whether "meros ajustamentos" escape the 2-year bar is not stated (art. 74 n.º 3 says
  "sem prejuízo do disposto no artigo seguinte"); we apply the bar only to art. 74 changes. A call-in after the
  30 days of art. 75 n.º 2 is read as not blocking the 45-day effect.

## Findings
* Art. 37 n.ºs 6 b) and 7: depends on the reading. The caução can be withdrawn when «Não tenha sido
  atribuída licença ao candidato», and n.º 7 «Implica a perda da caução» in the cases of a) to d),
  among them the candidacy that is not admitted, the exclusion of the candidate and the withdrawal
  of the candidacy.
  - n.º 6 b) covers every candidate without a licence: those three cases are in both numbers
    (`caucao37_conflict`).
  - n.º 7 is the special rule for its cases, and n.º 6 b) is for whoever reached the end of the
    procedure without a licence. No defect (`caucao37Resolved`, `caucao37_resolved_disjoint`).

## Left out
Art. 3 other definitions (classificatory, no decidable threshold), the content of art. 36 / 49 documents,
art. 43 n.º 2-3 (weighting left to the programme), the reporting duties of art. 43 n.º 6-9 and art. 71 n.º 2-5,
the regimes of DL 69/2000, DL 194/2000, DL 164/2001 and the RJUE beyond the preconditions art. 65 lists.
-/

namespace Law.Acts.DL_3_2004.P013

open Law
open Law.Prazos (Cal cpaEnd addC)

/-! ## Art. 3 i) — armazenagem -/

/-- Source: DL 3/2004 [corpo] art. 3 i) (vigor 1900-01-01). Maximum duration of storage (armazenagem), in months. -/
def armazenagemMaxMonths : Nat := 18

/-- Source: DL 3/2004 [corpo] art. 3 i) (vigor 1900-01-01). A deposit is «armazenagem» only if temporary and
controlled, before treatment/recovery/disposal, and for at most 18 months. -/
def isArmazenagem (temporaryControlled beforeTreatment : Bool) (months : Nat) : Bool :=
  temporaryControlled && beforeTreatment && decide (months ≤ armazenagemMaxMonths)

/-! ## Art. 10 — candidates -/

/-- Source: DL 3/2004 [corpo] art. 10 n.º 2 c) (vigor 1900-01-01). Absolute capital floor, 2 500 000 € in cents. -/
def capitalFloor : Cents := 250000000

/-- Source: DL 3/2004 [corpo] art. 10 n.º 2 c) (vigor 1900-01-01). Capital share of the proposed investment, 10 %. -/
def capitalShare : Rate := 10000

/-- Source: DL 3/2004 [corpo] art. 10 n.º 2 c) (vigor 1900-01-01). Capital ≥ 10 % of investment and ≥ 2 500 000 €. -/
def capitalSufficient (investment capital : Cents) : Bool :=
  decide (scaled investment capitalShare ≤ capital * 100000) && decide (capitalFloor ≤ capital)

/-- A commercial company in a candidacy (art. 10 n.º 2 a)–d)). `capital` is the share capital (for a member
of a grouping: the capital allocated to the construction of the CIRVER, n.º 3). -/
structure Company where
  regular : Bool
  compatibleObject : Bool
  capital : Cents
  fullyPaid : Bool
  accountsOk : Bool
  deriving Repr

/-- Source: DL 3/2004 [corpo] art. 10 n.º 1, n.º 2 (vigor 1900-01-01). A single commercial company qualifies
iff a)–d) hold, with share capital fully subscribed and paid up. -/
def singleEligible (investment : Cents) (c : Company) : Bool :=
  c.regular && c.compatibleObject && capitalSufficient investment c.capital && c.fullyPaid && c.accountsOk

/-- Source: DL 3/2004 [corpo] art. 10 n.º 3 (vigor 1900-01-01). Grouping: a) and d) (and full payment) for each
company, b) for at least one, c) on the sum of the capital allocated to the construction. -/
def groupEligible (investment : Cents) (cs : List Company) : Bool :=
  !cs.isEmpty && cs.all (fun c => c.regular && c.fullyPaid && c.accountsOk) &&
    cs.any (·.compatibleObject) && capitalSufficient investment (cs.map (·.capital)).sum

/-- Source: DL 3/2004 [corpo] art. 10 n.º 5 (vigor 1900-01-01). Substitution of the candidate or of a member is
barred after the act of admission of the candidacies. -/
def substitutionAllowed (afterAdmission : Bool) : Bool := !afterAdmission

/-- Up to an investment of 25 000 000 € the 2 500 000 € floor is the only binding capital test. -/
theorem capital_floor_binds (inv cap : Cents) (h0 : 0 ≤ inv) (h : inv ≤ 2500000000) :
    capitalSufficient inv cap = decide (capitalFloor ≤ cap) := by
  unfold capitalSufficient scaled capitalShare capitalFloor
  unfold Cents at *
  by_cases hc : (250000000 : Int) ≤ cap
  · have : inv * 10000 ≤ cap * 100000 := by omega
    simp [this, hc]
  · simp [hc]

/-- Two companies of 1 500 000 € each fail alone but qualify together for a 20 000 000 € investment. -/
theorem grouping_sums_capital :
    let a : Company := ⟨true, true, 150000000, true, true⟩
    let b : Company := ⟨true, false, 150000000, true, true⟩
    singleEligible 2000000000 a = false ∧ groupEligible 2000000000 [a, b] = true := by
  decide

/-! ## Art. 20 — written hearing -/

/-- Source: DL 3/2004 [corpo] art. 20 n.º 2 (vigor 1900-01-01). Days to answer the draft decision. -/
def hearingDays : Nat := 10

/-- Source: DL 3/2004 [corpo] art. 20 n.º 1 (vigor 1900-01-01). Exclusion decisions not taken in a public act
require a prior written hearing. -/
def hearingRequired (isExclusion inPublicAct : Bool) : Bool := isExclusion && !inPublicAct

/-- Source: DL 3/2004 [corpo] art. 20 n.º 2, with art. 22 n.º 1 (vigor 1900-01-01). An answer is
timely if given from the notification of the draft decision to the 10th day after it. -/
def hearingTimely (C : Cal) (notified answer : Nat) : Bool :=
  decide (notified ≤ answer) && decide (answer ≤ cpaEnd C false notified hearingDays)

/-! ## Art. 24 — clarifications -/

/-- Source: DL 3/2004 [corpo] art. 24 n.º 2 (vigor 1900-01-01). Minimum period for clarifications, in days. -/
def clarifMinDays : Nat := 5

/-- Source: DL 3/2004 [corpo] art. 24 n.º 2, n.º 3 (vigor 1900-01-01). The period fixed in the request must be
≥ 5 days. -/
def clarifPeriodValid (fixedDays : Nat) : Bool := decide (clarifMinDays ≤ fixedDays)

/-- Source: DL 3/2004 [corpo] art. 24 n.º 4, with art. 22 n.º 1 (vigor 1900-01-01). A candidate not
answering within the fixed period is excluded. -/
def clarifExcluded (C : Cal) (requested fixedDays : Nat) (answer : Option Nat) : Bool :=
  match answer with
  | none => true
  | some d => decide (cpaEnd C false requested fixedDays < d)

/-! ## Art. 25 — date of procedural acts -/

inductive Means | personal | registeredMail | other
  deriving DecidableEq, Repr

/-- Source: DL 3/2004 [corpo] art. 25 n.º 1, n.º 2, with art. 22 n.º 1 (vigor 1900-01-01). The act
dates from entry of the documents; if not by personal delivery or registered mail it must be
confirmed by one of these within 5 days or is inexistent. -/
def actExists (C : Cal) (m : Means) (entry : Nat) (confirmation : Option Nat) : Bool :=
  match m with
  | .personal | .registeredMail => true
  | .other => match confirmation with
    | none => false
    | some c => decide (entry ≤ c ∧ c ≤ cpaEnd C false entry 5)

inductive DelayCause | postalDelay | transmissionError | otherCause
  deriving DecidableEq, Repr

/-- Source: DL 3/2004 [corpo] art. 25 n.º 3, n.º 4 (vigor 1900-01-01). A missed period is excused only by justo
impedimento, and postal delay or fax/electronic transmission error never qualifies. -/
def delayExcused (cause : DelayCause) (justoImpedimento : Bool) : Bool :=
  match cause with
  | .postalDelay | .transmissionError => false
  | .otherCause => justoImpedimento

/-! ## Art. 28 / 45 — committees -/

/-- Source: DL 3/2004 [corpo] art. 27 n.º 1 (vigor 1900-01-01). Effective members of the opening committee. -/
def aberturaMembers : Nat := 3

/-- Source: DL 3/2004 [corpo] art. 28 n.º 2 (vigor 1900-01-01). The opening committee meets only with all its
members in office present. -/
def aberturaQuorum (inOffice present : Nat) : Bool := decide (present = inOffice)

/-- Source: DL 3/2004 [corpo] art. 28 n.º 4 (vigor 1900-01-01). Majority of votes, abstentions not admitted:
all present vote and the motion passes iff votes for exceed votes against. -/
def aberturaDecides (present yes no : Nat) : Option Bool :=
  if yes + no ≠ present then none else if yes > no then some true else if no > yes then some false else none

/-- With the full 3-member opening committee and no abstentions every deliberation is decided. -/
theorem abertura_no_tie (yes no : Nat) (h : yes + no = aberturaMembers) :
    (aberturaDecides aberturaMembers yes no).isSome := by
  unfold aberturaDecides aberturaMembers at *
  by_cases h1 : yes > no
  · simp [h, h1]
  · have : no > yes := by omega
    simp [h, h1, this]

/-- Source: DL 3/2004 [corpo] art. 44 n.º 1 (vigor 1900-01-01). Effective (and substitute) members of the
analysis committee. -/
def analiseMembers : Nat := 5

/-- Source: DL 3/2004 [corpo] art. 44 n.º 4 (vigor 1900-01-01). At most one third of the analysis committee may
come from the opening committee, save duly justified manifest impossibility. -/
def analiseCompositionOk (fromAbertura : Nat) (manifestImpossibility : Bool) : Bool :=
  manifestImpossibility || decide (3 * fromAbertura ≤ analiseMembers)

/-- Without the impossibility clause at most one member may come from the opening committee. -/
theorem analise_at_most_one (k : Nat) : analiseCompositionOk k false = true ↔ k ≤ 1 := by
  unfold analiseCompositionOk analiseMembers; simp; omega

/-- Source: DL 3/2004 [corpo] art. 45 n.º 2 (vigor 1900-01-01). Quorum: more than two thirds of the members in
office present. -/
def analiseQuorum (inOffice present : Nat) : Bool := decide (2 * inOffice < 3 * present)

/-- Source: DL 3/2004 [corpo] art. 45 n.º 4, n.º 5 (vigor 1900-01-01). Majority, no abstentions, president's
casting vote on a tie. -/
def analiseDecides (present yes no : Nat) (presidentFor : Bool) : Option Bool :=
  if yes + no ≠ present then none
  else if yes > no then some true else if no > yes then some false else some presidentFor

theorem analise_quorum_iff (p : Nat) : analiseQuorum analiseMembers p = true ↔ 4 ≤ p := by
  unfold analiseQuorum analiseMembers; simp; omega

/-- A quorate 4-member sitting can split 2–2: the casting vote is not idle. -/
theorem analise_tie_possible :
    analiseQuorum analiseMembers 4 = true ∧ analiseDecides 4 2 2 false = some false := by decide

/-! ## Art. 34 / 40 / 41 — candidacies and public act -/

/-- Source: DL 3/2004 [corpo] art. 34 n.º 2, with art. 22 n.º 2 (vigor 1900-01-01). The submission
period must end ≥ 40 continuous days after the notice is sent for publication. -/
def submissionPeriodValid (sentForPublication periodEnd : Nat) : Bool :=
  decide (sentForPublication + 40 ≤ periodEnd)

/-- Source: DL 3/2004 [corpo] art. 40 n.º 1 (vigor 1900-01-01). Day of the public act: first business day after
the end of the submission period (at 10h, `publicActHour`). -/
def publicActDay (C : Cal) (periodEnd : Nat) : Nat := Law.Prazos.next C.biz periodEnd

/-- Source: DL 3/2004 [corpo] art. 40 n.º 1 (vigor 1900-01-01). Hour of the public act. -/
def publicActHour : Nat := 10

/-- Source: DL 3/2004 [corpo] art. 40 n.º 2 (vigor 1900-01-01); art. 51 n.º 2. At most three accredited
representatives per candidate may intervene in a public act. -/
def representativesOk (n : Nat) (accredited : Bool) : Bool := accredited && decide (n ≤ 3)

/-- Source: DL 3/2004 [corpo] art. 40 n.º 3 e), with art. 22 n.º 1 (vigor 1900-01-01). The cure
period granted is at most two business days after the act. -/
def curePeriodValid (C : Cal) (act deadline : Nat) : Bool :=
  decide (act < deadline ∧ deadline ≤ addC C.biz act 2)

/-- Source: DL 3/2004 [corpo] art. 40 n.º 5 (vigor 1900-01-01). Grounds for exclusion of a candidacy. -/
def candidacyExcluded (late impediment12 fails10or11 hintsProject : Bool) : Bool :=
  late || impediment12 || fails10or11 || hintsProject

/-- Source: DL 3/2004 [corpo] art. 41 (vigor 1900-01-01). Conditional admission: missing art. 36 documents must
be supplied in a period ≥ 2 days; otherwise exclusion. -/
def conditionalPeriodValid41 (fixedDays : Nat) : Bool := decide (2 ≤ fixedDays)

/-- Source: DL 3/2004 [corpo] art. 41, with art. 22 n.º 1 (vigor 1900-01-01). Exclusion of a
conditionally admitted candidate. -/
def conditionalExcluded41 (C : Cal) (start fixedDays : Nat) (delivered : Option Nat) : Bool :=
  match delivered with
  | none => true
  | some d => decide (cpaEnd C false start fixedDays < d)

/-- A period of two days, the minimum of art. 41, ends within the two business days of art. 40 n.º 3
e) when the service is open on the second one. -/
theorem cure_periods_compatible (C : Cal) (act : Nat) (h : C.opn (addC C.biz act 2) = true) :
    conditionalPeriodValid41 2 = true ∧
    curePeriodValid C act (cpaEnd C false act 2) = true := by
  have hge := Law.Prazos.addC_ge C.biz act 2
  simp only [curePeriodValid, conditionalPeriodValid41, cpaEnd, decide_eq_true_eq,
    Bool.false_eq_true, if_false]
  rw [Law.Prazos.roll_self _ _ h]
  omega

/-! ## Art. 37 / 60 / 61 — cauções -/

/-- Source: DL 3/2004 [corpo] art. 37 n.º 1 (vigor 1900-01-01). Provisional caução, 50 000 € in cents. -/
def provisionalCaucao : Cents := 5000000

/-- Source: DL 3/2004 [corpo] art. 37 n.º 5 (vigor 1900-01-01); art. 60 n.º 6, art. 61 n.º 6. Value of
securities, ×10¹⁰: nominal, unless the 3-month average quotation (milli-percent of par) is below par, then 90 %
of that average. -/
def securitiesValue (nominal : Cents) (avgQuote : Rate) : Int :=
  if avgQuote < 100000 then nominal * avgQuote * 90000 else nominal * 10000000000

theorem securities_cliff_at_par (n : Cents) (h : 0 < n) :
    10 * securitiesValue n 99999 < 9 * securitiesValue n 100000 := by
  unfold securitiesValue; unfold Cents at *
  have h1 : (99999 : Int) < 100000 := by decide
  have h2 : ¬ ((100000 : Int) < 100000) := by decide
  rw [if_pos h1, if_neg h2]; omega

theorem securities_premium_ignored (n : Cents) (q : Rate) (h : 100000 ≤ q) :
    securitiesValue n q = securitiesValue n 100000 := by
  unfold securitiesValue; unfold Rate at *
  have h1 : ¬ q < 100000 := by omega
  have h2 : ¬ ((100000 : Int) < 100000) := by decide
  rw [if_neg h1, if_neg h2]

/-- How a candidate's participation ended (art. 37 n.º 6-8). -/
inductive Fate
  | candidacyNotAdmitted | candidateExcluded | notSelected | projectNotPresented | projectNotAdmitted
  | withdrew | notLicensed | contestAnnulled | caducity63_1b | licensed
  deriving DecidableEq, Repr

def Fate.hasLicence : Fate → Bool
  | .licensed | .caducity63_1b => true
  | _ => false

/-- Source: DL 3/2004 [corpo] art. 37 n.º 6 (vigor 1900-01-01). Grounds on which the caução may be withdrawn,
read literally. -/
def caucao37Withdrawable (f : Fate) : Bool :=
  f == .projectNotAdmitted || !f.hasLicence || f == .contestAnnulled || f == .caducity63_1b

/-- Source: DL 3/2004 [corpo] art. 37 n.º 7 (vigor 1900-01-01). Grounds of forfeiture of the caução. -/
def caucao37Forfeited (f : Fate) : Bool :=
  f == .candidacyNotAdmitted || f == .candidateExcluded || f == .projectNotPresented || f == .withdrew

/-- Finding that depends on the reading: if n.º 6 b) covers every candidate without a licence, those
not admitted, excluded or withdrawn fall under both n.º 6 b) and n.º 7. If n.º 7 is the special
rule, there is no defect (`caucao37Resolved`). -/
theorem caucao37_conflict :
    (caucao37Withdrawable .candidacyNotAdmitted && caucao37Forfeited .candidacyNotAdmitted) = true ∧
    (caucao37Withdrawable .candidateExcluded && caucao37Forfeited .candidateExcluded) = true ∧
    (caucao37Withdrawable .withdrew && caucao37Forfeited .withdrew) = true := by decide

/-- Source: DL 3/2004 [corpo] art. 37 n.º 6, n.º 7 (vigor 1900-01-01). Lex specialis reading: forfeiture prevails. -/
def caucao37Resolved (f : Fate) : Bool := caucao37Withdrawable f && !caucao37Forfeited f

theorem caucao37_resolved_disjoint (f : Fate) :
    !(caucao37Resolved f && caucao37Forfeited f) = true := by cases f <;> decide

/-- Source: DL 3/2004 [corpo] art. 37 n.º 8 (vigor 1900-01-01). For selected candidates the provisional caução is
returned only after the installation caução of art. 60 is given. -/
def provisionalReturnedForSelected (installationCaucaoGiven : Bool) : Bool := installationCaucaoGiven

/-- Source: DL 3/2004 [corpo] art. 60 n.º 3 (vigor 1900-01-01). Installation caução: 10 % of the global value of
the installation in the budget (×10⁵, exact). -/
def installationCaucao (installationValue : Cents) : Int := scaled installationValue 10000

/-- Source: DL 3/2004 [corpo] art. 60 n.º 7 (vigor 1900-01-01). Forfeiture: caducity of the licensing or
cassation of the alvará. -/
def installationForfeited (caducity cassation : Bool) : Bool := caducity || cassation

/-- Source: DL 3/2004 [corpo] art. 60 n.º 8 (vigor 1900-01-01). Release after the inspection of art. 65 n.º 10
with a report free of conditions or reservations. -/
def installationReleasable (inspected reportClean : Bool) : Bool := inspected && reportClean

/-- Source: DL 3/2004 [corpo] art. 61 n.º 3 (vigor 1900-01-01). Exploration caução: 3 % of the average annual
billing in the feasibility study (×10⁵, exact). -/
def explorationCaucao (avgAnnualBilling : Cents) : Int := scaled avgAnnualBilling 3000

/-- Source: DL 3/2004 [corpo] art. 61 n.º 4, n.º 5 (vigor 1900-01-01). At the end of the licence: full refund if
all obligations met; otherwise the coordinator uses what is needed and returns the rest. -/
def explorationRefund (caucao remedyCost : Int) (allObligationsMet : Bool) : Int :=
  if allObligationsMet then caucao else max 0 (caucao - remedyCost)

theorem explorationRefund_le (c r : Int) (b : Bool) (hc : 0 ≤ c) (hr : 0 ≤ r) :
    0 ≤ explorationRefund c r b ∧ explorationRefund c r b ≤ c := by
  unfold explorationRefund; cases b <;> simp <;> omega

/-! ## Art. 43 / 44 — selection -/

/-- Source: DL 3/2004 [corpo] art. 43 n.º 4 (vigor 1900-01-01). Technical capacity: the candidate or a member
treated ≥ 50 000 t of hazardous waste in the last five years. -/
def technicalCapacity (tonnesLast5YearsPerMember : List Nat) : Bool :=
  tonnesLast5YearsPerMember.any (fun t => decide (50000 ≤ t))

/-- Source: DL 3/2004 [corpo] art. 43 n.º 4, n.º 5 (vigor 1900-01-01). For groupings, the qualifying company must
also declare it will not abandon the technical operation. -/
def technicalCapacityOk (isGrouping declaration : Bool) (tonnes : List Nat) : Bool :=
  technicalCapacity tonnes && (!isGrouping || declaration)

/-- Source: DL 3/2004 [corpo] art. 43 n.º 7 (vigor 1900-01-01). Period to comment on the provisional report: that
of art. 20 n.º 2. -/
def provisionalReportDays : Nat := hearingDays

/-- Tonnage does not add up across members: two members with 30 000 t each do not qualify. -/
theorem capacity_not_summed : technicalCapacity [30000, 30000] = false := by decide

/-! ## Art. 50 / 51 — projects -/

/-- Source: DL 3/2004 [corpo] art. 50 n.º 1, n.º 2 (vigor 1900-01-01). Months the project must be maintained after
`k` tacit extensions: 3 years plus 6 months each. -/
def projectMaintenanceMonths (k : Nat) : Nat := 36 + 6 * k

/-- Source: DL 3/2004 [corpo] art. 50 n.º 2, with art. 22 n.º 2 (vigor 1900-01-01). Tacit extension
unless the candidate opposes within the 8 continuous days before the term (main reading: an
opposition outside that window does not count). -/
def project50Extended (term : Nat) (opposition : Option Nat) : Bool :=
  match opposition with
  | none => true
  | some d => !decide (term ≤ d + 8 ∧ d ≤ term)

/-- Source: DL 3/2004 [corpo] art. 50 n.º 2 (vigor 1900-01-01). Alternative reading: any opposition up to the
term prevents the extension. -/
def project50ExtendedAny (term : Nat) (opposition : Option Nat) : Bool :=
  match opposition with
  | none => true
  | some d => !decide (d ≤ term)

theorem project50_readings_differ :
    project50Extended 100 (some 80) = true ∧ project50ExtendedAny 100 (some 80) = false := by decide

/-- Source: DL 3/2004 [corpo] art. 51 n.º 1 (vigor 1900-01-01). Documents are rubricated by the majority of the
analysis committee members. -/
def rubricOk (signers : Nat) : Bool := decide (analiseMembers < 2 * signers)

/-- Source: DL 3/2004 [corpo] art. 51 n.º 4 (vigor 1900-01-01). Exclusion of projects: late or not compliant with
art. 49. -/
def projectExcluded (late failsArt49 : Bool) : Bool := late || failsArt49

/-- Source: DL 3/2004 [corpo] art. 51 n.º 5 (vigor 1900-01-01). Period for missing elements: at most 15 days;
failure means exclusion. -/
def projectConditionalValid (fixedDays : Nat) : Bool := decide (fixedDays ≤ 15)

/-- Source: DL 3/2004 [corpo] art. 51 n.º 5, with art. 22 n.º 1 (vigor 1900-01-01). Exclusion of a
conditionally admitted project. -/
def projectConditionalExcluded (C : Cal) (start fixedDays : Nat) (delivered : Option Nat) : Bool :=
  match delivered with
  | none => true
  | some d => decide (cpaEnd C false start fixedDays < d)

/-! ## Art. 63 — caducidade -/

/-- Source: DL 3/2004 [corpo] art. 63 n.º 1 (vigor 1900-01-01). Licensing lapses on unpaid art. 96 fees, on the
art. 65 authorisations not obtained within three years, or on lapse of the municipal building permit. -/
def licensingLapses (feesUnpaidInTime : Bool) (monthsElapsed : Nat) (authorisationsObtained : Bool)
    (municipalLapsed : Bool) : Bool :=
  feesUnpaidInTime || (!authorisationsObtained && decide (36 ≤ monthsElapsed)) || municipalLapsed

/-- Source: DL 3/2004 [corpo] art. 63 n.º 2, with art. 22 n.º 1 (vigor 1900-01-01). Deadline for the
new licensing proposal: 10 business days. -/
def newProposalDeadline (C : Cal) (returned : Nat) : Nat := cpaEnd C false returned 10

/-- Source: DL 3/2004 [corpo] art. 63 n.º 3, n.º 4, with art. 22 n.º 1 (vigor 1900-01-01). A
re-invited project stays in only if it is conformed within 30 days of the invitation and changed
only to meet later legislation.

That a change from before the invitation does not count is a reading: n.º 3 has the candidates
«convidados a, no prazo de 30 dias, conformarem os respectivos projectos», so the changes that n.º 4
allows are those made on that invitation. -/
def reinvitedProjectAdmissible (C : Cal) (invited conformed : Nat) (onlyLegalChanges : Bool) :
    Bool :=
  onlyLegalChanges && decide (invited ≤ conformed) &&
    decide (conformed ≤ cpaEnd C false invited 30)

/-! ## Art. 65 — alvarás -/

/-- Source: DL 3/2004 [corpo] art. 65 n.º 5 (vigor 2006-09-10). Days for the regional economy directorate's
opinion. -/
def economyOpinionDays : Nat := 30

/-- Source: DL 3/2004 [corpo] art. 65 n.º 7 (vigor 2006-09-10). Days for the environmental impact declaration. -/
def diaDays : Nat := 80

/-- Source: DL 3/2004 [corpo] art. 65 n.º 8 (vigor 2006-09-10). Days for the environmental licence. -/
def envLicenceDays : Nat := 60

inductive Dia | favourable | tacitElapsed | unfavourable | pending
  deriving DecidableEq, Repr

structure InstallDossier where
  allOpinions : Bool
  dia : Dia
  envLicence : Bool
  safetyDocOrNotApplicable : Bool
  municipalAlvara : Bool
  caucaoGiven : Bool
  isGrouping : Bool
  entityConstituted : Bool
  deriving Repr

/-- Source: DL 3/2004 [corpo] art. 65 n.º 9, n.º 15 (vigor 2006-09-10); art. 60 n.º 2. The installation alvará
may be issued only with all opinions, a favourable (or tacit) DIA, the environmental licence, the safety document
when applicable, the municipal alvará, the art. 60 caução and, for groupings, the constituted entity. -/
def installAlvaraIssuable (x : InstallDossier) : Bool :=
  x.allOpinions && (x.dia == .favourable || x.dia == .tacitElapsed) && x.envLicence &&
    x.safetyDocOrNotApplicable && x.municipalAlvara && x.caucaoGiven && (!x.isGrouping || x.entityConstituted)

/-- Source: DL 3/2004 [corpo] art. 65 n.º 11, n.º 12 (vigor 2006-09-10); art. 61 n.º 2. Exploration: definitive
alvará after a joint inspection with a clean report and the art. 61 caução; provisional operation if the
failures are minor and endanger neither environment, workers nor public health. -/
inductive ExplorationStatus | definitive | provisional | refused
  deriving DecidableEq, Repr

def explorationStatus (inspected reportClean caucaoGiven minorFailuresOnly noDanger : Bool) :
    ExplorationStatus :=
  if inspected && reportClean && caucaoGiven then .definitive
  else if inspected && minorFailuresOnly && noDanger then .provisional
  else .refused

/-- An unfavourable DIA blocks the installation alvará whatever else is in the dossier. -/
theorem unfavourable_dia_blocks (x : InstallDossier) (h : x.dia = .unfavourable) :
    installAlvaraIssuable x = false := by
  unfold installAlvaraIssuable; simp [h]

/-! ## Art. 68 / 69 — licence terms -/

/-- Source: DL 3/2004 [corpo] art. 68 n.º 1 b) (vigor 1900-01-01). Exploration licence term, in years. -/
def explorationYears : Nat := 10

/-- Source: DL 3/2004 [corpo] art. 68 n.º 2 (vigor 1900-01-01). The installation term may be extended once, on
request, by at most one year (12 months). -/
def installExtensionOk (previousExtensions months : Nat) (requested : Bool) : Bool :=
  requested && decide (previousExtensions = 0 ∧ months ≤ 12)

/-- Source: DL 3/2004 [corpo] art. 68 n.º 3 (vigor 1900-01-01). Renewal period, in years. -/
def renewal68Years : Nat := 5

/-- Source: DL 3/2004 [corpo] art. 68 n.º 3 (vigor 1900-01-01). No suspension and a technological adaptation plan
≥ 6 months before the term. -/
def renewal68Conditions (suspended : Bool) (planMonthsBefore : Nat) : Bool :=
  !suspended && decide (6 ≤ planMonthsBefore)

/-- Source: DL 3/2004 [corpo] art. 69 n.º 1 (vigor 1900-01-01). Request ≥ 1 year before the term, obligations
fully met, extension ≤ half of the art. 68 n.º 1 b) term (no limit on the number of renewals). -/
def renewal69Conditions (requestMonthsBefore : Nat) (obligationsMet : Bool) (years : Nat) : Bool :=
  obligationsMet && decide (12 ≤ requestMonthsBefore ∧ 2 * years ≤ explorationYears)

/-- Source: DL 3/2004 [corpo] art. 68 n.º 3, n.º 4 (vigor 1900-01-01); art. 69 n.º 1. Both articles read
cumulatively. -/
def renewalAdmissible (suspended : Bool) (planMonthsBefore requestMonthsBefore : Nat) (obligationsMet : Bool) :
    Bool :=
  renewal68Conditions suspended planMonthsBefore &&
    renewal69Conditions requestMonthsBefore obligationsMet renewal68Years

/-- Source: DL 3/2004 [corpo] art. 69 n.º 2 (vigor 1900-01-01). Decision due within 3 months of receipt of the
plan. -/
def renewalDecisionDueMonth (planReceivedMonth : Nat) : Nat := planReceivedMonth + 3

theorem renewal68_is_69_max (y : Nat) :
    renewal69Conditions 12 true y = true ↔ y ≤ renewal68Years := by
  unfold renewal69Conditions explorationYears renewal68Years; simp; omega

/-- A plan filed on time under art. 68 n.º 3 b) is decided at least 3 months before the term, with
the three months of art. 69 n.º 2 counted from date to date. -/
theorem renewal_decided_before_term (plan term : Nat) (h : plan + 6 ≤ term) :
    renewalDecisionDueMonth plan + 3 ≤ term := by
  unfold renewalDecisionDueMonth; omega

/-! ## Art. 71 / 74 / 75 — changes -/

/-- Source: DL 3/2004 [corpo] art. 71 n.º 6 (vigor 1900-01-01). Days for the decision on a subjective change,
from receipt of the communication and documents. -/
def subjectiveChangeDecisionDays : Nat := 30

/-- Source: DL 3/2004 [corpo] art. 71 n.º 1, n.º 7 (vigor 1900-01-01). A subjective change needs prior
authorisation; a refusal for presumed lack of financial capacity can be overcome by reinforcing the caução. -/
def subjectiveChangeAuthorised (authorised refusedOnlyForFinance caucaoReinforced : Bool) : Bool :=
  authorised || (refusedOnlyForFinance && caucaoReinforced)

/-- Source: DL 3/2004 [corpo] art. 74 n.º 1, n.º 2, n.º 3 (vigor 1900-01-01). A project change is admissible if
imposed by law, or after 24 months from the start of the exploration alvará and grounded on recognised supervening
facts; it always needs express authorisation. -/
def projectChangeAdmissible (legalImposition : Bool) (monthsSinceExploration : Nat)
    (supervening recognised expressAuthorisation : Bool) : Bool :=
  expressAuthorisation && (legalImposition || (decide (24 ≤ monthsSinceExploration) && supervening && recognised))

/-- Source: DL 3/2004 [corpo] art. 74 n.º 5 (vigor 1900-01-01). Days to approve or refuse the change. -/
def projectChangeDecisionDays : Nat := 60

/-- Source: DL 3/2004 [corpo] art. 75 n.º 2, n.º 3, with art. 22 n.º 1 (vigor 1900-01-01). A mere
adjustment is effective 45 days after receipt of the prior communication, unless it was
subjected to the art. 74 procedure in the 30 days after that receipt. -/
def adjustmentEffective (C : Cal) (received today : Nat) (calledIn : Option Nat) : Bool :=
  let blocked := match calledIn with
    | some c => decide (received ≤ c) && decide (c ≤ cpaEnd C false received 30)
    | none => false
  !blocked && decide (addC C.biz received 45 ≤ today)

/-- The adjustment never has effect in the first 60 days: 45 working days cross at least eight
weekends. -/
theorem adjustment_sem_efeito_60_dias (C : Cal) (r today : Nat) (h : today ≤ r + 60) :
    adjustmentEffective C r today none = false := by
  have h1 := (Law.Prazos.bizW_bounds r 45 (by decide)).1
  have h2 := Law.Prazos.addC_sub C.biz Law.Prazos.bizW (Law.Prazos.biz_sub_bizW C) r 45
  simp only [adjustmentEffective, Bool.not_false, Bool.true_and, decide_eq_false_iff_not]
  omega

end Law.Acts.DL_3_2004.P013
