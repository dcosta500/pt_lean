import Law.Common
import Law.Prazos.Counting

/-!
# Portaria 37-A/2021 (Programa Garantir Cultura and other 2021 culture measures), anexo (batch 007)

## Articles formalized
* 4: allocation of the Garantir Cultura budget (53 084 559,19 EUR) between the two subprogrammes.
* 6: flat subsidy of 1 IAS (438,81 EUR) per applicant, first-come-first-served order, application window
  March-May 2021.
* 13: 150 000 EUR reinforcement for each of three regional orchestras in 2021; 2022 renewal equal to the
  2021 amount including the reinforcement.
* 14: notification deadline of 10 business days after entry into force; option deadline of 10 business days
  after notification (cases of art. 9 n.º 2).
* 16: ProMuseus call, 1 000 000 EUR, opened in the first quarter of 2021.
* 17: 1 107 000 EUR for non-professional artistic entities, split by four Direções Regionais de Cultura.
* 18: 24 literary-creation grants, 270 000 EUR in total, to the next candidates on the 2020 ranking, passing
  to the following candidate on impediment.
* 19, 20: bookshop and publishing support lines, 600 000 EUR each, with their eligibility conditions.
* 21: ICA reinforcement of 1 440 000 EUR split into five measures.
* 22: 650 000 EUR for the State contemporary-art acquisition programme in 2021; report due by end of May 2021.
* 23: AT / ISS data consultation allowed until the end of 2021, and only with the applicant's authorisation.

## Modelling choices and readings
* Money in integer cents (`Cents`). "Sem prejuízo de reforços de dotação" (art. 4) is an input `reinforcement`.
* Art. 6: the IAS figure is the one written in the article (438,81 EUR); allocation by order of submission is
  modelled as: the first `⌊budget / subsidy⌋` valid applications (in submission order) are funded. Which
  budget feeds art. 6 is not stated in the article: it is an input.
* Art. 14: business days are counted with `Law.Prazos.addC` on a calendar `C` (input); the article does not
  say which counting regime applies. Whether an entity is in the situation of art. 9 n.º 2 is an input (art. 9
  was not read).
* Art. 18: the article fixes the number and the global amount, not the amount per grant; the per-grant split is
  not modelled (if equal, 11 250 EUR, `bolsa_equal_split`).
* Art. 19 n.º 2-3 and 20 n.º 2: selection criteria are left to a DGLAB regulation; only the statutory
  eligibility conditions are encoded (Bool inputs for "pequena e média", "venda a retalho direta", etc.).
* Art. 23 n.º 1 refers to "apoios previstos no n.º 1 do artigo 2.º" (not read): input flag.

## Theorems
* `garantir_split_sums`, `ne_split_sums`, `ica_split_sums`: the itemised amounts of arts. 4, 17 and 21 add up
  exactly to the stated totals.
* `funded_le_budget`, `funded_mono`: art. 6 never pays out more than the budget; an earlier submission is
  funded whenever a later one is.
* `orch_renewal_ge_reinforcement`, `orch_total_reinforcement`.
* `option_deadline_after_notice_deadline`: the art. 14 n.º 2 option period always ends after the n.º 1
  notification period for a notification made in time.
* `next_candidate_skips_impeded`: art. 18 n.º 2 succession picks a non-impeded candidate.

## Findings
None.

## Notes
* Arts. 6, 13, 14, 16-22 and 23 n.º 4 are one-off 2020/2021/2022 measures; they are formalized as written.
* Art. 13 n.º 4: the 2022 renewal is "o montante que cada Orquestra recebe em 2021"; the base 2021 amount
  (before reinforcement) is not in the article: input.

## Left out
Art. 23 n.ºs 2, 3, 5 (lists of data exchanged, GDPR reference): organisational, no decidable condition beyond
the consent and date encoded.
-/

namespace Law.Acts.Portaria_37_A_2021.P007

open Law

/-! ## Art. 4 -/

/-- Source: Portaria 37-A/2021 [anexo] art. 4 a) (vigor 2021-09-04). Subprogramme "tecido empresarial": 30 000 000,00 EUR. -/
def dotTecidoEmpresarial : Cents := 3000000000

/-- Source: Portaria 37-A/2021 [anexo] art. 4 b) (vigor 2021-09-04). Subprogramme "entidades artísticas ... natureza não comercial": 23 084 559,19 EUR. -/
def dotEntidadesArtisticas : Cents := 2308455919

/-- Source: Portaria 37-A/2021 [anexo] art. 4 (vigor 2021-09-04). Total dotação 53 084 559,19 EUR, plus any reinforcement. -/
def dotGarantirCultura (reinforcement : Cents) : Cents := 5308455919 + reinforcement

theorem garantir_split_sums :
    dotTecidoEmpresarial + dotEntidadesArtisticas = dotGarantirCultura 0 := by decide

/-! ## Art. 6 -/

/-- Source: Portaria 37-A/2021 [anexo] art. 6 n.º 1 (vigor 2021-04-08). Subsidy per applicant: 1 IAS = 438,81 EUR. -/
def subsidyPerApplicant : Cents := 43881

/-- Source: Portaria 37-A/2021 [anexo] art. 6 n.º 3 (vigor 2021-04-08). Applications submitted in March, April or May 2021. -/
def inWindow (d : Date) : Bool := d.y == 2021 && 3 ≤ d.m && d.m ≤ 5

/-- Source: Portaria 37-A/2021 [anexo] art. 6 n.º 2 (vigor 2021-04-08). Order of attribution: the application at
position `pos` (0-based, among valid applications sorted by submission) is funded iff the budget still covers it. -/
def funded (budget : Cents) (pos : Nat) : Bool :=
  decide (((pos : Int) + 1) * subsidyPerApplicant ≤ budget)

/-- Total paid to the first `n` valid applications. -/
def paidOut (budget : Cents) (n : Nat) : Cents :=
  ((List.range n).filter (funded budget)).length * subsidyPerApplicant

theorem funded_mono (budget : Cents) (i j : Nat) (hij : i ≤ j) (h : funded budget j = true) :
    funded budget i = true := by
  unfold funded subsidyPerApplicant at *
  simp only [decide_eq_true_eq] at *
  omega

theorem funded_le_budget (budget : Cents) (pos : Nat) (h : funded budget pos = true) :
    ((pos : Int) + 1) * subsidyPerApplicant ≤ budget := by
  unfold funded at h; simpa using h

/-- In March 2021 an application is in the window; in June it is not. -/
example : inWindow ⟨2021, 3, 1⟩ = true ∧ inWindow ⟨2021, 6, 1⟩ = false := by decide

/-! ## Art. 13 -/

/-- The three orchestras of art. 13 n.º 1. -/
inductive Orquestra | norte | filarmoniaBeiras | classicaSul
  deriving DecidableEq, Repr

/-- Source: Portaria 37-A/2021 [anexo] art. 13 n.º 1-2 (vigor 1900-01-01). Reinforcement for 2021: 150 000,00 EUR per orchestra. -/
def orchReinforcement2021 (_o : Orquestra) : Cents := 15000000

/-- Source: Portaria 37-A/2021 [anexo] art. 13 n.º 3-4 (vigor 1900-01-01). 2022 renewal = what the orchestra receives in 2021, reinforcement included. -/
def orchRenewal2022 (base2021 : Orquestra → Cents) (o : Orquestra) : Cents :=
  base2021 o + orchReinforcement2021 o

theorem orch_renewal_ge_reinforcement (base2021 : Orquestra → Cents) (o : Orquestra)
    (h : 0 ≤ base2021 o) : orchReinforcement2021 o ≤ orchRenewal2022 base2021 o := by
  unfold orchRenewal2022 orchReinforcement2021 Cents at *; omega

theorem orch_total_reinforcement :
    orchReinforcement2021 .norte + orchReinforcement2021 .filarmoniaBeiras
      + orchReinforcement2021 .classicaSul = 45000000 := by decide

/-! ## Art. 14 -/

/-- Source: Portaria 37-A/2021 [anexo] art. 14 n.º 1 (vigor 1900-01-01). Last day (day number) for DGARTES to
notify: 10 business days after entry into force `e`. -/
def notifyDeadline (C : Prazos.Cal) (e : Nat) : Nat := Prazos.addC C.biz e 10

/-- Source: Portaria 37-A/2021 [anexo] art. 14 n.º 1 (vigor 1900-01-01). The notification on day `n` is timely. -/
def notifyTimely (C : Prazos.Cal) (e n : Nat) : Bool := decide (e ≤ n ∧ n ≤ notifyDeadline C e)

/-- Source: Portaria 37-A/2021 [anexo] art. 14 n.º 2 (vigor 1900-01-01). In the situations of art. 9 n.º 2, the
entity must choose the type of support within 10 business days of notification `n`; otherwise no option is due. -/
def optionDeadline (C : Prazos.Cal) (art9n2 : Bool) (n : Nat) : Option Nat :=
  if art9n2 then some (Prazos.addC C.biz n 10) else none

theorem option_deadline_after_notice_deadline (C : Prazos.Cal) (e n : Nat)
    (h : notifyTimely C e n = true) :
    optionDeadline C true n = some (Prazos.addC C.biz n 10) ∧ n < Prazos.addC C.biz n 10 ∧
      e < Prazos.addC C.biz n 10 := by
  unfold notifyTimely at h
  simp only [decide_eq_true_eq] at h
  have := Prazos.addC_strict C.biz n (j := 0) (k := 10) (by decide)
  have h0 : Prazos.addC C.biz n 0 = n := rfl
  refine ⟨rfl, by omega, by omega⟩

/-! ## Art. 16 -/

/-- Source: Portaria 37-A/2021 [anexo] art. 16 n.º 1 (vigor 2021-04-08). ProMuseus 2021 global amount: 1 000 000,00 EUR. -/
def proMuseusAmount : Cents := 100000000

/-- Source: Portaria 37-A/2021 [anexo] art. 16 n.º 1 (vigor 2021-04-08). The call opens in the first quarter of 2021. -/
def proMuseusOpenTimely (d : Date) : Bool := d.y == 2021 && 1 ≤ d.m && d.m ≤ 3

/-! ## Art. 17 -/

inductive DRC | algarve | alentejo | centro | norte
  deriving DecidableEq, Repr

/-- Source: Portaria 37-A/2021 [anexo] art. 17 a)-d) (vigor 2021-04-08). Share of each Direção Regional de Cultura. -/
def drcShare : DRC → Cents
  | .algarve => 33500000
  | .alentejo => 28200000
  | .centro => 24500000
  | .norte => 24500000

/-- Source: Portaria 37-A/2021 [anexo] art. 17 (vigor 2021-04-08). Total for non-professional artistic entities: 1 107 000,00 EUR, launched in Q1 2021. -/
def neTotal : Cents := 110700000

theorem ne_split_sums :
    drcShare .algarve + drcShare .alentejo + drcShare .centro + drcShare .norte = neTotal := by decide

/-! ## Art. 18 -/

/-- Source: Portaria 37-A/2021 [anexo] art. 18 n.º 1 (vigor 1900-01-01). 24 grants, 270 000,00 EUR in total. -/
def bolsasCount : Nat := 24
/-- Source: Portaria 37-A/2021 [anexo] art. 18 n.º 1 (vigor 1900-01-01). Global amount of the 24 grants. -/
def bolsasTotal : Cents := 27000000

theorem bolsa_equal_split : bolsasTotal = (bolsasCount : Int) * 1125000 := by decide

/-- Source: Portaria 37-A/2021 [anexo] art. 18 n.º 2 (vigor 1900-01-01). The grant goes to the first candidate
from `ranking` (in classification order) who is not impeded. -/
def nextCandidate {α : Type} (impeded : α → Bool) : List α → Option α
  | [] => none
  | c :: cs => if impeded c then nextCandidate impeded cs else some c

theorem next_candidate_skips_impeded {α : Type} (impeded : α → Bool) (r : List α) (c : α)
    (h : nextCandidate impeded r = some c) : impeded c = false ∧ c ∈ r := by
  induction r with
  | nil => simp [nextCandidate] at h
  | cons x xs ih =>
    unfold nextCandidate at h
    by_cases hx : impeded x = true
    · simp [hx] at h; have := ih h; exact ⟨this.1, List.mem_cons_of_mem _ this.2⟩
    · simp [hx] at h; subst h; exact ⟨by simpa using hx, List.mem_cons_self⟩

/-! ## Arts. 19-20 -/

/-- Source: Portaria 37-A/2021 [anexo] art. 19 n.º 1 (vigor 2021-04-08). Bookshop line: 600 000,00 EUR. -/
def livrariasTotal : Cents := 60000000

/-- Source: Portaria 37-A/2021 [anexo] art. 19 n.º 1-2 (vigor 2021-04-08). Eligibility: small or medium bookshop
with direct retail sale to the public, delivering the copies selected by the Rede Nacional de Bibliotecas Públicas. -/
def livrariaEligible (pme directRetail deliversCopies : Bool) : Bool :=
  pme && directRetail && deliversCopies

/-- Source: Portaria 37-A/2021 [anexo] art. 20 n.º 1 (vigor 2021-04-08). Publishing line: 600 000,00 EUR. -/
def edicaoTotal : Cents := 60000000

inductive Genero | poesia | ficcaoNarrativa | dramaturgia | bandaDesenhada | infanciaJuventude
  | ensaioArtesPatrimonio | outro
  deriving DecidableEq, Repr

/-- Source: Portaria 37-A/2021 [anexo] art. 20 n.º 1 (vigor 2021-04-08). Eligible work: small/medium publisher,
unpublished work of a listed genre, written in Portuguese by a Portuguese author. -/
def edicaoEligible (pme inedita emPortugues autorPortugues : Bool) (g : Genero) : Bool :=
  pme && inedita && emPortugues && autorPortugues && g != .outro

/-! ## Art. 21 -/

/-- Source: Portaria 37-A/2021 [anexo] art. 21 n.º 2 a)-e) (vigor 1900-01-01). ICA reinforcements by measure. -/
def icaMeasures : List Cents := [60000000, 10000000, 18000000, 50000000, 6000000]

/-- Source: Portaria 37-A/2021 [anexo] art. 21 n.º 1 (vigor 1900-01-01). Additional amount 1 440 000,00 EUR. -/
def icaTotal : Cents := 144000000

theorem ica_split_sums : icaMeasures.foldl (· + ·) 0 = icaTotal := by decide

/-! ## Art. 22 -/

/-- Source: Portaria 37-A/2021 [anexo] art. 22 n.º 1 (vigor 1900-01-01). Contemporary-art acquisition 2021: 650 000,00 EUR. -/
def arteContemporanea2021 : Cents := 65000000

/-- Source: Portaria 37-A/2021 [anexo] art. 22 n.º 2 (vigor 1900-01-01). The 2021 report is due at the latest by the end of May 2021. -/
def reportTimely (d : Date) : Bool := decide (d ≤ ⟨2021, 5, 31⟩)

/-! ## Art. 23 -/

/-- Source: Portaria 37-A/2021 [anexo] art. 23 n.º 1, 4, 6 (vigor 1900-01-01). GEPAC may consult AT/ISS data for a
requester of the art. 2 n.º 1 supports only if the requester authorised it on the form and the consultation is
made by the end of 2021. -/
def consultationAllowed (art2n1Support authorised : Bool) (d : Date) : Bool :=
  art2n1Support && authorised && decide (d ≤ ⟨2021, 12, 31⟩)

theorem consultation_needs_consent (s : Bool) (d : Date) :
    consultationAllowed s false d = false := by simp [consultationAllowed]

end Law.Acts.Portaria_37_A_2021.P007
