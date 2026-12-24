import Law.Common

/-!
# Voting majorities and quorums (CRP, Regimento da AR, CSC, Código Civil — condomínio)

## What is formalized (text read from `data/dre.sqlite3`)
Vote counts are natural numbers. For a deliberation of the Assembleia da República we use
* `L` — *número legal* of members (CRP art. 148: 180–230; Lei 14/1979 art. 13 n.º 1: 230),
* `E` — Deputados *em efetividade de funções* (`E ≤ L`; smaller when seats are vacant/suspended),
* `p` — Deputados present, `f` — votes in favour, `a` — votes against; abstentions `p - f - a`.

Majority notions (each with its sources):
* pluralidade de votos, abstentions not counted — CRP art. 116 n.º 3; Regimento AR 1/2023 art. 92
  n.ºs 1–2; CSC (DL 262/1986) art. 386 n.º 1, art. 250 n.º 3, art. 189 n.º 2;
* quorum: CRP art. 116 n.º 2 (maioria do número legal); Regimento art. 58 n.º 1 (1/5, funcionamento),
  n.º 2 (mais de metade em efetividade, deliberação);
* maioria absoluta dos Deputados em efetividade de funções — CRP arts. 136 n.º 2, 168 n.º 5,
  175 b), 192 n.º 4, 195 n.º 1 f), 293 n.º 1; Regimento arts. 13 n.º 4, 23 n.º 3, 217 n.º 5, 223 n.º 2;
* maioria absoluta dos Deputados presentes — Regimento art. 254 n.º 2;
* 2/3 dos presentes (no proviso) — CRP art. 174 n.º 2; Regimento art. 49 n.º 2;
* 2/3 dos presentes desde que superior à maioria absoluta dos em efetividade — CRP arts. 136 n.º 3,
  163 h), 168 n.º 6, 279 n.ºs 2 and 4; Regimento art. 203 n.º 1;
* 2/3 dos em efetividade — CRP arts. 130 n.º 2, 286 n.º 1; Regimento art. 253 n.º 2;
* 4/5 dos em efetividade — CRP art. 284 n.º 2;
* candidacy thresholds 1/10–1/5 — Regimento art. 13 n.º 1;
* CSC arts. 383 n.ºs 1–3 (quorum), 386 n.ºs 1, 3, 4 (majorities in SA), 265 n.º 1 (3/4 in Lda),
  250 n.ºs 1–2 (double votes ≤ 20 % of capital);
* Código Civil (DL 47344/1966) art. 1432 n.ºs 5, 6, 8 and art. 1430 n.º 2 (condomínio).

## FINDINGS
* `quorum_conflict_iff`, `quorum_conflict_one_vacancy`: the Regimento deliberative quorum
  (art. 58 n.º 2: > ½ of Deputies *em efetividade*) is weaker than the constitutional one
  (CRP art. 116 n.º 2: majority of the *número legal*) exactly when `E/2 + 1 ≤ L/2`; with `L = 230`
  a single non-effective seat (`E = 229`) already lets 115 present Deputies deliberate under the
  Regimento but not under the CRP.
* `absEff_not_crpQuorum`: likewise a measure passed by an absolute majority of Deputies em
  efetividade (115 of 229) can be held with fewer than the CRP quorum, whereas `absEff_selfQuorate`
  shows that with no vacancies an absolute-majority vote always satisfies both quorums and plurality.
* `proviso_operative_iff`, `proviso_operative_230`: in the "2/3 of present, provided more than the
  absolute majority" formula the proviso is not redundant: it changes the outcome iff
  `2·⌈2p/3⌉ ≤ E`; for `E = 230` exactly when 172 or fewer Deputies are present. Without it,
  `veto_n3_without_proviso_weaker` shows CRP art. 136 n.º 3 (a "porém exigida" aggravation)
  would be *weaker* than n.º 2 at low attendance; `veto_n3_stronger` shows it is a genuine
  aggravation with the proviso.
* `qualified_min_eq_absEff_min`: for every chamber size the smallest number of yes votes that can
  satisfy the qualified 2/3-present rule equals that of the absolute majority (`E/2+1`, 116 for 230):
  the qualified rule only bites through attendance. (The lower bound is immediate from the definition
  of `qualified`; the content is the witness: a unanimous minimal Regimento quorum — which meets the
  CRP quorum only when `E = L`.) Likewise the first conjunct of `veto_n3_stronger` is definitional.
* `lattice_*`: 4/5 eff ⇒ 2/3 eff ⇒ (2/3 present ∧ > ½ eff) ⇒ > ½ eff ⇒ > ½ present ⇒ plurality,
  for all well-formed counts, each strict (`strict_*` witnesses at E = 230); 2/3-of-present without
  the proviso (CRP 174 n.º 2) is incomparable with absolute majority (`twoThirdsPresent_incomparable`).
* `min_votes_*`: minimal winning yes votes with 230 Deputies: plurality 1, abs. of present
  (Reg. 254) 59, 2/3 of present (CRP 174 n.º 2) 78, abs. eff. 116, qualified 116, 2/3 eff. 154,
  4/5 eff. 184.
* `twoThirds_readings_agree_iff`, `twoThirds_readings_differ_230`: "maioria de dois terços" read as
  `≥ 2/3` vs `> 2/3` differs only when `3f = 2p`; this happens under the qualified rule (p = 174,
  f = 116), so the reading matters for CRP 136 n.º 3 etc.
* `censure_implies_confidence_fails`, `confidence_fails_not_censure`: an absolute-majority censure
  (CRP 195 n.º 1 f) implies that a confidence motion would fail (195 n.º 1 e), never conversely.
* `candidates_le_10_list` (general), `candidates_le_10` (uniform case): Regimento art. 13 n.º 1 (≥ 1/10 signatures each, if no Deputy signs twice)
  allows at most 10 candidacies, whatever `E`.
* CSC: `sq_amend_implies_sa_rule` — the Lda 3/4-of-capital rule (art. 265) implies the SA rules
  (art. 383 n.º 2 quorum and 386 n.º 3 2/3 of votes cast); `sa_second_call_paradox` and
  `paradox_characterization` — under art. 386 n.ºs 3–4 *more votes against* can turn a rejected
  proposal into an approved one, and this happens only by crossing the ½-capital presence line;
  `double_vote_cap_iff`: art. 250 n.º 2's 20 % ceiling is exactly the condition for the
  double-vote holders to have ≤ 1/3 of all votes, so — if art. 265's 3/4 is counted over all votes,
  double votes included — they can block a 3/4 decision but never alone carry a majority
  (`double_vote_blocks_265`); if it is counted over the capital, they cannot block
  (`double_vote_no_block_capital_reading`).
* Condomínio: `condo_presentReading_n6_dead` vs `condo_totalReading_n6_live` — n.º 5 must be read as
  majority of the *total* capital, otherwise n.º 6 ("se não comparecer o número suficiente para se
  obter vencimento") could apply only to a meeting nobody attends; `condo_second_call_min` — on second call a decision can
  pass with just over 1/8 of the building value (126 ‰), and not less.

## Left out
* Who counts as "em efetividade de funções" (Estatuto dos Deputados), secret ballots, the
  d'Hondt seat allocation (Lei 14/1979 art. 16), regional assemblies (CRP 233 n.º 3 has the same
  absolute-majority shape), weighted votes in the Conferência de Líderes (Reg. art. 20).
* CSC vote caps (art. 384 n.º 2 b), impediments (384 n.º 6), unity of vote (385) — not numeric.
-/

namespace Law.Majorias.Votes

/-! ## Well-formed vote counts -/

/-- `f + a ≤ p ≤ E ≤ L`. -/
def WF (L E p f a : Nat) : Prop := f + a ≤ p ∧ p ≤ E ∧ E ≤ L

/-! ## Quorums -/

/-- Source: Decreto de aprovação da Constituição - Diário da República 86/1976 [corpo] art. 116 n.º 2
(vigor 1997-10-05) "As deliberações dos órgãos colegiais são tomadas com a presença da maioria do
número legal dos seus membros." -/
def quorumCRP (L p : Nat) : Prop := 2 * p > L

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 58 n.º 2 (vigor 1900-01-01)
"As deliberações do Plenário são tomadas com a presença de mais de metade dos seus membros em
efetividade de funções." -/
def quorumReg (E p : Nat) : Prop := 2 * p > E

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 58 n.º 1 (vigor 1900-01-01)
"só pode funcionar em reunião plenária com a presença de, pelo menos, um quinto do número de
Deputados em efetividade de funções." -/
def quorumFunc (E p : Nat) : Prop := 5 * p ≥ E

/-! ## Majorities -/

/-- Pluralidade de votos, abstentions not counted.
Source: Decreto de aprovação da Constituição - Diário da República 86/1976 [corpo] art. 116 n.º 3
(vigor 1997-10-05); Regimento da Assembleia da República 1/2023 [anexo] art. 92 n.ºs 1–2
(vigor 1900-01-01); DL 262/1986 [anexo] art. 386 n.º 1 (vigor 1900-01-01). -/
def plurality (f a : Nat) : Prop := f > a

/-- Maioria absoluta dos Deputados em efetividade de funções.
Source: Decreto de aprovação da Constituição - Diário da República 86/1976 [corpo] arts. 136 n.º 2,
175 b), 192 n.º 4, 195 n.º 1 f) (vigor 1997-10-05), 168 n.º 5, 293 n.º 1 (vigor 2004-07-29). -/
def absEff (E f : Nat) : Prop := 2 * f > E

/-- Maioria absoluta dos Deputados presentes.
Source: Regimento da Assembleia da República 1/2023 [anexo] art. 254 n.º 2 (vigor 1900-01-01). -/
def absPresent (p f : Nat) : Prop := 2 * f > p

/-- Dois terços dos presentes (reading "at least 2/3").
Source: Decreto de aprovação da Constituição - Diário da República 86/1976 [corpo] art. 174 n.º 2
(vigor 1997-10-05) "suspensões que a Assembleia deliberar por maioria de dois terços dos Deputados
presentes"; Regimento da Assembleia da República 1/2023 [anexo] art. 49 n.º 2. -/
def twoThirdsPresent (p f : Nat) : Prop := 3 * f ≥ 2 * p

/-- Alternative reading of "maioria de dois terços": strictly more than 2/3. -/
def twoThirdsPresentStrict (p f : Nat) : Prop := 3 * f > 2 * p

/-- "maioria de dois terços dos Deputados presentes, desde que superior à maioria absoluta dos
Deputados em efectividade de funções".
Source: Decreto de aprovação da Constituição - Diário da República 86/1976 [corpo] art. 136 n.º 3
(vigor 1997-10-05), art. 163 h), 168 n.º 6, 279 n.ºs 2 e 4 (vigor 2004-07-29); Regimento da
Assembleia da República 1/2023 [anexo] art. 203 n.º 1. -/
def qualified (E p f : Nat) : Prop := twoThirdsPresent p f ∧ absEff E f

/-- Dois terços dos Deputados em efetividade de funções.
Source: Decreto de aprovação da Constituição - Diário da República 86/1976 [corpo] art. 130 n.º 2
(vigor 1997-10-05), art. 286 n.º 1 (vigor 1989-08-07); Regimento da Assembleia da República 1/2023
[anexo] art. 253 n.º 2. -/
def twoThirdsEff (E f : Nat) : Prop := 3 * f ≥ 2 * E

/-- Quatro quintos dos Deputados em efetividade de funções.
Source: Decreto de aprovação da Constituição - Diário da República 86/1976 [corpo] art. 284 n.º 2
(vigor 1992-11-30). -/
def fourFifthsEff (E f : Nat) : Prop := 5 * f ≥ 4 * E

instance (L p : Nat) : Decidable (quorumCRP L p) := by unfold quorumCRP; infer_instance
instance (E p : Nat) : Decidable (quorumReg E p) := by unfold quorumReg; infer_instance
instance (f a : Nat) : Decidable (plurality f a) := by unfold plurality; infer_instance
instance (E f : Nat) : Decidable (absEff E f) := by unfold absEff; infer_instance
instance (p f : Nat) : Decidable (twoThirdsPresent p f) := by unfold twoThirdsPresent; infer_instance
instance (E p f : Nat) : Decidable (qualified E p f) := by
  unfold qualified twoThirdsPresent absEff; infer_instance

/-- Number of Deputies.
Source: Lei 14/1979 [decreto] art. 13 n.º 1 (vigor 1999-06-27) "O número total de deputados é de
230."; within CRP art. 148 (vigor 1997-10-05) "mínimo de cento e oitenta e o máximo de duzentos e
trinta". -/
def legalAR : Nat := 230

theorem legalAR_in_crp_range : 180 ≤ legalAR ∧ legalAR ≤ 230 := by decide

/-! ## Quorum: Regimento vs Constituição -/

/-- With no vacancies the two deliberative quorums coincide. -/
theorem quorum_agree_full (L p : Nat) : quorumReg L p ↔ quorumCRP L p := Iff.rfl

/-- The CRP quorum always implies the Regimento one (since `E ≤ L`). -/
theorem quorumCRP_imp_reg {L E p : Nat} (h : E ≤ L) : quorumCRP L p → quorumReg E p := by
  unfold quorumCRP quorumReg; omega

/-- **Finding.** There is an attendance satisfying the Regimento quorum but not the CRP one iff
`E/2 + 1 ≤ L/2`. -/
theorem quorum_conflict_iff (L E : Nat) (hE : 0 < E) :
    (∃ p, p ≤ E ∧ quorumReg E p ∧ ¬ quorumCRP L p) ↔ E / 2 + 1 ≤ L / 2 := by
  unfold quorumReg quorumCRP
  constructor
  · rintro ⟨p, h1, h2, h3⟩; omega
  · intro h; exact ⟨E / 2 + 1, by omega, by omega, by omega⟩

/-- **Finding.** With 230 seats, one non-effective seat suffices for the conflict (115 present). -/
theorem quorum_conflict_one_vacancy :
    quorumReg 229 115 ∧ ¬ quorumCRP legalAR 115 := by decide

/-- **Finding.** An absolute majority of effective Deputies need not meet the CRP quorum. -/
theorem absEff_not_crpQuorum :
    WF 230 229 115 115 0 ∧ absEff 229 115 ∧ ¬ quorumCRP 230 115 := by
  unfold WF absEff quorumCRP; omega

/-- Absolute majority of the effective members is self-quorate (Regimento quorum) and beats
plurality; with no vacancy (`E = L`) also the CRP quorum. -/
theorem absEff_selfQuorate {L E p f a : Nat} (w : WF L E p f a) (h : absEff E f) :
    quorumReg E p ∧ plurality f a ∧ quorumFunc E p ∧ (E = L → quorumCRP L p) := by
  unfold WF at w; unfold absEff at h; unfold quorumReg plurality quorumFunc quorumCRP
  refine ⟨by omega, by omega, by omega, by omega⟩

/-! ## The proviso "desde que superior à maioria absoluta" -/

/-- **Finding.** For a given attendance `p`, the proviso can change the outcome (some `f` meets 2/3
of the present but not the absolute majority) iff `2·⌈2p/3⌉ ≤ E`. -/
theorem proviso_operative_iff (E p : Nat) :
    (∃ f, f ≤ p ∧ twoThirdsPresent p f ∧ ¬ absEff E f) ↔ 2 * ((2 * p + 2) / 3) ≤ E := by
  unfold twoThirdsPresent absEff
  constructor
  · rintro ⟨f, h1, h2, h3⟩; omega
  · intro h; exact ⟨(2 * p + 2) / 3, by omega, by omega, by omega⟩

/-- **Finding.** With 230 effective Deputies the proviso is operative iff at most 172 are present. -/
theorem proviso_operative_230 (p : Nat) :
    (∃ f, f ≤ p ∧ twoThirdsPresent p f ∧ ¬ absEff 230 f) ↔ p ≤ 172 := by
  rw [proviso_operative_iff]; omega

/-- **Finding.** Without the proviso, CRP 136 n.º 3 ("Será, porém, exigida…") would be *weaker*
than n.º 2 at low attendance: a quorate 2/3-of-present vote that is not an absolute majority. -/
theorem veto_n3_without_proviso_weaker :
    ∃ p f a, WF 230 230 p f a ∧ quorumCRP 230 p ∧ twoThirdsPresent p f ∧ ¬ absEff 230 f :=
  ⟨116, 78, 0, by unfold WF quorumCRP twoThirdsPresent absEff; omega⟩

/-- With the proviso, 136 n.º 3 is a genuine (strict) aggravation of n.º 2. -/
theorem veto_n3_stronger :
    (∀ E p f, qualified E p f → absEff E f) ∧
    (∃ p f a, WF 230 230 p f a ∧ absEff 230 f ∧ ¬ qualified 230 p f) :=
  ⟨fun _ _ _ h => h.2, ⟨230, 116, 114, by unfold WF absEff qualified twoThirdsPresent; omega⟩⟩

/-! ## The implication lattice -/

theorem lattice_45_23 {E f : Nat} : fourFifthsEff E f → twoThirdsEff E f := by
  unfold fourFifthsEff twoThirdsEff; omega

theorem lattice_23eff_qual {L E p f a : Nat} (w : WF L E p f a) (hE : 0 < E) :
    twoThirdsEff E f → qualified E p f := by
  unfold WF at w; unfold twoThirdsEff qualified twoThirdsPresent absEff; omega

theorem lattice_absEff_absPresent {L E p f a : Nat} (w : WF L E p f a) :
    absEff E f → absPresent p f := by
  unfold WF at w; unfold absEff absPresent; omega

theorem lattice_absPresent_plurality {L E p f a : Nat} (w : WF L E p f a) :
    absPresent p f → plurality f a := by
  unfold WF at w; unfold absPresent plurality; omega

theorem lattice_twoThirdsPresent_absPresent {p f : Nat} (hp : 0 < p) :
    twoThirdsPresent p f → absPresent p f := by
  unfold twoThirdsPresent absPresent; omega

theorem strict_23_45 : twoThirdsEff 230 154 ∧ ¬ fourFifthsEff 230 154 := by
  unfold twoThirdsEff fourFifthsEff; omega
theorem strict_qual_23 : WF 230 230 230 154 0 ∧ qualified 230 230 154 ∧ ¬ twoThirdsEff 230 153 ∧
    qualified 230 229 153 := by
  unfold WF qualified twoThirdsPresent absEff twoThirdsEff; omega
theorem strict_absPresent_absEff :
    WF 230 230 116 59 0 ∧ absPresent 116 59 ∧ ¬ absEff 230 59 := by
  unfold WF absPresent absEff; omega
theorem strict_plurality_absPresent :
    WF 230 230 116 2 1 ∧ plurality 2 1 ∧ ¬ absPresent 116 2 := by
  unfold WF plurality absPresent; omega

/-- 2/3 of present without proviso (CRP 174 n.º 2) is incomparable with absolute majority. -/
theorem twoThirdsPresent_incomparable :
    (twoThirdsPresent 116 78 ∧ ¬ absEff 230 78) ∧ (absEff 230 116 ∧ ¬ twoThirdsPresent 230 116) := by
  unfold twoThirdsPresent absEff; omega

/-! ## Minimal winning numbers of yes votes (230 Deputies, no vacancy) -/

theorem min_votes_plurality :
    (∀ p f a, WF 230 230 p f a → quorumCRP 230 p → plurality f a → 1 ≤ f) ∧
    WF 230 230 116 1 0 ∧ quorumCRP 230 116 ∧ plurality 1 0 := by
  unfold WF quorumCRP plurality; refine ⟨fun _ _ _ _ _ _ => by omega, by omega, by omega, by omega⟩

theorem min_votes_absPresent :
    (∀ p f a, WF 230 230 p f a → quorumCRP 230 p → absPresent p f → 59 ≤ f) ∧
    WF 230 230 116 59 0 ∧ quorumCRP 230 116 ∧ absPresent 116 59 := by
  unfold WF quorumCRP absPresent; refine ⟨fun _ _ _ _ _ _ => by omega, by omega, by omega, by omega⟩

theorem min_votes_twoThirdsPresent :
    (∀ p f a, WF 230 230 p f a → quorumCRP 230 p → twoThirdsPresent p f → 78 ≤ f) ∧
    WF 230 230 116 78 0 ∧ quorumCRP 230 116 ∧ twoThirdsPresent 116 78 := by
  unfold WF quorumCRP twoThirdsPresent
  refine ⟨fun _ _ _ _ _ _ => by omega, by omega, by omega, by omega⟩

theorem min_votes_absEff :
    (∀ f, absEff 230 f → 116 ≤ f) ∧ absEff 230 116 := by
  unfold absEff; exact ⟨fun _ _ => by omega, by omega⟩

theorem min_votes_qualified :
    (∀ p f, qualified 230 p f → 116 ≤ f) ∧ qualified 230 116 116 := by
  unfold qualified absEff twoThirdsPresent; exact ⟨fun _ _ h => by omega, by omega⟩

theorem min_votes_twoThirdsEff :
    (∀ f, twoThirdsEff 230 f → 154 ≤ f) ∧ twoThirdsEff 230 154 := by
  unfold twoThirdsEff; exact ⟨fun _ _ => by omega, by omega⟩

theorem min_votes_fourFifthsEff :
    (∀ f, fourFifthsEff 230 f → 184 ≤ f) ∧ fourFifthsEff 230 184 := by
  unfold fourFifthsEff; exact ⟨fun _ _ => by omega, by omega⟩

/-- **Finding.** For every chamber size `E > 0`, the minimum yes-vote count compatible with the
qualified rule (with quorum) is exactly that of the absolute majority, `E/2 + 1`. -/
theorem qualified_min_eq_absEff_min (E : Nat) (hE : 0 < E) :
    (∀ p f, qualified E p f → E / 2 + 1 ≤ f) ∧
    (∀ f, absEff E f → E / 2 + 1 ≤ f) ∧
    WF E E (E / 2 + 1) (E / 2 + 1) 0 ∧ quorumReg E (E / 2 + 1) ∧ qualified E (E / 2 + 1) (E / 2 + 1) := by
  unfold qualified absEff twoThirdsPresent WF quorumReg
  refine ⟨fun _ _ h => by omega, fun _ h => by omega, by omega, by omega, by omega⟩

/-! ## "maioria de dois terços": ≥ vs > -/

theorem twoThirds_readings_agree_iff (p f : Nat) :
    (twoThirdsPresent p f ↔ twoThirdsPresentStrict p f) ↔ 3 * f ≠ 2 * p := by
  unfold twoThirdsPresent twoThirdsPresentStrict; omega

/-- The readings differ under the qualified rule (174 present, 116 yes). -/
theorem twoThirds_readings_differ_230 :
    WF 230 230 174 116 58 ∧ qualified 230 174 116 ∧ ¬ (twoThirdsPresentStrict 174 116 ∧ absEff 230 116) := by
  unfold WF qualified twoThirdsPresent twoThirdsPresentStrict absEff; omega

/-- The two readings can only differ when `3 ∣ p`. -/
theorem twoThirds_readings_differ_only_mult3 (p f : Nat) (h : p % 3 ≠ 0) :
    twoThirdsPresent p f ↔ twoThirdsPresentStrict p f := by
  unfold twoThirdsPresent twoThirdsPresentStrict; omega

/-! ## Censure vs confidence (CRP art. 195 n.º 1 e), f)) -/

/-- Source: Decreto de aprovação da Constituição - Diário da República 86/1976 [corpo] art. 195 n.º 1
f) (vigor 1997-10-05) "aprovação de uma moção de censura por maioria absoluta dos Deputados em
efectividade de funções"; Regimento da Assembleia da República 1/2023 [anexo] art. 223 n.º 2. -/
def censurePasses (E c : Nat) : Prop := absEff E c

/-- Source: Decreto de aprovação da Constituição - Diário da República 86/1976 [corpo] art. 195 n.º 1
e) (vigor 1997-10-05) "A não aprovação de uma moção de confiança" — under the plurality rule of
art. 116 n.º 3. -/
def confidenceFails (y n : Nat) : Prop := ¬ plurality y n

/-- **Finding.** If the opposition `c` would carry a censure motion, the government's supporters
`y` (disjoint, same chamber) could not carry a confidence motion. -/
theorem censure_implies_confidence_fails {L E p y c : Nat} (w : WF L E p y c) :
    censurePasses E c → confidenceFails y c := by
  unfold WF at w; unfold censurePasses confidenceFails absEff plurality; omega

/-- …but not conversely: a confidence motion can fail (a tie) with the opposition far from 116. -/
theorem confidence_fails_not_censure :
    WF 230 230 230 100 100 ∧ confidenceFails 100 100 ∧ ¬ censurePasses 230 100 := by
  unfold WF confidenceFails censurePasses plurality absEff; omega

/-! ## Candidacies for President of the AR (Regimento art. 13 n.º 1) -/

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 13 n.º 1 (vigor 1900-01-01)
"subscritas por um mínimo de um décimo e um máximo de um quinto do número de Deputados". -/
def candidacyOK (E s : Nat) : Prop := 10 * s ≥ E ∧ 5 * s ≤ E

/-- **Finding.** If no Deputy subscribes two candidacies (`ss` lists the subscriber counts, which
may differ between candidacies; their sum is at most `E`), there are at most 10 candidacies.
Modelling choice: the art. 13 n.º 1 base "número de Deputados" is taken as `E`. -/
theorem candidates_le_10_list (E : Nat) (hE : 0 < E) (ss : List Nat)
    (hs : ∀ s ∈ ss, candidacyOK E s) (hsum : ss.sum ≤ E) : ss.length ≤ 10 := by
  have key : ∀ l : List Nat, (∀ s ∈ l, candidacyOK E s) → l.length * E ≤ 10 * l.sum := by
    intro l
    induction l with
    | nil => intro _; simp
    | cons x t ih =>
      intro h
      have hx := (h x (by simp)).1
      have ht := ih (fun s hs => h s (by simp [hs]))
      simp only [List.length_cons, List.sum_cons, Nat.succ_mul]
      omega
  have h1 := key ss hs
  rcases Nat.lt_or_ge 10 ss.length with hc | hc
  · have : 11 * E ≤ ss.length * E := Nat.mul_le_mul_right E (by omega)
    omega
  · exact hc

/-- Uniform special case of `candidates_le_10_list` (`k` candidacies of `s` subscribers each). -/
theorem candidates_le_10 (E k s : Nat) (hE : 0 < E) (hs : candidacyOK E s) (hk : k * s ≤ E) :
    k ≤ 10 := by
  unfold candidacyOK at hs
  rcases Nat.lt_or_ge 10 k with hc | hc
  · have : 11 * s ≤ k * s := Nat.mul_le_mul_right s (by omega)
    omega
  · exact hc

theorem candidacy_230 (s : Nat) : candidacyOK legalAR s ↔ 23 ≤ s ∧ s ≤ 46 := by
  unfold candidacyOK legalAR; omega

/-! ## Código das Sociedades Comerciais -/

/-- SA quorum for qualified matters on first call (≥ 1/3 of capital present), `P` present capital,
`C` share capital.
Source: DL 262/1986 [anexo] art. 383 n.º 2 (vigor 1900-01-01). -/
def saQuorumFirst (C P : Nat) : Prop := 3 * P ≥ C

/-- Majority of votes cast (abstentions not counted).
Source: DL 262/1986 [anexo] art. 386 n.º 1 (vigor 1900-01-01). -/
def saSimple (f a : Nat) : Prop := f > a

/-- Two thirds of votes cast; with no vote in favour nothing is approved.
Source: DL 262/1986 [anexo] art. 386 n.º 3 (vigor 1900-01-01). -/
def saTwoThirdsCast (f a : Nat) : Prop := 0 < f ∧ 3 * f ≥ 2 * (f + a)

/-- Qualified matters (art. 383 n.º 2) in *second* call: no quorum (383 n.º 3); 2/3 of votes cast
(386 n.º 3) unless ≥ half the capital is present, then simple majority (386 n.º 4).
Source: DL 262/1986 [anexo] arts. 383 n.º 3, 386 n.ºs 3–4 (vigor 1900-01-01). -/
def saSecondCallQualified (C P f a : Nat) : Prop :=
  if 2 * P ≥ C then saSimple f a else saTwoThirdsCast f a

/-- Qualified matters in first call. Source: DL 262/1986 [anexo] arts. 383 n.º 2, 386 n.º 3. -/
def saFirstCallQualified (C P f a : Nat) : Prop := saQuorumFirst C P ∧ saTwoThirdsCast f a

/-- Lda: amendment by 3/4 of the votes of the share capital.
Source: DL 262/1986 [anexo] art. 265 n.º 1 (vigor 2007-11-05). -/
def lda265 (C f : Nat) : Prop := 4 * f ≥ 3 * C

/-- **Finding.** The Lda 3/4-of-capital rule implies both SA first-call requirements. -/
theorem sq_amend_implies_sa_rule {C P f a : Nat} (h0 : 0 < C) (hP : f + a ≤ P) (hC : P ≤ C)
    (h : lda265 C f) :
    saFirstCallQualified C P f a := by
  unfold lda265 at h; unfold saFirstCallQualified saQuorumFirst saTwoThirdsCast; omega

/-- **Finding (quorum paradox).** On second call, extra *votes against* can turn a rejected
qualified-matter proposal into an approved one (C = 100, 30 for; 16 → 20 against). -/
theorem sa_second_call_paradox :
    ¬ saSecondCallQualified 100 46 30 16 ∧ saSecondCallQualified 100 50 30 20 := by
  unfold saSecondCallQualified saSimple saTwoThirdsCast; decide

/-- …and this can only happen by crossing the half-capital line. -/
theorem paradox_characterization {C s f a a' : Nat} (ha : a ≤ a')
    (hfail : ¬ saSecondCallQualified C (f + a + s) f a)
    (hpass : saSecondCallQualified C (f + a' + s) f a') :
    2 * (f + a + s) < C ∧ C ≤ 2 * (f + a' + s) := by
  unfold saSecondCallQualified saSimple saTwoThirdsCast at *
  have hf : 0 < f := by
    split at hpass <;> omega
  by_cases h1 : 2 * (f + a + s) ≥ C <;> by_cases h2 : 2 * (f + a' + s) ≥ C <;> simp_all <;> omega

/-- Double votes in an Lda: holders of quotas `q` (≤ 20 % of capital `C`) get 2 votes per cent.
Source: DL 262/1986 [anexo] art. 250 n.ºs 1–2 (vigor 1998-11-11). -/
def ldaTotalVotes (C q : Nat) : Nat := C + q

/-- **Finding.** The 20 % ceiling is exactly the condition that double-vote holders have at most
one third of all votes. -/
theorem double_vote_cap_iff (C q : Nat) :
    5 * q ≤ C ↔ 3 * (2 * q) ≤ ldaTotalVotes C q := by
  unfold ldaTotalVotes; omega

/-- **Finding.** With the maximal 20 % the double-vote block (1/3 of votes) can block a 3/4
decision but never alone carries a majority. Modelling choice: "três quartos dos votos
correspondentes ao capital social" (art. 265 n.º 1) is read as 3/4 of *all* votes `V = C + q`
(double votes included); under the other reading (3/4 of `C`), see
`double_vote_no_block_capital_reading`. -/
theorem double_vote_blocks_265 (C : Nat) (hC : 0 < C) (h5 : 5 ∣ C) :
    let q := C / 5
    let V := ldaTotalVotes C q
    4 * (V - 2 * q) < 3 * V ∧ ¬ (2 * (2 * q) > V) := by
  intro q V
  obtain ⟨k, rfl⟩ := h5
  simp only [q, V, ldaTotalVotes]
  have : 5 * k / 5 = k := by omega
  rw [this]; omega

/-- Under the alternative reading of art. 265 n.º 1 (3/4 of the capital `C`, `lda265`), the other
members (`C - q` votes) carry the amendment alone, so the block disappears: the 1/3 finding depends
on the reading. -/
theorem double_vote_no_block_capital_reading (C : Nat) (h5 : 5 ∣ C) :
    lda265 C (C - C / 5) := by
  obtain ⟨k, rfl⟩ := h5
  have : 5 * k / 5 = k := by omega
  unfold lda265; rw [this]; omega

/-! ## Condomínio (CC art. 1432) -/

/-- Reading T of n.º 5: majority of the votes of the *total* capital `V` (permilagem).
Source: DL 47344/1966 [anexo] art. 1432 n.º 5 (vigor 2022-04-10) "As deliberações são tomadas, salvo
disposição especial, por maioria dos votos representativos do capital investido."; votes per
art. 1430 n.º 2 (vigor 1900-01-01). -/
def condoTotal (V F : Nat) : Prop := 2 * F > V

/-- Reading P of n.º 5: majority of the votes of those present `P`. -/
def condoPresent (P F : Nat) : Prop := 2 * F > P

/-- "número de condóminos suficiente para se obter vencimento" under each reading: some vote of
the present could win. -/
def sufficientT (V P : Nat) : Prop := ∃ F, F ≤ P ∧ condoTotal V F
def sufficientP (P : Nat) : Prop := ∃ F, F ≤ P ∧ condoPresent P F

/-- Second call. Source: DL 47344/1966 [anexo] art. 1432 n.º 6 (vigor 2022-04-10) "maioria de votos
dos condóminos presentes, desde que estes representem, pelo menos, um quarto do valor total do
prédio". -/
def condoSecond (V P F : Nat) : Prop := 2 * F > P ∧ 4 * P ≥ V

/-- **Finding.** Under reading P, attendance is always "sufficient" as soon as anyone attends, so
n.º 6 could apply only when nobody attends at all. -/
theorem condo_presentReading_n6_dead (P : Nat) (hP : 0 < P) : sufficientP P :=
  ⟨P, Nat.le_refl P, by unfold condoPresent; omega⟩

/-- **Finding.** Under reading T, n.º 6 applies exactly when present capital is ≤ half. -/
theorem condo_totalReading_n6_live (V P : Nat) : ¬ sufficientT V P ↔ 2 * P ≤ V := by
  unfold sufficientT condoTotal
  constructor
  · intro h
    rcases Nat.lt_or_ge V (2 * P) with hc | hc
    · exact absurd ⟨P, Nat.le_refl P, hc⟩ h
    · exact hc
  · rintro h ⟨F, h1, h2⟩; omega

/-- **Finding.** On second call a decision needs strictly more than 1/8 of the building value,
and 126 ‰ suffice. -/
theorem condo_second_call_min :
    (∀ V P F, condoSecond V P F → 8 * F > V) ∧ condoSecond 1000 250 126 ∧
    (∀ P, ¬ condoSecond 1000 P 125) := by
  unfold condoSecond
  exact ⟨fun _ _ _ h => by omega, by omega, fun _ h => by omega⟩

/-- Unanimity substitute. Source: DL 47344/1966 [anexo] art. 1432 n.º 8 (vigor 2022-04-10)
"unanimidade dos condóminos presentes desde que estes representem, pelo menos, dois terços do
capital investido". -/
def condoUnanimityPresent (V P F : Nat) : Prop := F = P ∧ 3 * P ≥ 2 * V

/-- The n.º 8 substitute implies the ordinary n.º 5 (reading T) majority. -/
theorem condo_n8_implies_n5 {V P F : Nat} (hV : 0 < V) (h : condoUnanimityPresent V P F) :
    condoTotal V F := by
  unfold condoUnanimityPresent at h; unfold condoTotal; omega

end Law.Majorias.Votes
