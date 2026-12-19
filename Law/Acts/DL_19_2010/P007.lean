import Law.Common

/-!
# SPMS, E. P. E. (DL 19/2010): creation, governing bodies, thresholds and reserves

## Articles formalized
DL 19/2010 [decreto] art. 2 (creation; 90-day deadline for the regulamento interno), art. 5 (subsidiarity towards
GeRAP/ANCP; 60-day deadline for the protocol and the adhesion contract); [anexo] (Estatutos) art. 7 (board of three,
three-year renewable mandate, holdover), art. 8 (board competences; the 10 % of capital social ceiling of al. v)),
art. 10 (monthly meetings, convocation, quorum, casting vote, two unjustified absences), art. 14 (conselho fiscal of
three plus one substitute, three-year mandate renewable once, ROC eligibility, holdover), art. 15 (the 5 % of ativo
líquido prior opinion of n.º 2 h), the quarterly duties), art. 16 (minimum set of forecast instruments, three-year
horizon), art. 17 (legal reserve of at least 20 % of the results; destination of the rest).

## Modelling choices and readings
* Entry into force: [decreto] art. 12 (outside the batch, read from the DB) — "no 1.º dia do mês seguinte ao da sua
  publicação"; publication date 2010-03-22 is the DR header of the act in the DB. The deadlines of art. 2 n.º 3 and
  art. 5 n.º 4 are counted nominally (start + n calendar days); no counting rule is given in the act.
* Money in `Cents`, percentages in milli-percent (`Rate`), compared exactly via `scaled`.
* Art. 8 v): the board decides alone only when the value "não exceda" 10 % of the capital social (≤). Above it the
  Estatutos give the board no competence; who decides then is not in this article.
* Art. 15 n.º 2 h): "superiores a 5 %" is strict (>); the exemption for acts approved in the plan is a `Bool` input.
* Art. 10 n.º 3: quorum is a strict majority of the members "em exercício" (not of the statutory three). Casting
  vote (n.º 4) is held by the president "ou quem o substitua": modelled as the vote of whoever chairs.
* Art. 10 n.º 6: "duas" unjustified absences, consecutive or not, lead to definitive absence (≥ 2).
* Art. 17 n.º 2: the 20 % applies to a positive result; for a loss nothing is required (n.º 3 lets the reserve
  cover it).
* Art. 5 n.º 2 "actua subsidiariamente": for the shared services of art. 3 n.os 2 to 5 SPMS acts only where the
  GeRAP/ANCP do not already pursue the matter (judgment input `coveredByGeRAPorANCP`).

## Notes (not findings)
* Art. 15 n.º 1 and n.º 2 still name the "fiscal único", while art. 6 (read from the DB) and art. 14, in the same
  2020 version, provide a conselho fiscal and no fiscal único; n.º 4, n.º 5 and n.º 3 e) of art. 15 speak of the
  conselho fiscal. Drafting slip left over from the earlier version; we attribute the n.º 2 duties to the conselho
  fiscal. Read literally the n.º 2 duties (including the prior opinion of al. h)) would have no addressee, which the
  reviewer may want to weigh.
* Art. 5 (version in force since 2011-11-18) and art. 2 n.º 3 keep deadlines counted from the 2010 entry into force:
  both expired in 2010 (`protocolo_deadline`, `regInterno_deadline`); formalized anyway, as they have a trigger.
* Art. 7 n.º 3 (board: renewable without limit) vs art. 14 n.º 3 (conselho fiscal: "apenas renovável uma vez"):
  different on purpose, not a conflict (`board_vs_fiscal_tenure`).
* Art. 8 v) and art. 15 n.º 2 h) use different bases (capital social vs ativo líquido) and different comparisons;
  neither implies the other (`thresholds_independent`).

## Findings
None.

## Left out
Art. 2 n.os 1, 2, 4 (legal nature, approval of the Estatutos, registration title), art. 5 n.º 1 (no prejudice to the
SNCP regime), the other alíneas of art. 8 and art. 15 n.º 3 a)–d) (lists of powers with no decidable condition),
art. 7 n.º 2 and art. 14 n.os 3–4 (who appoints).
-/

namespace Law.Acts.DL_19_2010.P007

open Law

/-! ## Entry into force and deadlines -/

/-- Publication date of DL 19/2010 (DR n.º 56/2010, Série I de 2010-03-22, as given in the DB header). -/
def publication : Date := ⟨2010, 3, 22⟩

/-- First day of the month following `t`. -/
def firstOfNextMonth (t : Date) : Date :=
  if t.m = 12 then ⟨t.y + 1, 1, 1⟩ else ⟨t.y, t.m + 1, 1⟩

/-- Source: DL 19/2010 [decreto] art. 12 (vigor 1900-01-01). Entry into force on the first day of the month after
publication. -/
def entryIntoForce : Date := firstOfNextMonth publication

/-- Regulamento interno: approved by the board (Estatutos art. 8 l)) and submitted to the health minister's
homologation. -/
structure RegInterno where
  approvedByBoard : Bool
  submittedOn : Option Date

/-- Source: DL 19/2010 [decreto] art. 2 n.º 3 (vigor 1900-01-01). Last day to approve and submit the regulamento
interno to homologation: 90 days from entry into force. -/
def regInternoDeadline : Date := entryIntoForce.addDays 90

/-- Source: DL 19/2010 [decreto] art. 2 n.º 3 (vigor 1900-01-01). The duty is met when the board approved it and it was
submitted to homologation by the deadline. -/
def regInternoTimely (r : RegInterno) : Bool :=
  r.approvedByBoard &&
    match r.submittedOn with
    | some d => decide (d ≤ regInternoDeadline)
    | none => false

theorem regInterno_deadline : regInternoDeadline = ⟨2010, 6, 30⟩ := by decide +kernel

/-- Source: DL 19/2010 [decreto] art. 5 n.º 4 (vigor 2011-11-18). Last day to conclude the protocol with GeRAP and
the adhesion contract to the SNCP with ANCP: 60 days from entry into force. -/
def protocoloDeadline : Date := entryIntoForce.addDays 60

/-- Source: DL 19/2010 [decreto] art. 5 n.º 4 (vigor 2011-11-18). Both instruments must be concluded by the deadline. -/
def articulationTimely (protocolGeRAP adhesionANCP : Option Date) : Bool :=
  match protocolGeRAP, adhesionANCP with
  | some p, some a => decide (p ≤ protocoloDeadline) && decide (a ≤ protocoloDeadline)
  | _, _ => false

theorem protocolo_deadline : protocoloDeadline = ⟨2010, 5, 31⟩ := by decide +kernel

/-- The articulation instruments are due a month before the regulamento interno. -/
theorem protocolo_before_regInterno : protocoloDeadline < regInternoDeadline := by decide +kernel

/-- Source: DL 19/2010 [decreto] art. 5 n.º 2 (vigor 2011-11-18). For the shared services of art. 3 n.os 2–5 SPMS
acts only subsidiarily to GeRAP and ANCP; elsewhere this restriction does not apply. -/
def spmsMayAct (art3Paragraph : Nat) (coveredByGeRAPorANCP : Bool) : Bool :=
  if 2 ≤ art3Paragraph ∧ art3Paragraph ≤ 5 then !coveredByGeRAPorANCP else true

/-- Source: DL 19/2010 [decreto] art. 5 n.º 3 (vigor 2011-11-18). SNCP framework agreements apply to the SNS bound
entities; extension to voluntary entities is optional. -/
def frameworkApplies (snsBound voluntary extended : Bool) : Bool :=
  snsBound || (voluntary && extended)

/-! ## Conselho de administração -/

/-- Source: DL 19/2010 [anexo] art. 7 n.º 1 (vigor 1900-01-01). Board: three members, one president, two vogais. -/
def boardSize : Nat := 3
def boardPresidents : Nat := 1
def boardVogais : Nat := boardSize - boardPresidents

/-- Source: DL 19/2010 [anexo] art. 7 n.º 3 (vigor 1900-01-01). Three-year mandate, renewable for equal periods with
no limit; the member stays in office until effectively replaced. -/
def boardTermYears : Nat := 3
def boardRenewalAllowed (_termsServed : Nat) : Bool := true
def boardInOffice (_termExpired replaced : Bool) : Bool := !replaced

/-- Source: DL 19/2010 [anexo] art. 8 v) (vigor 1900-01-01). The board decides alone on acquisition, disposal or
encumbrance of assets and investments only when the value does not exceed 10 % of the capital social. -/
def boardMayDecideAsset (value capitalSocial : Cents) : Bool :=
  decide (scaled value 100000 ≤ scaled capitalSocial 10000)

/-- Source: DL 19/2010 [anexo] art. 10 n.º 1 (vigor 2020-09-26). The board meets at least monthly, and whenever
convened by the president or requested by both vogais or by the supervisory body. -/
def monthlyMeetingOk (meetingsInMonth : Nat) : Bool := 1 ≤ meetingsInMonth
def extraMeetingDue (byPresident vogaisRequesting : Nat) (bySupervisory : Bool) : Bool :=
  byPresident ≥ 1 || vogaisRequesting ≥ boardVogais || bySupervisory

/-- Source: DL 19/2010 [anexo] art. 10 n.º 3 (vigor 2020-09-26). Quorum: majority of the members in office present;
no postal or proxy votes. -/
def quorumOk (present inOffice : Nat) (postalOrProxy : Bool) : Bool :=
  decide (inOffice < 2 * present) && decide (present ≤ inOffice) && !postalOrProxy

/-- Source: DL 19/2010 [anexo] art. 10 n.º 4 (vigor 2020-09-26). Resolution passes on a majority of votes, the
chair (president or substitute) having the casting vote. -/
def resolutionPasses (yes no : Nat) (chairVotesYes : Bool) : Bool :=
  decide (no < yes) || (decide (yes = no) && chairVotesYes)

/-- Source: DL 19/2010 [anexo] art. 10 n.º 6 (vigor 2020-09-26). Two unjustified absences, consecutive or not, are a
definitive absence of the director. -/
def definitiveAbsence (unjustifiedAbsences : Nat) : Bool := 2 ≤ unjustifiedAbsences

/-- With the full board in office, two members make a quorum, one does not. -/
theorem quorum_full_board :
    quorumOk 2 boardSize false = true ∧ quorumOk 1 boardSize false = false := by decide

/-- With one seat vacant (2 in office), both remaining members must attend: one is not a majority. -/
theorem quorum_two_in_office (p : Nat) : quorumOk p 2 false = true ↔ p = 2 := by
  simp [quorumOk]; omega

/-- With two present a 1–1 split is decided by the chair's vote. -/
theorem tie_decided_by_chair (c : Bool) : resolutionPasses 1 1 c = c := by cases c <;> decide

/-- Proxy or postal votes always void the meeting, whatever the attendance. -/
theorem proxy_voids (p n : Nat) : quorumOk p n true = false := by simp [quorumOk]

/-! ## Conselho fiscal and ROC -/

/-- Source: DL 19/2010 [anexo] art. 14 n.º 2 (vigor 2020-09-26). Three effective members (one president) and one
substitute. -/
def fiscalEffective : Nat := 3
def fiscalSubstitutes : Nat := 1

/-- Source: DL 19/2010 [anexo] art. 14 n.º 3 (vigor 2020-09-26). Three-year mandate, renewable only once. -/
def fiscalTermYears : Nat := 3
def fiscalRenewalAllowed (termsServed : Nat) : Bool := termsServed < 2
def fiscalMaxYears : Nat := 2 * fiscalTermYears

/-- Source: DL 19/2010 [anexo] art. 14 n.º 1 (vigor 2020-09-26). The ROC (or SROC) must not be a member of the
conselho fiscal and must be chosen among auditors registered with the CMVM. -/
def rocEligible (registeredCMVM memberOfFiscal : Bool) : Bool := registeredCMVM && !memberOfFiscal

/-- Source: DL 19/2010 [anexo] art. 14 n.º 5 (vigor 2020-09-26). When the mandate ends, holders stay until their
substitutes are designated. -/
def fiscalInOffice (_mandateEnded substituteDesignated : Bool) : Bool := !substituteDesignated

/-- The board's tenure is unbounded, the conselho fiscal's is capped at six years. -/
theorem board_vs_fiscal_tenure :
    (∀ k, boardRenewalAllowed k = true) ∧ fiscalRenewalAllowed 2 = false ∧ fiscalMaxYears = 6 := by
  refine ⟨fun _ => rfl, by decide, by decide⟩

/-- Source: DL 19/2010 [anexo] art. 15 n.º 2 h) (vigor 2020-09-26). Prior opinion of the supervisory body required for
financing or acts creating obligations above 5 % of the net assets, unless approved in the plan and budget. -/
def fiscalOpinionRequired (obligation ativoLiquido : Cents) (approvedInPlan : Bool) : Bool :=
  !approvedInPlan && decide (scaled ativoLiquido 5000 < scaled obligation 100000)

/-- Source: DL 19/2010 [anexo] art. 15 n.º 2 j), n.º 4 (vigor 2020-09-26). Quarterly duties: opinion on the execution
of the contrato-programa and a summary report on each quarterly board report, sent to the finance and health
ministers. -/
def quarterlyDutiesMet (contratoProgramaOpinion summaryReport sentToMinisters : Bool) : Bool :=
  contratoProgramaOpinion && summaryReport && sentToMinisters

/-- The 10 % capital ceiling (art. 8 v)) and the 5 % net-asset trigger (art. 15 n.º 2 h)) are independent: a deal can
be within the board's power yet need the prior opinion, and vice versa. -/
theorem thresholds_independent :
    (boardMayDecideAsset 10 1000 = true ∧ fiscalOpinionRequired 10 100 false = true) ∧
    (boardMayDecideAsset 200 1000 = false ∧ fiscalOpinionRequired 200 10000 false = false) := by decide

/-! ## Financial management -/

/-- Source: DL 19/2010 [anexo] art. 16 (vigor 1900-01-01). Minimum forecast instruments ("designadamente": others may
be added): multi-year and annual plans with a three-year horizon, investment, operating (revenue and cost) and
treasury budgets, forecast balance sheet, external contrato-programas. -/
structure Instruments where
  plansHorizonYears : Nat
  investmentBudget : Bool
  operatingBudgetSplit : Bool
  treasuryBudget : Bool
  forecastBalance : Bool
  externalContracts : Bool

def instrumentsComplete (i : Instruments) : Bool :=
  i.plansHorizonYears == 3 && i.investmentBudget && i.operatingBudgetSplit && i.treasuryBudget &&
    i.forecastBalance && i.externalContracts

/-- Source: DL 19/2010 [anexo] art. 17 n.º 2 (vigor 1900-01-01). At least 20 % of each year's (positive) result goes to
the legal reserve. -/
def legalReserveOk (result toLegalReserve : Cents) : Bool :=
  decide (result ≤ 0) || decide (scaled result 20000 ≤ scaled toLegalReserve 100000)

/-- Source: DL 19/2010 [anexo] art. 17 n.º 3, n.º 5 (vigor 1900-01-01). The legal reserve may cover losses; what is
left after the reserves goes where a joint finance/health despacho decides. -/
def legalReserveMayCover (yearLoss : Bool) : Bool := yearLoss
def resultToDespacho (result toLegalReserve toInvestmentReserve : Cents) : Cents :=
  result - toLegalReserve - toInvestmentReserve

/-- A loss year imposes no allocation. -/
theorem loss_no_reserve (r a : Cents) (h : r ≤ 0) : legalReserveOk r a = true := by
  simp [legalReserveOk, h]

/-- Allocating a fifth of a positive result always suffices; allocating less than a fifth never does. -/
theorem fifth_threshold (r a : Cents) (hr : 0 < r) :
    legalReserveOk r a = true ↔ r ≤ 5 * a := by
  unfold legalReserveOk scaled
  unfold Cents at *
  simp only [Bool.or_eq_true, decide_eq_true_eq]
  constructor
  · rintro (h | h) <;> omega
  · intro h; right; omega

end Law.Acts.DL_19_2010.P007
