import Law.Common
import Law.Prazos.Auxiliares

/-!
# Decreto-Lei 5/2023 (governação do Portugal 2030), batch 001

## Articles formalized
* art. 9 n.º 3 f) (CIC permanente: avisos outside the annual plan, 5 working days' notice).
* art. 11 n.º 1 d) and n.º 2 (Programa Mar carve-out) and n.º 1 e) (parecer of the órgão de
  coordenação técnica in 5 working days).
* art. 14 (composition of the commission of each managing authority, who designates, who is freely dismissed).
* art. 15 n.º 1 b), l); n.ºs 2, 3, 4, 6, 8 (competences of the managing authorities, exclusive competences,
  delegation, extraordinary avisos of the Programa Mar).
* art. 17 (contratos de desempenho: 20 % cap on deadlines, dismissal ground).
* art. 22 n.º 1 b), c) and n.º 2 (monitoring committees: 200 000 € exemption, Programa Mar).
* art. 34 (ITI CIM/AM contracts: content, 75 % concentration, reallocation).
* art. 39-A (publicity of approved operations in the press).

## Modelling choices and readings
* "Programa temático" in art. 14 excludes the Programa Mar (art. 14 n.º 1 a) says so). The Programa Mar is the
  constructor `Programa.mar`; the two regional groups of art. 14 n.º 2 are `regionalNCA` (Norte, Centro, Alentejo)
  and `regionalLA` (Lisboa, Algarve).
* Art. 15 n.º 2/3/4: the alíneas are labelled by their letter as in the text ("d", "cc", ...). "d), i), k), m), cc)
  ee), gg) e hh)" (a comma is missing after "cc)") is read as eight alíneas. The delegation of art. 15 n.º 8 is
  applied only to the three programme kinds it names, not to the Programa Mar (which has its own n.º 3).
* Working days are plain naturals counted by the caller (no calendar).
* Art. 15 n.º 1 b) and art. 9 n.º 3 f): the parecer of the technical body precedes the submission to the CIC
  permanente ("instruída com o parecer" / "após parecer"), and the 5 working days run from that submission to the
  publication. For the Programa Mar the parecer is given by its own authority (art. 11 n.º 2) and there is no annual
  plan (art. 9 n.º 2 k), art. 15 n.º 1 a)), so every aviso of the Programa Mar is "out of plan".
* Art. 11 n.º 1 e): without the parecer the aviso is not published, even after the 5 working days,
  as art. 9 n.º 3 f) wants the initiative «instruída com o parecer». The other reading: the
  procedure goes on without a mandatory parecer that is late (CPA, art. 92 n.º 5, through art. 73
  b)).
* Art. 9 n.º 3 f): the CIC may «dentro desse prazo deliberar» on the aviso. A deliberation against
  it (an input) stops the publication; silence does not.
* Art. 17 n.º 2 b)/c): "incumprimento" is read as the annual actual value exceeding the contracted maximum.
* Art. 34 n.º 6: the 75 % is measured on the programme-level total of objetivo específico 5.1 under the ITI CIM/AM
  (input `base`), not per action plan ("aferidos ao nível médio de cada programa regional").
* Art. 34 n.º 9: "parte do montante" is read as less than the whole. The other reading: any amount
  up to the contracted one. «A ocorrer até ao final de 2025» tells when the evaluation is due, and
  a late one can still move money. The other reading: the power ends with 2025.
* Art. 39-A n.º 1: "alternadamente: a) ...; e b) ..." is read as cumulative (both a local/regional and a
  national/regional-of-region newspaper) with the alternation concerning the choice between the two newspapers of each
  category. An operation in several concelhos needs one local newspaper in all; the other reading
  is one for each concelho. Money is in cents (`Law.Cents`).
* Art. 39-A n.º 3: the three months are only an upper limit, so a publication on the day of the
  signing, or before it, is in time; the other reading asks for a later day. The end passes from a
  Saturday, Sunday or holiday to the next working day (CPA, art. 87 f), through art. 73 b)).
  Municipal and regional holidays are not in the calendar.

## Findings
* `art17_n3_inherent_seats`, `inherent_seats_not_dismissible`: depends on the reading. Art. 17 n.º 3
  makes the breach of art. 17 n.º 2 b) or c) a ground for the «imediata exoneração dos membros da
  comissão diretiva ou do gestor», unless they are kept by the «entidade responsável pela respetiva
  designação». Four seats are held by inherence (art. 14 n.º 5 and 6: the presidents of the
  regional-programme commissions, and the president and the non-executive member of the assistência
  técnica commission). Art. 14 n.º 7 leaves them out of those who «são livremente exonerados», and
  nobody designates them.
  - «membros da comissão diretiva» includes these four seats, and nothing else provides for their
    dismissal: art. 14 n.º 7 leaves them out of the free dismissal. Art. 17 n.º 3 then orders a
    dismissal with no other basis;
  - n.º 3 is only about designated members, since it speaks of the entity that designates them. No
    defect;
  - n.º 3 is itself the ground to dismiss also those who hold a seat by inherence: art. 14 n.º 7
    excludes only their free dismissal. No defect.

## Left out
Art. 9 (all but n.º 3 f)), art. 11 (all but n.º 1 d), e), n.º 2) are competence lists without
decidable condition; art. 14 n.ºs 3, 4's proposing ministers, 8, 9, 11 and 13; art. 15 n.º 1 (all
but b), l)), n.º 5, 7; art. 22 n.º 1 (all but b), c));
art. 34 n.ºs 1 to 3; art. 39-A n.ºs 2, 4, 5.
-/

namespace Law.Acts.DL_5_2023.P001

open Law
open Law.Prazos (addMonths calendario emFalta roll)

/-! ## Programmes and managing-authority organs -/

/-- Kinds of programme distinguished by arts. 14 and 15. -/
inductive Programa
  | tematico       -- programas temáticos, except the Programa Mar
  | mar            -- Programa Mar
  | regionalNCA    -- regionais do continente: Norte, Centro, Alentejo
  | regionalLA     -- regionais do continente: Lisboa, Algarve
  | assistenciaTecnica
  deriving DecidableEq, Repr

def Programa.all : List Programa := [.tematico, .mar, .regionalNCA, .regionalLA, .assistenciaTecnica]

def Programa.isRegionalContinente : Programa → Bool
  | .regionalNCA | .regionalLA => true
  | _ => false

/-- Seats of the managing-authority leadership. -/
inductive Role
  | presidente | vogalExecutivo | vogalNaoExecutivo
  | gestor | gestorAdjunto | coordenadorRegional
  deriving DecidableEq, Repr

def Role.all : List Role :=
  [.presidente, .vogalExecutivo, .vogalNaoExecutivo, .gestor, .gestorAdjunto, .coordenadorRegional]

/-- Source: DL 5/2023 [corpo] art. 14 n.º 1 a) b) e n.º 2 (vigor 2024-06-07). Seats of the leadership organ of each
programme: a commission of president + 2 executive members (temáticos, Norte, Centro, Alentejo), or president + 1
executive + 1 non-executive (assistência técnica, Lisboa, Algarve); the Programa Mar has a gestor, a gestor-adjunto and
two regional coordinators. -/
def seats : Programa → List Role
  | .tematico | .regionalNCA => [.presidente, .vogalExecutivo, .vogalExecutivo]
  | .regionalLA | .assistenciaTecnica => [.presidente, .vogalExecutivo, .vogalNaoExecutivo]
  | .mar => [.gestor, .gestorAdjunto, .coordenadorRegional, .coordenadorRegional]

/-- Source: DL 5/2023 [corpo] art. 14 n.º 2 (vigor 2024-06-07). Whether the president has the casting vote
("voto de qualidade"): in every commission, not in the Programa Mar organ. -/
def presidentHasCastingVote : Programa → Bool
  | .mar => false
  | _ => true

/-- How a seat is filled. -/
inductive Designation
  | resolucaoConselhoMinistros
  | inerenciaPresidenteCCDR
  | inerenciaPresidenteAgencia
  | inerenciaVicePresidenteAgencia
  | orgaoGovernoProprioRegiaoAutonoma
  deriving DecidableEq, Repr

/-- Source: DL 5/2023 [corpo] art. 14 n.ºs 4, 5 e 6 (vigor 2024-06-07). Who designates each seat: Conselho de
Ministros resolution; presidents of the continental regional commissions are the CCDR presidents; in the technical
assistance programme the president and non-executive member are the president and vice-president of the Agência, I. P.;
the Mar regional coordinators are designated by the autonomous regions. -/
def designation : Programa → Role → Designation
  | .tematico, _ => .resolucaoConselhoMinistros
  | .mar, .coordenadorRegional => .orgaoGovernoProprioRegiaoAutonoma
  | .mar, _ => .resolucaoConselhoMinistros
  | .regionalNCA, .presidente | .regionalLA, .presidente => .inerenciaPresidenteCCDR
  | .regionalNCA, _ | .regionalLA, _ => .resolucaoConselhoMinistros
  | .assistenciaTecnica, .presidente => .inerenciaPresidenteAgencia
  | .assistenciaTecnica, .vogalNaoExecutivo => .inerenciaVicePresidenteAgencia
  | .assistenciaTecnica, _ => .resolucaoConselhoMinistros

/-- Source: DL 5/2023 [corpo] art. 14 n.º 7 (vigor 2024-06-07). Free dismissal by Conselho de Ministros resolution:
everyone except the presidents of the continental regional commissions, the president and non-executive member of the
technical assistance commission and the Mar regional coordinators. -/
def freelyDismissible (p : Programa) (r : Role) : Bool :=
  !((p.isRegionalContinente && r == .presidente)
    || (p == .assistenciaTecnica && (r == .presidente || r == .vogalNaoExecutivo))
    || r == .coordenadorRegional)

/-- Source: DL 5/2023 [corpo] art. 14 n.º 5 (vigor 2024-06-07). The Associação Nacional de Municípios Portugueses may
propose one executive member of Norte, Centro, Alentejo programmes and the non-executive member of Lisboa, Algarve. -/
def anmpMayPropose (p : Programa) (r : Role) : Bool :=
  (p == .regionalNCA && r == .vogalExecutivo) || (p == .regionalLA && r == .vogalNaoExecutivo)

/-- Source: DL 5/2023 [corpo] art. 14 n.º 10 e 12 (vigor 2024-06-07). Who freely designates and dismisses technical
secretaries and project-team coordinators: the commission, or the gestor in the Programa Mar. -/
def secretariadoDesignatedBy (p : Programa) : Role :=
  if p = .mar then .gestor else .presidente  -- `presidente` stands for the commission as a body

/-- Art. 14 n.º 7 dismisses exactly the seats filled by Conselho de Ministros resolution: the list of exceptions
in n.º 7 matches the inherence and autonomous-region designations of n.ºs 4 to 6. -/
theorem dismissible_iff_resolution :
    ∀ p ∈ Programa.all, ∀ r ∈ seats p,
      freelyDismissible p r = true ↔ designation p r = .resolucaoConselhoMinistros := by decide

/-- Every commission has three members (so ties among voting members cannot occur when all vote), the Mar organ four. -/
theorem seat_counts : ∀ p ∈ Programa.all, (seats p).length = if p = .mar then 4 else 3 := by decide

/-! ## Contratos de desempenho (art. 17) -/

/-- Source: DL 5/2023 [corpo] art. 17 n.º 2 b) (vigor 1900-01-01). The contracted maximum analysis, decision and
payment deadline may not exceed the deadline in the general regulation by more than 20 %. -/
def deadlineWithinCap (contracted regulation : Nat) : Bool := 100 * contracted ≤ 120 * regulation

/-- Source: DL 5/2023 [corpo] art. 17 n.º 3 (vigor 1900-01-01). Breach of the deadline clause (n.º 2 b)) or of the
maximum error rate (n.º 2 c)) is a ground for immediate dismissal, unless the designating entity keeps the member by
reasoned decision. Error rates in milli-percent; deadlines in days. -/
def mustBeDismissed (actualDays contractedDays : Nat) (auditErrorRate maxErrorRate : Int)
    (keptByReasonedDecision : Bool) : Bool :=
  (decide (contractedDays < actualDays) || decide (maxErrorRate < auditErrorRate)) && !keptByReasonedDecision

/-- Seats covered by art. 17 n.º 3 ("membros da comissão diretiva ou do gestor"). -/
def coveredByArt17n3 (r : Role) : Bool := r == .presidente || r == .vogalExecutivo || r == .vogalNaoExecutivo || r == .gestor

/-- Seats designated by inherence have no designating entity able to "keep" them by reasoned decision. -/
def hasDesignatingEntity (p : Programa) (r : Role) : Bool :=
  match designation p r with
  | .inerenciaPresidenteCCDR | .inerenciaPresidenteAgencia | .inerenciaVicePresidenteAgencia => false
  | _ => true

/-- Seats that art. 17 n.º 3 covers but art. 14 n.º 7 does not allow to dismiss. -/
def art17GapSeats : List (Programa × Role) :=
  Programa.all.flatMap fun p => (seats p).filterMap fun r =>
    if coveredByArt17n3 r && !freelyDismissible p r then some (p, r) else none

/-- Finding that depends on the reading. Art. 17 n.º 3 orders the «imediata exoneração» of
commission members, but four of the seats are held by inherence: art. 14 n.º 7 excludes them from
free dismissal, and they have no designating entity. No defect if n.º 3 covers only designated
members, or if it is itself the ground for dismissal. -/
theorem art17_n3_inherent_seats :
    art17GapSeats = [(.regionalNCA, .presidente), (.regionalLA, .presidente),
                     (.assistenciaTecnica, .presidente), (.assistenciaTecnica, .vogalNaoExecutivo)] := by decide

theorem inherent_seats_not_dismissible :
    ∀ x ∈ art17GapSeats, freelyDismissible x.1 x.2 = false ∧ hasDesignatingEntity x.1 x.2 = false := by decide

/-- The 20 % cap is a cliff: with a regulation deadline of 10 days the contract may fix 12 but not 13. -/
theorem deadline_cap_cliff : deadlineWithinCap 12 10 = true ∧ deadlineWithinCap 13 10 = false := by decide

/-! ## Competences of the managing authorities (art. 15) -/

/-- Holders of competence inside a managing authority. -/
inductive Holder
  | comissaoDiretiva | membroDaComissao | gestorMar | gestorAdjunto | coordenadorRegionalMar | secretariadoTecnico
  deriving DecidableEq, Repr

def Holder.all : List Holder :=
  [.comissaoDiretiva, .membroDaComissao, .gestorMar, .gestorAdjunto, .coordenadorRegionalMar, .secretariadoTecnico]

/-- Alíneas of art. 15 n.º 1 reserved to the commission (n.º 2) or to the gestor of the Programa Mar (n.º 3). -/
def exclusiveToDirection : List String := ["d", "i", "k", "m", "cc", "ee", "gg", "hh"]

/-- Alíneas of art. 15 n.º 1 reserved to the secretariados técnicos (n.º 4). -/
def exclusiveToSecretariat : List String := ["g", "h", "r", "dd"]

/-- The alíneas of art. 15 n.º 1. -/
def alineasArt15 : List String :=
  ["a", "b", "c", "d", "e", "f", "g", "h", "i", "j", "k", "l", "m", "n", "o", "p", "q", "r", "s",
    "t", "u", "v", "w", "x", "y", "z", "aa", "bb", "cc", "dd", "ee", "ff", "gg", "hh", "ii", "jj",
    "kk", "ll", "mm", "nn", "oo", "pp", "qq", "rr"]

/-- Source: DL 5/2023 [corpo] art. 15 n.º 2 (vigor 2026-02-18). Exclusive competence of the commissions of thematic,
regional and technical-assistance programmes; the other competences may be exercised by the commission or delegated to
a member or to the secretariat. Art. 15 n.º 3: same for the gestor of the Programa Mar, delegable to the
gestor-adjunto, regional coordinators or the secretariat. Art. 15 n.º 4: alíneas g), h), r), dd) exclusively the
secretariat. Art. 15 n.º 8: the decision to alter supports (alínea i)) may be delegated to any commission member if
the alteration does not increase or reinforce the programme's financial commitment (`alteracaoSemReforco`). -/
def mayExercise (p : Programa) (alinea : String) (h : Holder) (delegated alteracaoSemReforco : Bool) : Bool :=
  if !alineasArt15.contains alinea then false
  else if exclusiveToSecretariat.contains alinea then h == .secretariadoTecnico
  else if exclusiveToDirection.contains alinea then
    match p with
    | .mar => h == .gestorMar
    | _ => h == .comissaoDiretiva
           || (alinea == "i" && alteracaoSemReforco && delegated && h == .membroDaComissao)
  else
    match p with
    | .mar => h == .gestorMar
              || (delegated && (h == .gestorAdjunto || h == .coordenadorRegionalMar || h == .secretariadoTecnico))
    | _ => h == .comissaoDiretiva || (delegated && (h == .membroDaComissao || h == .secretariadoTecnico))

/-- The two exclusivity lists (n.ºs 2/3 and n.º 4) do not overlap, so no alínea has two exclusive holders. -/
theorem exclusive_lists_disjoint : ∀ a ∈ exclusiveToDirection, a ∉ exclusiveToSecretariat := by decide

/-- An alínea that does not exist gives no competence. -/
example : mayExercise .tematico "zz" .comissaoDiretiva true true = false := by decide

/-- Alínea "d" (management guidelines) is exercisable by the commission and by no one else, even with delegation. -/
theorem d_only_commission :
    ∀ p ∈ Programa.all, p ≠ .mar → ∀ h ∈ Holder.all, ∀ dl ∈ [true, false],
      mayExercise p "d" h dl false = true ↔ h = .comissaoDiretiva := by decide

/-- Alínea "i": delegation to a member is possible only for an alteration that does not reinforce the commitment. -/
theorem i_delegation_only_for_alteration :
    ∀ p ∈ Programa.all, p ≠ .mar → ∀ r ∈ [true, false],
      mayExercise p "i" .membroDaComissao true r = r := by decide

/-- Alínea "g" (eligibility and merit) can never be exercised by the commission itself, only by the secretariat. -/
theorem g_never_commission :
    ∀ p ∈ Programa.all, ∀ dl ∈ [true, false], ∀ r ∈ [true, false],
      mayExercise p "g" .comissaoDiretiva dl r = false ∧ mayExercise p "g" .secretariadoTecnico dl r = true := by decide

/-! ## Avisos (art. 9 n.º 3 f), art. 11, art. 15 n.º 1 b) and n.º 6) -/

/-- Source: DL 5/2023 [corpo] art. 11 n.º 1 e) (vigor 2026-02-18). The technical body's parecer on an aviso outside
the annual plan is due within 5 working days of the managing authority's initiative. -/
def parecerOnTime (workingDays : Nat) : Bool := workingDays ≤ 5

/-- Source: DL 5/2023 [corpo] art. 11 n.º 1 d) and n.º 2 (vigor 2026-02-18). Alíneas a), c), e) to
j) and m) of n.º 1 do not apply to the Programa Mar (the managing authority assures them), and d)
leaves it out itself. -/
def agenciaCompetenceAppliesToMar (alinea : String) : Bool :=
  !["a", "c", "d", "e", "f", "g", "h", "i", "j", "m"].contains alinea

/-- Only the programmes other than the Programa Mar have an annual plan of avisos.
Source: DL 5/2023 [corpo] art. 9 n.º 2 k) (vigor 2026-08-14) and art. 15 n.º 1 a) (vigor
2026-02-18). -/
def hasAnnualPlan (p : Programa) : Bool := p != .mar

/-- The Agência gives no parecer on an annual plan that the Programa Mar does not have. -/
example : agenciaCompetenceAppliesToMar "d" = hasAnnualPlan .mar := by decide

/-- An aviso outside the annual plan, as it reaches the CIC permanente. -/
structure AvisoForaDoPlano where
  /-- Proposed by the member of the Government in charge of the political coordination. -/
  propostaDoGoverno : Bool
  parecer : Bool
  /-- Working days between the submission and the publication. -/
  antecedencia : Nat
  /-- The CIC deliberated against it within the notice. -/
  deliberacaoContraria : Bool

/-- An aviso outside the annual plan goes to the CIC permanente with the proposal of the Government
member, the parecer and 5 working days' notice, and may be published if the CIC does not decide
against it. Source: DL 5/2023 [corpo] art. 9 n.º 3 f) (vigor 2026-08-14) and art. 15 n.º 1 b)
(vigor 2026-02-18). -/
def outOfPlanNoticeOk (a : AvisoForaDoPlano) : Bool :=
  a.propostaDoGoverno && a.parecer && decide (5 ≤ a.antecedencia) && !a.deliberacaoContraria

/-- May the authority publish an aviso? Either it is in the approved annual plan (programmes that
have one), or it went to the CIC permanente (`outOfPlanNoticeOk`), or (Programa Mar only) there is
a catastrophe-type exceptional and unforeseeable event («atendíveis face às exigências de boa
gestão», the input `exceptionalEventAccepted`).
Source: DL 5/2023 [corpo] art. 15 n.º 1 b) and n.º 6 (vigor 2026-02-18). -/
def avisoMayBePublished (p : Programa) (inApprovedPlan : Bool) (a : AvisoForaDoPlano)
    (exceptionalEventAccepted : Bool) : Bool :=
  (hasAnnualPlan p && inApprovedPlan)
  || outOfPlanNoticeOk a
  || (p == .mar && exceptionalEventAccepted)

/-- Outside the plan, the parecer and the notice are not enough: the proposal of the Government
member is needed, and the CIC must not have decided against it. -/
example : avisoMayBePublished .tematico false ⟨true, true, 5, false⟩ false = true ∧
    avisoMayBePublished .tematico false ⟨false, true, 5, false⟩ false = false ∧
    avisoMayBePublished .tematico false ⟨true, true, 5, true⟩ false = false := by decide

/-- Earliest publication, in working days after the authority's initiative, when the parecer is issued after
`parecerDays` working days and the CIC permanente receives the aviso immediately afterwards. -/
def earliestPublication (initiative parecerDays : Nat) : Nat := initiative + parecerDays + 5

/-- With an on-time parecer, an out-of-plan aviso can be published within 10 working days of the initiative. -/
theorem earliest_publication_bound (i d : Nat) (h : parecerOnTime d = true) : earliestPublication i d ≤ i + 10 := by
  simp [parecerOnTime, earliestPublication] at *; omega

/-- A Programa Mar aviso is never "in the annual plan": outside the way of the CIC permanente it
needs the exceptional event. -/
theorem mar_never_in_plan (b : Bool) (a : AvisoForaDoPlano) (h : outOfPlanNoticeOk a = false) :
    avisoMayBePublished .mar b a false = false := by
  simp [avisoMayBePublished, hasAnnualPlan, h]

/-! ## Monitoring committees (art. 22) and simplified costs (art. 15 n.º 1 l)) -/

/-- Source: DL 5/2023 [corpo] art. 22 n.º 1 b) (vigor 1900-01-01). The committee may approve (and, per art. 15
n.º 1 l), the authority may propose) exemption from the simplified-cost option for research and innovation operations
with total cost up to 200 000 €. Cost in cents. -/
def simplifiedCostExemptionPossible (researchAndInnovation : Bool) (totalCost : Cents) : Bool :=
  researchAndInnovation && decide (totalCost ≤ 20000000)

/-- Source: DL 5/2023 [corpo] art. 15 n.º 1 l) (vigor 2026-02-18). The authority defines and proposes the exemptions
within the same limit, to the monitoring committee. -/
def exemptionProposalAdmissible (researchAndInnovation : Bool) (totalCost : Cents) : Bool :=
  simplifiedCostExemptionPossible researchAndInnovation totalCost

/-- What the monitoring committee does with a reprogramming proposal. -/
inductive CommitteeAct | approves | opinionOnly
  deriving DecidableEq, Repr

/-- Source: DL 5/2023 [corpo] art. 22 n.º 1 c) e n.º 2 (vigor 1900-01-01). The committee approves reprogramming
proposals, except for the Programa Mar where it only issues an opinion. -/
def reprogrammingCommitteeAct : Programa → CommitteeAct
  | .mar => .opinionOnly
  | _ => .approves

/-! ## ITI CIM/AM contracts (art. 34) -/

/-- Source: DL 5/2023 [corpo] art. 34 n.º 6 (vigor 1900-01-01). At programme level, the first two axes of the action
plans receive at least 75 % of the resources of objetivo específico 5.1 under the ITI CIM/AM (`base`). -/
def concentrationOk (firstTwoAxes base : Cents) : Bool := 75 * base ≤ 100 * firstTwoAxes

/-- The 75 % is a programme average: a plan with 0 of its 20 in the first two axes fails alone, yet together with a
plan of 90 (all in the first two axes) the programme total is 90 of 110 and complies. -/
theorem average_not_per_plan :
    concentrationOk 0 20 = false ∧ concentrationOk (90 + 0) (90 + 20) = true := by decide

/-- Per-plan compliance implies programme-level compliance (sums preserve the inequality). -/
theorem per_plan_implies_average (a b x y : Int) (h1 : 75 * b ≤ 100 * a) (h2 : 75 * y ≤ 100 * x) :
    75 * (b + y) ≤ 100 * (a + x) := by omega

/-- Source: DL 5/2023 [corpo] art. 34 n.º 4 e 5 (vigor 1900-01-01). Content of an action plan proposal: n.º 4 a) to c)
and n.º 5 b) to d) are mandatory, the list of operations (n.º 5 e)) is optional; the three thematic axes of n.º 5 a)
are mandatory. -/
structure PlanoAcao where
  territorio : Bool
  necessidadesEPotencialidades : Bool
  abordagemIntegrada : Bool
  tresEixos : Bool
  planoFinanciamento : Bool
  indicadoresEMetas : Bool
  modeloGovernacao : Bool
  listaOperacoes : Bool

def PlanoAcao.complete (p : PlanoAcao) : Bool :=
  p.territorio && p.necessidadesEPotencialidades && p.abordagemIntegrada && p.tresEixos
  && p.planoFinanciamento && p.indicadoresEMetas && p.modeloGovernacao

/-- Source: DL 5/2023 [corpo] art. 34 n.º 7 (vigor 1900-01-01). The managing authority approves the action plan after
hearing the CCDR and the Agência, I. P. (others only "quando pertinente"). -/
def actionPlanApprovalValid (p : PlanoAcao) (heardCCDR heardAgencia : Bool) : Bool :=
  p.complete && heardCCDR && heardAgencia

/-- Management functions that a CIM/AM may exercise under contract. -/
inductive Funcao | aprovarCandidaturas | validarDespesa | outraGestao
  deriving DecidableEq, Repr

/-- Source: DL 5/2023 [corpo] art. 34 n.º 8 a) (vigor 1900-01-01). Management tasks that may be entrusted to a CIM/AM
exclude approval of candidaturas and validation of expenditure. -/
def delegableToCIM : Funcao → Bool
  | .aprovarCandidaturas | .validarDespesa => false
  | .outraGestao => true

/-- Source: DL 5/2023 [corpo] art. 34 n.º 9 (vigor 1900-01-01). Part of the contracted amount of a
contract that failed its intermediate objectives may move to a contract that met its own. -/
def reallocationAllowed (objectivesMet destinationObjectivesMet : Bool)
    (moved contracted : Cents) : Bool :=
  !objectivesMet && destinationObjectivesMet && decide (0 ≤ moved) && decide (moved < contracted)

/-- Only a part moves, and only to a contract that met its objectives. -/
example : reallocationAllowed false true 40 100 = true ∧
    reallocationAllowed false true 100 100 = false ∧
    reallocationAllowed false false 40 100 = false := by decide

/-! ## Publicity of approved operations in the press (art. 39-A) -/

/-- Kind of programme for art. 39-A n.º 1 b). -/
inductive PubProgram | tematico | fami | regional
  deriving DecidableEq, Repr

/-- Newspapers required. -/
inductive Newspaper
  | localOrRegionalOfConcelho   -- one of the two local/regional newspapers of largest circulation in the concelho
  | nationalLargestPrint        -- one of the two national newspapers of largest print run
  | nationalLargestInRegion     -- one of the two national newspapers of largest circulation in the region
  deriving DecidableEq, Repr

/-- Source: DL 5/2023 [corpo] art. 39-A n.º 1 (vigor 2026-02-18). Newspapers in which an approved operation must be
published; none for technical assistance measures. One local newspaper is enough for an operation in
several concelhos (see the header). -/
def requiredNewspapers (technicalAssistance : Bool) (k : PubProgram) : List Newspaper :=
  if technicalAssistance then []
  else .localOrRegionalOfConcelho ::
    (match k with
     | .tematico | .fami => [.nationalLargestPrint]
     | .regional => [.nationalLargestInRegion])

/-- Source: DL 5/2023 [corpo] art. 39-A n.º 3 (vigor 2026-02-18) and DL 4/2015 [anexo] art. 87 f)
(vigor 1900-01-01). Last day to publish: three months after the signing of the termo de aceitação
or of the grant contract, passed to a day on which the services are open. -/
def publicationEnd (signing : Date) : Date :=
  Date.ofDays (roll calendario.opn (addMonths signing 3).toDays)

/-- Source: DL 5/2023 [corpo] art. 39-A n.º 3 (vigor 2026-02-18). Published by the last day. -/
def publishedInTime (signing publication : Date) : Bool :=
  decide (publication ≤ publicationEnd signing)

/-- Source: DL 5/2023 [corpo] art. 39-A n.º 6 (vigor 2026-02-18). If the newspaper's price exceeds the reference table
(both in cents) the authority is dispensed from publishing, but must justify it in writing; otherwise it must publish. -/
def dispensedByPrice (proposedPrice referencePrice : Cents) : Bool := decide (referencePrice < proposedPrice)

/-- Source: DL 5/2023 [corpo] art. 39-A n.º 1, 3 e 6 (vigor 2026-02-18). The authority is in breach
for one required newspaper on the day `hoje`: the last day has passed without a publication in time,
and it was not dispensed by the price with a written justification. -/
def publicityBreached (signing hoje : Date) (publication : Option Date)
    (proposedPrice referencePrice : Cents) (documented : Bool) : Bool :=
  emFalta (publicationEnd signing) hoje publication &&
    !(dispensedByPrice proposedPrice referencePrice && documented)

/-- The dispensation does not forbid the publication: whoever publishes in time is never in breach,
whatever the price. -/
theorem published_never_in_breach (s h p : Date) (a b : Cents) (doc : Bool)
    (ht : publishedInTime s p = true) : publicityBreached s h (some p) a b doc = false := by
  simp only [publishedInTime, decide_eq_true_eq] at ht
  simp [publicityBreached, emFalta, ht]

/-- Signed on 28 November 2025, price above the table and nothing published: in breach only from 3
March 2026, and only without the justification. -/
example : publicityBreached ⟨2025, 11, 28⟩ ⟨2026, 3, 2⟩ none 50000 40000 false = false ∧
    publicityBreached ⟨2025, 11, 28⟩ ⟨2026, 3, 3⟩ none 50000 40000 false = true ∧
    publicityBreached ⟨2025, 11, 28⟩ ⟨2026, 3, 3⟩ none 50000 40000 true = false := by
  decide +kernel

/-- Source: DL 5/2023 [corpo] art. 39-A n.º 7 (vigor 2026-02-18). Part II of the Código dos Contratos Públicos does
not apply to publicity contracts below the thresholds of Diretiva 2014/24/UE (`threshold` is an input, in cents). -/
def partIIOfCCPApplies (contractValue threshold : Cents) : Bool := decide (threshold ≤ contractValue)

/-- Technical assistance measures need no press publication. -/
theorem ta_no_newspapers : ∀ k ∈ [PubProgram.tematico, .fami, .regional], requiredNewspapers true k = [] := by decide

/-- Every other operation needs two newspapers. -/
theorem other_two_newspapers : ∀ k ∈ [PubProgram.tematico, .fami, .regional], (requiredNewspapers false k).length = 2 := by
  decide

/-- The three-month window: signing on 30 November 2025 gives 28 February 2026 (the last day of the
month), a Saturday, so Monday, 2 March, is in time and 3 March is not. The day of the signing is. -/
theorem window_clamp :
    publishedInTime ⟨2025, 11, 30⟩ ⟨2026, 3, 2⟩ = true ∧
    publishedInTime ⟨2025, 11, 30⟩ ⟨2026, 3, 3⟩ = false ∧
    publishedInTime ⟨2025, 11, 30⟩ ⟨2025, 11, 30⟩ = true := by
  decide +kernel

end Law.Acts.DL_5_2023.P001
