import Law.Common

/-!
# DL 343/1999 (Estatuto dos Funcionários de Justiça), batch 014: Conselho dos Oficiais de Justiça

## Articles formalized (annex)
* art. 103 n.º 3 — timing of the election of the elected vogais (window and minimum notice);
* art. 104 n.ºs 1 to 4 — who may present lists, list composition, single candidacy, repeat election;
* art. 108 — electoral appeal (7 days to file, 5 days to decide after admission);
* art. 109 n.ºs 1 to 3 — three-year term, re-election limits, substitution, holding over;
* art. 113 n.ºs 3 to 5 — extraordinary meetings, quorum, plurality with casting vote;
* art. 118 n.ºs 1 to 4 — appeal routes, 20 working days to appeal, standing, two months to decide;
* art. 122 n.º 3 — inspection service commissions (3 years, renewals).

## Modelling choices and readings
* Day counts are plain naturals counted by the caller from the stated trigger; dates are reduced to day numbers with
  `Date.toDays`. "Dias úteis" (art. 118) are counted by the caller (no calendar is applied here).
* Art. 103 n.º 3: "dentro dos 30 dias anteriores à vacatura" is read as `vac - 30 ≤ election < vac`; "com a
  antecedência mínima de 45 dias" as `announcement + 45 ≤ election`.
* Art. 104 n.º 2: one effective candidate per judicial district (with art. 99 e), read in this session), each with at
  least two substitutes serving in the same district. The number of districts is a parameter; art. 105 (read in this
  session) lists four (Lisboa, Porto, Coimbra, Évora), used only in examples.
* Art. 108: the trigger of the 7 days is not stated; read as the date of the contested electoral act.
* Art. 109 n.º 1: a candidate's record is the length `streak` of their latest run of consecutive mandates and the
  `gapYears` between its end and the start of the new term (0 = consecutive). The triennium ban subsumes the
  third-consecutive ban (`art109_triennium_subsumes_third`): a redundancy, not a finding.
* Art. 113: the council size is taken from art. 99 (president + 5 designated vogais + one elected per district).
  Quorum: strictly more than half of the members present. "Pluralidade dos votos": more votes for than against;
  on a tie the president's vote decides. Whether the president is present is not modelled.
* Art. 118 n.º 2: "consoante os casos" — which superior council is competent is an input (the jurisdiction).
  N.º 4 "dois meses" is counted with `addMonths` (same day, clamped to the last day of the month).
* Art. 122 n.º 3: the opinion must be given "até 60 dias antes do termo"; the second renewal needs exceptional,
  reasoned grounds (a `Bool` input); the text does not say whether it also needs a new favourable opinion, so it is
  an input too.

## Notes (not findings)
* Art. 103 n.º 1 cites "alínea d) do n.º 1 do artigo 99.º"; the current art. 99 (vigor 2002-04-17) has no n.º 1
  and the elected oficiais de justiça are in alínea e) (d) is the PGR designee). Stale cross-reference; the meaning
  is clear.
* Art. 122 n.º 3 refers to "as comissões de serviço a que se referem os números anteriores", but n.ºs 1 and 2 are
  revoked: the rule now has no stated object in this article. Encoded as written.
* Art. 103 n.ºs 1, 2, art. 113 n.ºs 1, 2, 6 and art. 109 n.º 2 (call of substitutes) are organisational and are not
  encoded beyond the substitution order.

## Findings
* Art. 109 n.º 2: depends on the reading. On a declared vacancy it orders «nova eleição, nos termos
  dos artigos anteriores», and the only timing rule there is art. 103 n.º 3: «A eleição tem lugar
  dentro dos 30 dias anteriores à vacatura dos cargos».
  - That window also applies to the vacancy declared under art. 109 n.º 2: an election held after
    the vacancy never meets it, so the by-election has no lawful date
    (`art109_byelection_window_unsatisfiable`).
  - «nos termos dos artigos anteriores» brings only the rules that fit the case, and the window is
    that of the normal end of the term: the by-election can be held. The text then gives no deadline
    for it. No theorem encodes this reading.

## Left out
* Art. 133 (spent: extension that ran until 2003-09-30).
-/

namespace Law.Acts.DL_343_1999.P014

open Law

/-! ## Calendar helper -/

/-- Add `k` calendar months: same day, clamped to the last day of the target month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let idx := t.m - 1 + k
  let y := t.y + idx / 12
  let m := idx % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-! ## Art. 99 (outside the batch): composition -/

/-- Source: DL 343/1999 [anexo] art. 99 (vigor 2002-04-17). Members of the Conselho dos Oficiais de Justiça:
the president, five designated vogais (a) two, b), c), d)) and one elected oficial per judicial district (e)). -/
def councilSize (districts : Nat) : Nat := 1 + 5 + districts

/-- Source: DL 343/1999 [anexo] art. 105 (vigor 1900-01-01). Four judicial districts in the order of seats. -/
def districtsArt105 : Nat := 4

/-! ## Art. 103: election timing -/

/-- Source: DL 343/1999 [anexo] art. 103 n.º 3 (vigor 1900-01-01). The election (day `e`) falls within the 30 days
before the vacancy (day `vac`) and was announced in the Diário da República (day `ann`) at least 45 days before. -/
def electionTimely (ann e vac : Nat) : Prop :=
  e < vac ∧ vac ≤ e + 30 ∧ ann + 45 ≤ e

instance (ann e vac : Nat) : Decidable (electionTimely ann e vac) := by
  unfold electionTimely; exact inferInstance

/-- Date version of `electionTimely`. -/
def electionTimelyD (ann e vac : Date) : Prop := electionTimely ann.toDays e.toDays vac.toDays

/-- In a timely election the announcement is never later than 46 days before the vacancy. -/
theorem art103_announcement_lead (ann e vac : Nat) (h : electionTimely ann e vac) : ann + 46 ≤ vac := by
  unfold electionTimely at h; omega

/-! ## Art. 104: lists -/

/-- Who presents a list (art. 104 n.º 1). -/
inductive Proposer where
  | union          -- organismo sindical dos oficiais de justiça
  | classBody      -- organismo de classe
  | electors (n : Nat)  -- group of electors, `n` signatures
  deriving Repr, DecidableEq

/-- Source: DL 343/1999 [anexo] art. 104 n.º 1 (vigor 1900-01-01). A list may be presented by a union or class
body of oficiais de justiça, or by at least 100 electors. -/
def proposerOk : Proposer → Bool
  | .union => true
  | .classBody => true
  | .electors n => decide (100 ≤ n)

/-- An effective candidate with the districts where each of their substitutes serves. -/
structure Candidate where
  person : Nat
  district : Nat
  substitutes : List (Nat × Nat)   -- (person, district of service)
  deriving Repr

/-- A list of candidates. -/
structure ElectList where
  proposer : Proposer
  candidates : List Candidate
  deriving Repr

/-- All persons on a list (effectives and substitutes). -/
def ElectList.persons (l : ElectList) : List Nat :=
  l.candidates.flatMap (fun c => c.person :: c.substitutes.map Prod.fst)

/-- Source: DL 343/1999 [anexo] art. 104 n.º 2 (vigor 1900-01-01). Each effective candidate has at least two
substitutes serving in the same judicial district; the list has as many candidates as districts, one per district
(districts numbered `0 … D-1`). -/
def compositionOk (D : Nat) (l : ElectList) : Bool :=
  l.candidates.length == D &&
  (List.range D).all (fun d => l.candidates.any (fun c => c.district == d)) &&
  l.candidates.all (fun c => decide (2 ≤ c.substitutes.length) && c.substitutes.all (fun s => s.2 == c.district))

/-- Source: DL 343/1999 [anexo] art. 104 n.ºs 1, 2 (vigor 1900-01-01). A list is admissible on its own. -/
def listOk (D : Nat) (l : ElectList) : Bool := proposerOk l.proposer && compositionOk D l

/-- Source: DL 343/1999 [anexo] art. 104 n.º 3 (vigor 1900-01-01). No person is a candidate on more than one list
(effective or substitute). -/
def noDoubleCandidacy : List ElectList → Bool
  | [] => true
  | l :: ls => ls.all (fun l' => l.persons.all (fun p => !l'.persons.contains p)) && noDoubleCandidacy ls

/-- Outcome of the call for lists (art. 104 n.º 4). -/
inductive CallOutcome where
  | proceed
  | repeat (deadline : Date)   -- new election by this date; outgoing vogais stay in office
  deriving Repr

/-- Source: DL 343/1999 [anexo] art. 104 n.º 4 (vigor 1900-01-01). With no candidacies a new election is held
within six months (counted here from the date `t` on which the lack of candidacies is established) and the
previously elected vogais remain in office. -/
def callOutcome (D : Nat) (lists : List ElectList) (t : Date) : CallOutcome :=
  if (lists.filter (listOk D)).isEmpty then .repeat (addMonths t 6) else .proceed

/-- 99 electors never suffice; 100 always do. -/
theorem art104_electors_threshold : proposerOk (.electors 99) = false ∧ proposerOk (.electors 100) = true := by
  decide

/-! ## Art. 108: electoral appeal -/

/-- Source: DL 343/1999 [anexo] art. 108 (vigor 1900-01-01). The appeal to the TAC de Lisboa is filed within 7 days
of the contested act (days counted by the caller). -/
def appealFiledInTime (daysSinceAct : Nat) : Bool := decide (daysSinceAct ≤ 7)

/-- Source: DL 343/1999 [anexo] art. 108 (vigor 1900-01-01). The court decides within the 5 days following
admission. -/
def appealDecidedInTime (daysSinceAdmission : Nat) : Bool := decide (daysSinceAdmission ≤ 5)

/-! ## Art. 109: term of office -/

/-- Source: DL 343/1999 [anexo] art. 109 n.º 1 (vigor 1900-01-01). Term of the elected vogais, in years. -/
def termYears : Nat := 3

/-- Source: DL 343/1999 [anexo] art. 109 n.º 1 (vigor 1900-01-01). Re-election eligibility: no third consecutive
mandate, nor within the three years following the end of a second consecutive mandate. `streak` = mandates in the
latest consecutive run; `gapYears` = years from its end to the start of the new term (0 = consecutive). -/
def reeligible (streak gapYears : Nat) : Bool :=
  !(decide (2 ≤ streak) && decide (gapYears = 0)) && !(decide (2 ≤ streak) && decide (gapYears < 3))

/-- The triennium ban already excludes every third consecutive mandate: the first limb of n.º 1 adds nothing. -/
theorem art109_triennium_subsumes_third (s g : Nat) :
    reeligible s g = !(decide (2 ≤ s) && decide (g < 3)) := by
  unfold reeligible
  by_cases h1 : 2 ≤ s <;> by_cases h2 : g = 0 <;> by_cases h3 : g < 3 <;> simp_all <;> omega

/-- After two consecutive mandates a former vogal is eligible again exactly from a full triennium later. -/
theorem art109_return_after_triennium (s g : Nat) (hs : 2 ≤ s) : reeligible s g = true ↔ 3 ≤ g := by
  rw [art109_triennium_subsumes_third]
  by_cases h : g < 3 <;> simp_all <;> omega

/-- Who fills a seat when an elected vogal is impeded (art. 109 n.º 2). -/
inductive Filling where
  | substitute (person : Nat)
  | vacancyNewElection
  deriving Repr, DecidableEq

/-- Source: DL 343/1999 [anexo] art. 109 n.º 2 (vigor 1900-01-01). An impeded elected vogal is replaced by the
substitutes (in list order, among those available); with none, a vacancy is declared and a new election held. -/
def fillSeat (availableSubstitutes : List Nat) : Filling :=
  match availableSubstitutes with
  | p :: _ => .substitute p
  | [] => .vacancyNewElection

/-- Source: DL 343/1999 [anexo] art. 109 n.º 3 (vigor 1900-01-01), art. 104 n.º 4. A member stays in office until
the successor takes office (day numbers; `none` = no successor sworn in yet). -/
def inOffice (today : Nat) (successorTakesOffice : Option Nat) : Bool :=
  match successorTakesOffice with
  | none => true
  | some t => decide (today < t)

/-- Finding that depends on the reading: if the window of art. 103 n.º 3 also applies to a vacancy
declared under art. 109 n.º 2, a by-election held after it (`vac ≤ e`) never meets the window,
whatever the announcement date. If the window is only that of the normal end of the term, the
by-election can be held. -/
theorem art109_byelection_window_unsatisfiable (ann e vac : Nat) (h : vac ≤ e) :
    ¬ electionTimely ann e vac := by
  unfold electionTimely; omega

/-! ## Art. 113: meetings and deliberations -/

/-- Source: DL 343/1999 [anexo] art. 113 n.º 3 (vigor 1900-01-01). An extraordinary meeting is due when the
president convenes it on his own initiative or at the request of one third of the `members` (`req` requesting). -/
def extraordinaryDue (members req : Nat) (presidentInitiative : Bool) : Bool :=
  presidentInitiative || decide (members ≤ 3 * req)

/-- Source: DL 343/1999 [anexo] art. 113 n.º 5 (vigor 1900-01-01). Quorum: majority of the members present. -/
def quorum (members present : Nat) : Bool := decide (members < 2 * present)

/-- Source: DL 343/1999 [anexo] art. 113 n.ºs 4, 5 (vigor 1900-01-01). A motion passes iff there is quorum and
it has more votes for than against, a tie being decided by the president's casting vote. -/
def passes (members present votesFor votesAgainst : Nat) (presidentFor : Bool) : Bool :=
  quorum members present &&
  (decide (votesAgainst < votesFor) || (decide (votesFor = votesAgainst) && presidentFor))

/-- With quorum, every vote ends in a decision: either the motion or its negation (by swapping sides) passes. -/
theorem art113_no_deadlock (M p f a : Nat) (b : Bool) (hq : quorum M p = true) :
    passes M p f a b = true ∨ passes M p a f (!b) = true := by
  unfold passes; rw [hq]
  by_cases h1 : a < f <;> by_cases h2 : f < a <;> cases b <;> simp_all <;> omega

/-- With four districts the council has 10 members: 6 present for quorum, 4 to force an extraordinary meeting. -/
theorem art113_four_districts :
    councilSize districtsArt105 = 10 ∧
    quorum 10 5 = false ∧ quorum 10 6 = true ∧
    extraordinaryDue 10 3 false = false ∧ extraordinaryDue 10 4 false = true := by
  decide

/-! ## Art. 118: internal and external appeals -/

/-- The decision or deliberation appealed against (art. 118 n.ºs 1, 2). -/
inductive Contested where
  | byPresidentOrVogal              -- presidente, vice-presidente ou vogais
  | councilMeritOrDiscipline        -- deliberação do COJ, art. 111 n.º 1 a) or b)
  | courtPresidentArt68             -- decision of a court president, art. 68 n.º 2
  | otherCouncilDeliberation
  deriving Repr, DecidableEq

/-- Jurisdiction of the official concerned ("consoante os casos"). -/
inductive Jurisdiction where
  | judicial | adminTax | publicProsecution
  deriving Repr, DecidableEq

/-- Body to which an appeal lies. -/
inductive AppealBody where
  | plenary | CSM | CSTAF | CSMP | noneHere
  deriving Repr, DecidableEq

/-- Source: DL 343/1999 [anexo] art. 118 n.ºs 1, 2 (vigor 2002-04-17). Appeal route: decisions of the president,
vice-president or vogais go to the plenary; deliberations under art. 111 n.º 1 a), b) and court presidents'
decisions under art. 68 n.º 2 go to the CSM, CSTAF or CSMP according to the jurisdiction. -/
def appealBody (c : Contested) (j : Jurisdiction) : AppealBody :=
  match c, j with
  | .byPresidentOrVogal, _ => .plenary
  | .otherCouncilDeliberation, _ => .noneHere
  | _, .judicial => .CSM
  | _, .adminTax => .CSTAF
  | _, .publicProsecution => .CSMP

/-- Source: DL 343/1999 [anexo] art. 118 n.ºs 1, 2 (vigor 2002-04-17). Appeals are filed within 20 working days
(counted by the caller). -/
def appealInTime (workingDaysElapsed : Nat) : Bool := decide (workingDaysElapsed ≤ 20)

/-- Who appeals (art. 118 n.º 3). -/
inductive Appellant where
  | defendant | initiatingEntity | other
  deriving Repr, DecidableEq

/-- Source: DL 343/1999 [anexo] art. 118 n.º 3 (vigor 2002-04-17). Standing: the defendant and the entity that
instituted the disciplinary proceedings. -/
def hasStanding : Appellant → Bool
  | .defendant => true
  | .initiatingEntity => true
  | .other => false

/-- Source: DL 343/1999 [anexo] art. 118 n.º 4 (vigor 2002-04-17). The appeal is decided within two months
(from `filed`; deadline day included). -/
def decidedInTime (filed decided : Date) : Bool := decide (decided ≤ addMonths filed 2)

/-- Example: an appeal filed on 31 December must be decided by the last day of February. -/
example : decidedInTime ⟨2025, 12, 31⟩ ⟨2026, 2, 28⟩ = true ∧
    decidedInTime ⟨2025, 12, 31⟩ ⟨2026, 3, 1⟩ = false := by decide

/-! ## Art. 122: inspection service commissions -/

/-- Source: DL 343/1999 [anexo] art. 122 n.º 3 (vigor 2025-04-19). Maximum total length (years) of an inspection
commission: 3; 6 if the council gave a favourable opinion at least 60 days before the end of the term; 9 if,
in addition, exceptional reasoned grounds justify a second renewal (`secondRenewalApproved`). -/
def maxCommissionYears (favourable : Bool) (opinionDaysBeforeEnd : Nat)
    (exceptionalGrounds secondRenewalApproved : Bool) : Nat :=
  if favourable && decide (60 ≤ opinionDaysBeforeEnd) then
    if exceptionalGrounds && secondRenewalApproved then 9 else 6
  else 3

/-- A late favourable opinion (less than 60 days before the end) cannot renew the commission, and the
second renewal is unreachable without the first. -/
theorem art122_late_opinion (d : Nat) (h : d < 60) (e s : Bool) :
    maxCommissionYears true d e s = 3 := by
  unfold maxCommissionYears
  have : decide (60 ≤ d) = false := by simp; omega
  simp [this]

end Law.Acts.DL_343_1999.P014
