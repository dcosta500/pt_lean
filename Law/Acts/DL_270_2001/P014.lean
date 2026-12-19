import Law.Common
import Law.Prazos.Counting
import Law.Coimas.Ambiente

/-!
# DL 270/2001 (regime of quarries, pedreiras), decreto, arts. 61-A, 65, 68 (batch 014)

## Articles formalized
* 61-A (vigor 2021-07-28): destination of the coimas. Economic contraordenações of art. 59 n.ºs 1–3 →
  RJCE (kept abstract); environmental ones of art. 59 n.ºs 5–7 → Lei 50/2006 (reused:
  `Law.Coimas.Ambiente.split73`, art. 73 n.º 1, 45/30/15/10 %), except coimas applied by a câmara municipal,
  whose whole product goes to the municipality (n.º 3).
* 65 (vigor 2007-10-13): cautelary measures: who may order them for unlicensed (n.º 1) and licensed (n.º 2)
  quarries, the closed list of measure types for a determined period (n.º 3), the electricity cut-off request on
  obstruction (n.º 4), the presumption of urgency and the hearing of at least three days (n.º 5), cessation on
  request after an inspection (n.º 7), the immediate communication (n.º 8), cautelary seizures by the
  environmental coima authority (n.º 9).
* 68 (vigor 1900-01-01): DL 89/90 revoked from the entry into force (n.º 1); review of the portarias de
  cativação within one year of publication (n.º 2), publication 2001-10-06 (DR header shown by the DB).

## Modelling choices and readings
* Money in integer cents (ℕ), as in `Law.Coimas.Ambiente`. Art. 59 paragraphs are given by number; art. 59
  n.º 4 is "(Revogado.)" in the DB (read this session), so 61-A covers every live coima paragraph of art. 59
  (`destination_total`).
* 61-A n.º 3 "Exceptuam-se do disposto no número anterior": the municipal exception attaches only to n.º 2
  (environmental coimas). Economic coimas applied by a câmara follow the RJCE (`camara_irrelevant_economic`).
* The RJCE split itself is not read here (parameter: the result is just the tag `rjce`).
* 65 n.º 2 "com excepção das acções da ASAE e da IGAOT, no âmbito das respectivas competências" is read as:
  ASAE and IGAOT keep their own power to order measures on licensed quarries, within their competences
  (input `withinCompetence`); everyone else goes through the licensing entity.
* Danger ("perigo iminente ou de perigo grave"), justification of the providência ("se justifiquem"),
  possibility of a hearing ("sempre que possível"), adequacy of seizures and whether the circumstances have
  ceased are `Bool` inputs.
* 65 n.º 5: the urgency presumption is stated only for measures "ao abrigo do n.º 2" (licensed quarries); for
  measures under n.º 1 the hearing regime is the general CPA one, not modelled here (`hearingOk` returns
  `none`). The cross-reference to "alínea a) do n.º 1 do artigo 103.º do Código do Procedimento Administrativo"
  is to the CPA in force in 2007 and is not re-stated.
* 65 n.º 8 asks to communicate to "entidade licenciadora da pedreira em causa" also for unlicensed quarries,
  read as the entity that would be competent to license it (note, not a finding).
* 68 n.º 2: "No prazo de um ano contado da publicação" is counted with CC art. 279 c) (`Law.Prazos.addMonths`,
  12 months): 2002-10-06. The duty is long spent; formalized because it is a deadline with a trigger. The entry
  into force of DL 270/2001 is not in these articles: parameter `entryIntoForce`.
* Left out: 65 n.º 6 (police assistance, organisational), the content of Lei 50/2006 art. 42 (n.º 9).

## Findings
None.
-/

namespace Law.Acts.DL_270_2001.P014

open Law

/-! ## Art. 61-A — destination of coimas -/

inductive Destination
  | rjce                       -- repartido nos termos do RJCE
  | lei50 (shares : List Nat)  -- Lei 50/2006 art. 73 n.º 1 shares (FIA, authority, autuante, Estado)
  | municipio (amount : Nat)   -- whole product to the municipality
  deriving DecidableEq, Repr

/-- Source: DL 270/2001 [decreto] art. 61-A n.ºs 1–3 (vigor 2021-07-28). Destination of the product `p`
(cents) of a coima for an offence of art. 59 n.º `para`; `byCamara` = applied by a câmara municipal. -/
def destination (para : Nat) (byCamara : Bool) (p : Nat) : Option Destination :=
  if 1 ≤ para ∧ para ≤ 3 then some .rjce
  else if 5 ≤ para ∧ para ≤ 7 then
    if byCamara then some (.municipio p) else some (.lei50 (Law.Coimas.Ambiente.split73 p))
  else none

/-- Every live coima paragraph of art. 59 (1–3, 5–7; n.º 4 revoked) has a destination. -/
theorem destination_total (para : Nat) (c : Bool) (p : Nat)
    (h : (1 ≤ para ∧ para ≤ 3) ∨ (5 ≤ para ∧ para ≤ 7)) : (destination para c p).isSome := by
  unfold destination
  rcases h with h | h
  · simp [h]
  · have : ¬ (1 ≤ para ∧ para ≤ 3) := by omega
    cases c <;> simp [this, h]

/-- The municipal exception of n.º 3 does not reach economic coimas (n.º 1). -/
theorem camara_irrelevant_economic (para p : Nat) (h : 1 ≤ para ∧ para ≤ 3) :
    destination para true p = destination para false p := by
  simp [destination, h]

/-- Under n.º 3 the municipality receives the whole coima; under n.º 2 the applying authority would receive
only the 30 % share of Lei 50/2006 art. 73 n.º 1 b). -/
theorem municipio_gets_all (para p : Nat) (h : 5 ≤ para ∧ para ≤ 7) :
    destination para true p = some (.municipio p) ∧
    destination para false p = some (.lei50 [p * 45 / 100, p * 30 / 100, p * 15 / 100, p * 10 / 100]) := by
  have : ¬ (1 ≤ para ∧ para ≤ 3) := by omega
  simp [destination, this, h, Law.Coimas.Ambiente.split73]

/-! ## Art. 65 — cautelary measures -/

inductive Authority
  | camara | saude | policia | planoApproval | asae | igaot | licensing | otherInspector
  deriving DecidableEq, Repr

/-- Source: DL 270/2001 [decreto] art. 65 n.ºs 1–2 (vigor 2007-10-13). Whether authority `a` may itself
order cautelary measures. Requires "perigo iminente ou de perigo grave para a segurança, saúde ou ambiente"
(`danger`, applied to licensed quarries by n.º 2 "O disposto no número anterior é aplicável"). Unlicensed:
câmara, saúde, polícia, plan-approval entities, ASAE, IGAOT. Licensed: the licensing entity, and ASAE / IGAOT
within their competences. -/
def mayOrder (licensed danger withinCompetence : Bool) (a : Authority) : Bool :=
  danger &&
  if !licensed then
    a == .camara || a == .saude || a == .policia || a == .planoApproval || a == .asae || a == .igaot
  else
    a == .licensing || ((a == .asae || a == .igaot) && withinCompetence)

/-- Source: DL 270/2001 [decreto] art. 65 n.º 2 (vigor 2007-10-13). For licensed quarries the licensing
entity acts "por iniciativa própria ou a pedido das entidades competentes pela aprovação do plano de pedreira
e das entidades fiscalizadoras". -/
def mayRequestLicensing (a : Authority) : Bool :=
  a == .planoApproval || a == .asae || a == .igaot || a == .otherInspector

/-- For a licensed quarry, câmara, health and police authorities lose the direct power they have over an
unlicensed one, even in imminent danger. -/
theorem licensed_shifts_power (wc : Bool) :
    ∀ a ∈ [Authority.camara, .saude, .policia, .planoApproval],
      mayOrder false true wc a = true ∧ mayOrder true true wc a = false := by
  intro a ha; simp at ha; rcases ha with rfl | rfl | rfl | rfl <;> simp [mayOrder]

/-- No measure, under either paragraph, without the danger condition. -/
theorem no_danger_no_measure (l wc : Bool) (a : Authority) : mayOrder l false wc a = false := by
  simp [mayOrder]

inductive MeasureKind
  | suspensaoLaboracao | encerramentoPreventivo (onlyPart : Bool) | apreensaoEquipamento (onlyPart : Bool)
  deriving DecidableEq, Repr

structure Measure where
  kind : MeasureKind
  periodDays : Option Nat   -- "por determinado período de tempo"

/-- Source: DL 270/2001 [decreto] art. 65 n.º 3 (vigor 2007-10-13). Measures are suspension of work,
preventive closure (whole or part), seizure of equipment by sealing (whole or part), "por determinado
período de tempo": a measure without a determined period is not valid. -/
def measureValid (m : Measure) : Bool := m.periodDays.isSome

/-- Source: DL 270/2001 [decreto] art. 65 n.º 4 (vigor 2007-10-13). On obstruction to the execution of the
measures, the licensing entity may be asked to notify the electricity distributors to cut supply. -/
def mayAskPowerCut (obstruction : Bool) : Bool := obstruction

/-- Source: DL 270/2001 [decreto] art. 65 n.º 5 (vigor 2007-10-13). Measures under n.º 2 are presumed urgent;
the authority must still hear the interested party "sempre que possível", with "prazo não inferior a três
dias". `heard = some k`: hearing with a period of `k` days. `none` = outside this article (n.º 1 measures). -/
def minHearingDays : Nat := 3

def hearingOk (licensed possible : Bool) (heard : Option Nat) : Option Bool :=
  if !licensed then none
  else match heard with
    | some k => some (decide (minHearingDays ≤ k))
    | none => some (!possible)

/-- A hearing with fewer than three days is never compliant; skipping it is compliant only when a hearing
was not possible. -/
theorem hearing_short_bad (p : Bool) (k : Nat) (hk : k < 3) : hearingOk true p (some k) = some false := by
  simp [hearingOk, minHearingDays]; omega

theorem hearing_skip_iff (p : Bool) : hearingOk true p none = some true ↔ p = false := by
  cases p <;> simp [hearingOk]

/-- Source: DL 270/2001 [decreto] art. 65 n.º 7 (vigor 2007-10-13). Cessation "a requerimento do interessado,
após vistoria à exploração em que se demonstre terem cessado as circunstâncias que lhe deram causa". -/
def cessation (requested inspected circumstancesCeased : Bool) : Bool :=
  requested && inspected && circumstancesCeased

/-- No cessation ex officio under n.º 7 (the measure otherwise runs its determined period, n.º 3). -/
theorem no_cessation_without_request (i c : Bool) : cessation false i c = false := by simp [cessation]

/-- Source: DL 270/2001 [decreto] art. 65 n.º 8 (vigor 2007-10-13). Adoption and cessation are communicated
"de imediato" (same day, offset 0) to the licensing entity and the plan-approval entities. -/
def communicationRecipients : List Authority := [.licensing, .planoApproval]
def communicationDelayDays : Nat := 0

/-- Source: DL 270/2001 [decreto] art. 65 n.º 9 (vigor 2007-10-13). The authority competent for the coima of
the environmental offences of art. 59 n.ºs 5–7 may also make the cautelary seizures "que se mostrem
adequadas" (Lei 50/2006 art. 42, not re-stated). -/
def maySeize (art59para : Nat) (isCoimaAuthority adequate : Bool) : Bool :=
  decide (5 ≤ art59para ∧ art59para ≤ 7) && isCoimaAuthority && adequate

/-! ## Art. 68 — revocation and review of portarias -/

/-- Source: DL 270/2001 [decreto] art. 68 n.º 1 (vigor 1900-01-01). DL 89/90 is revoked from the entry into
force of DL 270/2001 (parameter): it applies only to days before it. -/
def dl89_90Applies (entryIntoForce day : Nat) : Bool := decide (day < entryIntoForce)

/-- Publication of DL 270/2001: DR n.º 232/2001, Série I-A de 2001-10-06 (DB header). -/
def publication : Date := ⟨2001, 10, 6⟩

/-- Source: DL 270/2001 [decreto] art. 68 n.º 2 (vigor 1900-01-01). Portarias de cativação under DL 89/90 are
to be revised "no prazo de um ano contado da publicação" (CC 279 c), 12 months). -/
def reviewDeadline : Date := Law.Prazos.addMonths publication 12

theorem reviewDeadline_value : reviewDeadline = ⟨2002, 10, 6⟩ := by decide

end Law.Acts.DL_270_2001.P014
