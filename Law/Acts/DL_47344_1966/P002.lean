import Law.Common
import Law.Prazos.Counting
import Law.Civil.ReaisContratos

/-!
# Código Civil (DL 47344/1966, anexo): mortgage, compulsory penalty, partnerships, leases, loan form, deposit, works

## Articles formalized
CC 730 (extinction of a mortgage), 829-A (compulsory penalty), 834 (assignment of assets to creditors), 929 (period
of the right to repurchase), 986, 988, 991, 993, 1013 (civil partnership), 1024, 1038, 1056 (locação), 1069, 1078,
1093, 1102, 1109, 1110-A (urban leases), 1143 (form of loans), 1192 (return of a deposit), 1220 (defects of works).

## Modelling choices and readings
* Periods in months and years end at the end of the corresponding day (CC 279 c), `Law.Prazos.addMonths`): an act is in
  time up to that day, and a period "has elapsed" from the next day on (`decorrido`). "Quinze dias" is two weeks and an
  end on a Sunday or holiday moves to the first open day (CC 279 d) and e), `Law.Prazos.ccEnd`, on `Date.toDays` day
  numbers). For periods in months the transfer of CC 279 e) is not applied. Money is in cents.
* CC 730 b): suspension and interruption of the prescription are outside the file; the dates given are those from
  which the two periods run without interruption. Prescription must be invoked (CC 303), so this is an input.
* CC 829-A n.º 4: interest is simple, on a 365-day year, and nothing runs before a condemnation is final, even for
  stipulated payments, because the text gives no other starting date. Whether n.º 3 (half for the State) also covers
  this interest is not said; both readings are given (`juros4_leituras`).
* CC 834 n.º 2: "no fim da liquidação ou, se … mais de um ano, no termo de cada ano": the years are counted from the
  start of the cession. Read as strict alternatives, the last part-year is never accounted for; see `contas_leituras`.
* CC 986 n.º 3 and 1013 n.º 2: "maioria" is more than half of the heads, as CC 985 n.º 4 says for administrators.
* CC 1024 n.º 1 looks at the period for which the contract is made, not at later renewals.
* CC 1069 n.º 2: "um período de seis meses" is read as at least six monthly payments.
* CC 1078 n.º 5 does not say when the month for the proof of payment starts; it is counted from the payment.
  N.º 6: the due date is the last day of the month after the communication.
* CC 1102 n.º 1 b): "Não ter …, há mais de um ano, …, casa própria" is read as "has been without one for more than a
  year"; `requisitoB_leituras` gives the cases where "has no house that he has held for more than a year" differs.
* CC 1110-A n.º 3: the text does not say what the "três anos anteriores" precede, so the reference date is a
  parameter; `trespasse_leituras` shows that with the 5-year notice of CC 1101 c) the two candidates exclude each other.
* CC 1220 n.º 2: recognition "equivale à denúncia", so it is treated as a denunciation made on the same day;
  `reconhecimento_leituras` compares with recognition at any time.

## Finding
* CC 1102 n.º 3 (`descendente_leituras`): for a termination for the housing of a descendant it requires only alíneas a) and b) of
  n.º 1 and does not mention the payment of one year's rent, which n.º 1 attaches to "O direito de denúncia para
  habitação do senhorio". Depends on reading that phrase as "housing of the landlord", in parallel with "habitação do
  descendente" in n.º 3; if it means "the landlord's right to terminate for housing", the payment is due in both cases.
  CC 1103 n.º 6 does not fill the gap: its indemnity is only for works (CC 1101 b)).

## Left out
CC 692 and 701 beyond the fact that the creditor keeps a right, the form of a waiver (CC 731), mandate rules beyond
the majority vote (986 n.º 3), the content of the equity judgments (829-A n.º 2, 993 n.º 1), CC 1078 n.º 6 in so far as
it says with which rent the debt is paid, CC 1109 n.º 1 "necessárias adaptações".
Triaged: CC 1115, 1116 and 1117, revoked by DL 321-B/1990 and not restored by Lei 6/2006, although the DRE text still
shows them.
-/

namespace Law.Acts.DL_47344_1966.P002

open Law.Prazos (addMonths ccEnd Cal)

/-- A period of `meses` months from `inicio` has fully elapsed on the day `hoje` (CC 279 c): it ends at the end of the
corresponding day. -/
def decorrido (inicio : Date) (meses : Nat) (hoje : Date) : Bool := decide (addMonths inicio meses < hoje)

/-- The act done on `acto` is inside a period of `meses` months from `inicio`. -/
def dentroDe (inicio : Date) (meses : Nat) (acto : Date) : Bool := decide (acto ≤ addMonths inicio meses)

/-- The earlier of two dates. -/
def maisCedo (a b : Date) : Date := if a ≤ b then a else b

theorem addMonths_lt (a b : Date) (j k : Nat) (ha : 1 ≤ a.m ∧ a.m ≤ 12) (hb : 1 ≤ b.m ∧ b.m ≤ 12)
    (h : a.y * 12 + a.m + j < b.y * 12 + b.m + k) : addMonths a j < addMonths b k := by
  have hd : ∀ y m, Date.daysInMonth y m ≤ 31 := by
    intro y m; unfold Date.daysInMonth; split <;> (try split) <;> omega
  show (addMonths a j).key < (addMonths b k).key
  simp only [addMonths, Date.key]
  have h1 := hd (a.y + (a.m - 1 + j) / 12) ((a.m - 1 + j) % 12 + 1)
  have h2 := Nat.min_le_right a.d (Date.daysInMonth (a.y + (a.m - 1 + j) / 12) ((a.m - 1 + j) % 12 + 1))
  omega

/-- Votes of more than half of the heads (the meaning CC 985 n.º 4 gives to "maioria" for administrators). -/
def maisDeMetade (favor total : Nat) : Bool := decide (total < 2 * favor)

/-! ## CC 730 — extinction of a mortgage -/

/-- Source: DL 47344/1966 [anexo] art. 730 b) (vigor 1900-01-01). The prescription in favour of a third person who
acquired the mortgaged property is complete when 20 years have passed since the registration of the acquisition and
5 years since the obligation fell due. -/
def prescricaoCompleta (registoAquisicao vencimento hoje : Date) : Bool :=
  decorrido registoAquisicao 240 hoje && decorrido vencimento 60 hoje

/-- Facts relevant to the extinction of a mortgage. -/
structure Hipoteca where
  obrigacaoExtinta : Bool
  /-- A third person acquired the property: date of registration of the acquisition; `none` while it is still the
  property of the one who gave the mortgage. -/
  registoTerceiro : Option Date
  vencimento : Date
  /-- The third person invoked the prescription (CC 303). -/
  prescricaoInvocada : Bool
  /-- The mortgaged thing perished. The creditor may still have rights under CC 692 and 701. -/
  coisaPereceu : Bool
  /-- The creditor waived the mortgage in the form of CC 731. -/
  renunciaValida : Bool

/-- Source: DL 47344/1966 [anexo] art. 730 a), b), c), d) (vigor 1900-01-01). When a mortgage is extinguished. -/
def hipotecaExtinta (h : Hipoteca) (hoje : Date) : Bool :=
  h.obrigacaoExtinta
    || (match h.registoTerceiro with
        | some r => prescricaoCompleta r h.vencimento hoje && h.prescricaoInvocada
        | none => false)
    || h.coisaPereceu || h.renunciaValida

/-- If the debt falls due in a month more than 15 years after that of the registration, the five-year period is the one that decides; the
twenty years are then always over first. -/
theorem prescricao_vencimento_tardio (r v hoje : Date) (hr : 1 ≤ r.m ∧ r.m ≤ 12) (hv : 1 ≤ v.m ∧ v.m ≤ 12)
    (h : r.y * 12 + r.m + 180 < v.y * 12 + v.m) :
    prescricaoCompleta r v hoje = decorrido v 60 hoje := by
  have := addMonths_lt r v 240 60 hr hv (by omega)
  change (addMonths r 240).key < (addMonths v 60).key at this
  have e : ∀ a b : Date, (a < b) = (a.key < b.key) := fun _ _ => rfl
  simp only [prescricaoCompleta, decorrido, e]
  by_cases h1 : (addMonths v 60).key < hoje.key
  · have : (addMonths r 240).key < hoje.key := by omega
    simp [h1, this]
  · simp [h1]

/-! ## CC 829-A — compulsory penalty -/

/-- Source: DL 47344/1966 [anexo] art. 829-A n.º 1 (vigor 1900-01-01). The court must order the penalty: obligation
of a fact (act or omission) that only the debtor can perform, not one requiring special scientific or artistic
qualities, and a request by the creditor. -/
def deveCondenarSancao (prestacaoDeFacto infungivel especiaisQualidades requerida : Bool) : Bool :=
  prestacaoDeFacto && infungivel && !especiaisQualidades && requerida

/-- The court chooses the unit that suits the case better. -/
inductive UnidadeSancao
  | porDiaDeAtraso | porInfraccao

/-- Source: DL 47344/1966 [anexo] art. 829-A n.ºs 1 and 2 (vigor 1900-01-01). Amount accrued: the sum fixed by the
court (on criteria of reasonableness) for each day of delay or for each infraction. It is owed besides any
compensation for damage. -/
def sancaoAcumulada (u : UnidadeSancao) (valor diasAtraso infraccoes : Nat) : Nat :=
  match u with
  | .porDiaDeAtraso => valor * diasAtraso
  | .porInfraccao => valor * infraccoes

/-- Source: DL 47344/1966 [anexo] art. 829-A n.º 3 (vigor 1900-01-01). Equal shares of creditor and State, in half
cents (so that an odd total is exact). -/
def partesSancao (total : Nat) : Nat × Nat := (total, total)

/-- Source: DL 47344/1966 [anexo] art. 829-A n.º 4 (vigor 1900-01-01). Automatic interest at 5 % a year on a payment
in money, from the day the condemnation becomes final (`none`: not final), in units of 1/(365·100 000) cent. It is
added to default interest or to compensation. -/
def juros829A (capital : Nat) (transito : Option Date) (hoje : Date) : Nat :=
  match transito with
  | some t => capital * 5000 * (hoje.toDays - t.toDays)
  | none => 0

/-- Total interest, same units, when default interest at `taxaMora` milli-percent is also due for `diasMora` days.
Source: DL 47344/1966 [anexo] art. 829-A n.º 4 (vigor 1900-01-01). -/
def jurosTotais (capital taxaMora diasMora : Nat) (transito : Option Date) (hoje : Date) : Nat :=
  capital * taxaMora * diasMora + juros829A capital transito hoje

/-- What the creditor gets of the 5 % interest, in half units: all of it, or half if n.º 3 applies to it too. -/
def juros4Credor (repartidos : Bool) (juros : Nat) : Nat := if repartidos then juros else 2 * juros

/-- The two readings (n.º 3 covers the interest of n.º 4 or not) differ as soon as the sentence is final, one day has
passed and there is capital. -/
theorem juros4_leituras (c : Nat) (t hoje : Date) :
    juros4Credor true (juros829A c (some t) hoje) ≠ juros4Credor false (juros829A c (some t) hoje) ↔
      0 < c ∧ t.toDays < hoje.toDays := by
  simp only [juros4Credor, juros829A, if_true, Bool.false_eq_true, if_false]
  constructor
  · intro h
    refine ⟨Nat.pos_of_ne_zero fun h0 => h (by simp [h0]), Nat.lt_of_not_le fun h0 => h ?_⟩
    rw [Nat.sub_eq_zero_of_le h0]; rfl
  · rintro ⟨h1, h2⟩
    have : 0 < c * 5000 * (hoje.toDays - t.toDays) := Nat.mul_pos (by omega) (by omega)
    omega

/-! ## CC 834 — assignment of assets to creditors -/

inductive ParteCessao
  | cessionarios | devedor

/-- Source: DL 47344/1966 [anexo] art. 834 n.º 1 (vigor 1900-01-01). Powers of administration and disposal over the
assigned assets: the assignees alone, while the assignment lasts. -/
def podeAdministrarEDispor (cessaoMantemSe : Bool) : ParteCessao → Bool
  | .cessionarios => cessaoMantemSe
  | .devedor => !cessaoMantemSe

/-- Source: DL 47344/1966 [anexo] art. 834 n.º 2 (vigor 1900-01-01). The debtor keeps the right to supervise the
management; the assignees have no such right against themselves. -/
def podeFiscalizar : ParteCessao → Bool
  | .devedor => true
  | .cessionarios => false

/-- Ends of the years of the assignment, in months from its start, up to its end `d`. -/
def fimDeCadaAno (d : Nat) : List Nat := (List.range (d / 12)).map fun i => 12 * (i + 1)

/-- Source: DL 47344/1966 [anexo] art. 834 n.º 2 (vigor 1900-01-01). Moments, in months from the start, at which the
debtor is entitled to accounts, for a liquidation that ends after `d` months: at the end or, if it lasts more than a
year, at the end of each year. Literal reading: the second case replaces the first. -/
def contasLiteral (d : Nat) : List Nat := if d ≤ 12 then [d] else fimDeCadaAno d

/-- Source: DL 47344/1966 [anexo] art. 834 n.º 2 (vigor 1900-01-01). Reading used: annual accounts are added to the
final ones. -/
def contasCessao (d : Nat) : List Nat :=
  if d ≤ 12 then [d] else if d % 12 = 0 then fimDeCadaAno d else fimDeCadaAno d ++ [d]

theorem mem_fimDeCadaAno (d : Nat) (h : 0 < d) : d ∈ fimDeCadaAno d ↔ d % 12 = 0 := by
  simp only [fimDeCadaAno, List.mem_map, List.mem_range]
  constructor
  · rintro ⟨i, _, h2⟩; omega
  · intro h2; exact ⟨d / 12 - 1, by omega, by omega⟩

/-- Under the literal reading the end of the liquidation is accounted for only if it lasts at most a year or a whole
number of years; under the reading used it always is. -/
theorem contas_leituras (d : Nat) (h : 0 < d) :
    (d ∈ contasLiteral d ↔ d ≤ 12 ∨ d % 12 = 0) ∧ d ∈ contasCessao d := by
  have hm := mem_fimDeCadaAno d h
  unfold contasLiteral contasCessao
  by_cases h1 : d ≤ 12
  · simp [h1]
  · by_cases h2 : d % 12 = 0
    · simp [h1, h2, hm]
    · simp [h1, h2, hm]

/-! ## CC 929 — period of the right to repurchase (venda a retro) -/

/-- Source: DL 47344/1966 [anexo] art. 929 n.º 1 (vigor 1900-01-01). Legal limit: 2 years from the sale for movables,
5 years for immovables. -/
def limiteRetro (imovel : Bool) (venda : Date) : Date := addMonths venda (if imovel then 60 else 24)

/-- Source: DL 47344/1966 [anexo] art. 929 n.ºs 1 and 2 (vigor 1900-01-01). Last day for the termination. `convencionado`
is the last day agreed, after any extension: a shorter period is respected, a longer one (first agreed or
extended) is cut down to the limit. -/
def fimRetro (imovel : Bool) (venda : Date) (convencionado : Option Date) : Date :=
  match convencionado with
  | some c => maisCedo c (limiteRetro imovel venda)
  | none => limiteRetro imovel venda

/-- Source: DL 47344/1966 [anexo] art. 929 n.ºs 1 and 2 (vigor 1900-01-01). Termination exercised in time. -/
def retroTempestiva (imovel : Bool) (venda : Date) (convencionado : Option Date) (exercicio : Date) : Bool :=
  decide (exercicio ≤ fimRetro imovel venda convencionado)

/-- No agreement, however often extended, allows a termination after the legal limit. -/
theorem retro_nunca_alem (i : Bool) (v e : Date) (c : Option Date) (h : retroTempestiva i v c e = true) :
    e ≤ limiteRetro i v := by
  have e' : ∀ a b : Date, (a ≤ b) = (a.key ≤ b.key) := fun _ _ => rfl
  cases c with
  | none => simpa [retroTempestiva, fimRetro] using h
  | some c =>
    simp only [retroTempestiva, fimRetro, maisCedo, decide_eq_true_eq] at h
    split at h
    · rename_i h2; simp only [e'] at *; omega
    · exact h

/-! ## CC 986, 988, 991, 993, 1013 — civil partnership -/

/-- Clause of the partnership contract naming a partner as administrator. -/
structure ClausulaAdministracao where
  /-- A special case of revocation written in the contract has occurred. -/
  casoEspecialVerificado : Bool
  /-- The contract purports to exclude the judicial revocation of n.º 1. -/
  afastaRevogacaoJudicial : Bool

/-- Source: DL 47344/1966 [anexo] art. 986 n.ºs 1 and 2 (vigor 1900-01-01). Whether the clause can be revoked: by the
court, at the request of any other partner, with just cause; or in the special cases of the contract. A clause that
excludes the first way is unlawful and changes nothing. -/
def clausulaRevogavel (c : ClausulaAdministracao) (requeridaPorOutroSocio justaCausa : Bool) : Bool :=
  (requeridaPorOutroSocio && justaCausa) || c.casoEspecialVerificado

theorem afastar_revogacao_sem_efeito (c : ClausulaAdministracao) (b r j : Bool) :
    clausulaRevogavel { c with afastaRevogacaoJudicial := b } r j = clausulaRevogavel c r j := rfl

/-- Source: DL 47344/1966 [anexo] art. 986 n.º 3 (vigor 1900-01-01). An administrator named in a later act can be
removed by a vote of the majority of the partners (other points follow the rules of mandate). -/
def designacaoPosteriorRevogada (favor socios : Nat) : Bool := maisDeMetade favor socios

/-- With two partners, a vote removes the administrator named later only if both agree, himself included if he is a
partner. -/
theorem dois_socios_revogacao (favor : Nat) (h : favor ≤ 2) :
    designacaoPosteriorRevogada favor 2 = true ↔ favor = 2 := by
  simp [designacaoPosteriorRevogada, maisDeMetade]; omega

inductive DireitoFiscalizacao
  /-- Information on the business of the partnership that the partner needs. -/
  | informacoes (necessarias : Bool)
  | consultaDocumentos (pertinentesAosNegocios : Bool)
  | prestacaoDeContas

/-- Source: DL 47344/1966 [anexo] art. 988 n.º 1 (vigor 1900-01-01). Rights of each partner against the
administrators. The clause that purports to remove them is taken as an input and has no effect. -/
def socioTemDireito (_clausulaQueExclui : Bool) : DireitoFiscalizacao → Bool
  | .informacoes n => n
  | .consultaDocumentos p => p
  | .prestacaoDeContas => true

/-- When accounts are given. -/
inductive MomentoContas (α : Type)
  | fimDeCadaAnoCivil
  | estipulado (regra : α)
  /-- N.º 2 fixes no date. -/
  | semDataFixada

/-- Source: DL 47344/1966 [anexo] art. 988 n.º 2 (vigor 1900-01-01). Accounts at the end of each calendar year, unless
the contract says otherwise or the planned duration (months; `none`: not planned) is below one year. -/
def momentoContas {α : Type} (estipulacao : Option α) (duracaoPrevista : Option Nat) : MomentoContas α :=
  match estipulacao, duracaoPrevista with
  | some r, _ => .estipulado r
  | none, some d => if d < 12 then .semDataFixada else .fimDeCadaAnoCivil
  | none, none => .fimDeCadaAnoCivil

/-- Source: DL 47344/1966 [anexo] art. 991 (vigor 1900-01-01). Profit of the year to be attributed to the partners,
in cents: if the contract is silent on its destination, all of it less the sums that a majority vote allocated to the
purposes of the partnership (`none`: the contract governs). -/
def lucroAtribuivel (contratoSilencioso : Bool) (lucro afectado : Nat) (favor socios : Nat) : Option Nat :=
  if contratoSilencioso then some (lucro - if maisDeMetade favor socios then afectado else 0) else none

/-- Share of a partner in that profit by the default rule of CC 992 n.º 1 (proportion of the contributions),
multiplied by the total of the contributions. -/
def quinhao (atribuivel entrada : Nat) : Nat := atribuivel * entrada

/-- The shares add up to exactly the profit to be attributed. -/
theorem quinhoes_esgotam (a : Nat) (entradas : List Nat) :
    (entradas.map (quinhao a)).sum = a * entradas.sum := by
  induction entradas with
  | nil => simp
  | cons x xs ih => simp [quinhao, Nat.mul_add] at ih ⊢; omega

/-- CC 991 sets no limit to the allocation: a majority can leave nothing to distribute, even if one partner votes
against. -/
theorem maioria_pode_afectar_tudo (lucro favor socios : Nat) (h : socios < 2 * favor) :
    lucroAtribuivel true lucro lucro favor socios = some 0 := by
  simp [lucroAtribuivel, maisDeMetade, h]

inductive Divisor
  | terceiro | tribunal
  deriving DecidableEq

inductive CriterioDivisao
  | equidade | estipulado
  deriving DecidableEq

/-- Source: DL 47344/1966 [anexo] art. 993 n.º 1 (vigor 1900-01-01). Agreed division of gains and losses by a third
person: by equity unless otherwise stipulated. If it cannot be made, or was not made in due time, the court makes it,
by equity ("os mesmos juízos"). -/
def quemDivide (criterioEstipulado divisaoImpossivel naoFeitaEmTempo : Bool) : Divisor × CriterioDivisao :=
  if divisaoImpossivel || naoFeitaEmTempo then (.tribunal, .equidade)
  else (.terceiro, if criterioEstipulado then .estipulado else .equidade)

/-- Receipt of the profits by the partner. -/
structure Recebimento where
  data : Date
  /-- Date of a protest against the division, if any. -/
  protesto : Option Date
  /-- The grounds of challenge were unknown to the partner when he received the profits. -/
  causasDesconhecidas : Bool

/-- Source: DL 47344/1966 [anexo] art. 993 n.º 3 (vigor 1900-01-01). The receipt of the profits ends the right to
challenge, unless there was an earlier protest or the grounds were unknown. -/
def recebimentoExtingue (r : Recebimento) : Bool :=
  !((match r.protesto with | some p => decide (p < r.data) | none => false) || r.causasDesconhecidas)

/-- Source: DL 47344/1966 [anexo] art. 993 n.ºs 2 and 3 (vigor 1900-01-01). Challenge, on the day `acto`, of a division
made by a third person: within six months of the day the partner learnt of it, and not barred by a previous receipt. -/
def podeImpugnar (conhecimento acto : Date) (recebimento : Option Recebimento) : Bool :=
  dentroDe conhecimento 6 acto &&
    match recebimento with
    | some r => !(decide (r.data ≤ acto) && recebimentoExtingue r)
    | none => true

/-- Source: DL 47344/1966 [anexo] art. 1013 n.º 2 (vigor 1900-01-01). Decisions of the liquidators: by majority, unless
the partners agreed on another rule (from votes in favour and number of liquidators). By n.º 1 their position is
that of administrators. -/
def decisaoLiquidatarios (regraAcordada : Option (Nat → Nat → Bool)) (favor liquidatarios : Nat) : Bool :=
  match regraAcordada with
  | some r => r favor liquidatarios
  | none => maisDeMetade favor liquidatarios

/-- With one or two liquidators the majority rule is unanimity, so two liquidators who disagree decide nothing. -/
theorem dois_liquidatarios (favor n : Nat) (h : favor ≤ n) (h0 : 0 < n) (h2 : n ≤ 2) :
    decisaoLiquidatarios none favor n = true ↔ favor = n := by
  simp [decisaoLiquidatarios, maisDeMetade]; omega

/-! ## CC 1024, 1038, 1056 — locação -/

/-- Source: DL 47344/1966 [anexo] art. 1024 n.º 1 (vigor 2006-06-27). For the lessor, the letting is an act of ordinary
administration unless made for more than six years (period in months). -/
def administracaoOrdinaria (prazoMeses : Nat) : Bool := decide (prazoMeses ≤ 72)

/-- Position of one of the other co-owners; it does not matter if it came before or after the contract. -/
structure Assentimento where
  manifestado : Bool
  porEscrito : Bool

/-- Source: DL 47344/1966 [anexo] art. 1024 n.º 2 (vigor 2006-06-27). The lease of an undivided property by the
administering co-owner(s) is valid only if all the other co-owners agree in writing, before or after it. -/
def arrendamentoIndivisoValido (restantes : List Assentimento) : Bool :=
  restantes.all fun a => a.manifestado && a.porEscrito

/-- Adding a co-owner who has not agreed in writing makes the lease invalid whatever the others did. No period appears in
the rule: it applies also to a lease that n.º 1 calls ordinary administration. -/
theorem um_consorte_impede (xs ys : List Assentimento) (a : Assentimento)
    (h : (a.manifestado && a.porEscrito) = false) :
    arrendamentoIndivisoValido (xs ++ a :: ys) = false := by
  simp [arrendamentoIndivisoValido, List.all_append, h]

/-- Transfer of the enjoyment of the thing by assignment of the tenant's position, sublease or loan for use. -/
structure Cedencia where
  permitidaPorLei : Bool
  autorizadaPeloLocador : Bool
  /-- Day number of the transfer. -/
  dia : Nat
  /-- Day number of the communication to the lessor, if made. -/
  comunicadaEm : Option Nat

/-- Facts on the performance of the tenant, seen on the day number `hoje`. -/
structure Locatario where
  hoje : Nat
  rendaPaga : Bool
  exameFacultado : Bool
  fimDiverso : Bool
  utilizacaoImprudente : Bool
  tolerouReparacoesUrgentes : Bool
  tolerouObrasDaAutoridade : Bool
  cedencia : Option Cedencia
  /-- He knows of defects, or that a danger threatens the thing or third persons claim rights over it. -/
  conheceVicioPerigoOuPretensao : Bool
  locadorIgnora : Bool
  avisouImediatamente : Bool
  contratoFindo : Bool
  coisaRestituida : Bool

inductive ObrigacaoLocatario
  | a | b | c | d | e | f | g | h | i
  deriving DecidableEq

/-- Source: DL 47344/1966 [anexo] art. 1038 f) (vigor 1900-01-01). Permitted by law or authorised by the lessor. -/
def Cedencia.licita (c : Cedencia) : Bool := c.permitidaPorLei || c.autorizadaPeloLocador

/-- Source: DL 47344/1966 [anexo] art. 1038 g) (vigor 1900-01-01). The communication is late, or still missing after
the fifteen days. -/
def Cedencia.comunicacaoEmFalta (C : Cal) (hoje : Nat) (c : Cedencia) : Bool :=
  match c.comunicadaEm with
  | some k => decide (ccEnd C c.dia 15 < k)
  | none => decide (ccEnd C c.dia 15 < hoje)

/-- Source: DL 47344/1966 [anexo] art. 1038 a) to i) (vigor 1900-01-01). Which obligations of the tenant are breached. -/
def violada (C : Cal) (t : Locatario) : ObrigacaoLocatario → Bool
  | .a => !t.rendaPaga
  | .b => !t.exameFacultado
  | .c => t.fimDiverso
  | .d => t.utilizacaoImprudente
  | .e => !(t.tolerouReparacoesUrgentes && t.tolerouObrasDaAutoridade)
  | .f => match t.cedencia with
    | some c => !c.licita
    | none => false
  | .g => match t.cedencia with
    | some c => c.licita && c.comunicacaoEmFalta C t.hoje
    | none => false
  | .h => t.conheceVicioPerigoOuPretensao && t.locadorIgnora && !t.avisouImediatamente
  | .i => t.contratoFindo && !t.coisaRestituida

theorem ccEnd_15_aberto (C : Cal) (s : Nat) (h : Law.Prazos.ccOpen C (s + 14) = true) : ccEnd C s 15 = s + 14 := by
  simp only [ccEnd, Law.Prazos.roll, show Law.Prazos.ccEff 15 = 14 from rfl]
  exact Law.Prazos.firstFrom_self _ _ _ h

/-- "Quinze dias" are two weeks (CC 279 d): unless the 14th day is a Sunday or holiday, a communication on the 15th day
after the transfer is already late. -/
theorem comunicacao_dia15_tardia (C : Cal) (hoje : Nat) (c : Cedencia)
    (ho : Law.Prazos.ccOpen C (c.dia + 14) = true) (hc : c.comunicadaEm = some (c.dia + 15)) :
    c.comunicacaoEmFalta C hoje = true := by
  simp [Cedencia.comunicacaoEmFalta, hc, ccEnd_15_aberto C c.dia ho]

/-- Source: DL 47344/1966 [anexo] art. 1056 (vigor 1900-01-01). Lease that has lapsed on `caducidade`: if the tenant keeps
the thing for a year (here until `gozoAte`) without opposition of the lessor, the contract is renewed on the terms of
CC 1054: same period as the contract, at most one year. Result: period of the renewal in months. -/
def renovacaoPorManutencao (caducidade gozoAte : Date) (oposicao : Bool) (prazoContrato : Nat) : Option Nat :=
  if decide (addMonths caducidade 12 ≤ gozoAte) && !oposicao then
    some (Law.Civil.ReaisContratos.renewal1054 prazoContrato)
  else none

/-- CC 1053 lets the lessor demand an urban property only six months after most cases of lapse. That day always comes
before the year of CC 1056 is complete, so the two rules leave him time to act (and he can oppose earlier). -/
theorem janela_do_locador (c : Date) (h : 1 ≤ c.m ∧ c.m ≤ 12) : addMonths c 6 < addMonths c 12 :=
  addMonths_lt c c 6 12 h h (by omega)

/-! ## CC 1069, 1078, 1093 — urban leases -/

inductive TituloArrendamento
  /-- Written contract. -/
  | escrito
  /-- No writing, but the tenant proves the lease by any admissible means. -/
  | provadoPeloArrendatario
  /-- Neither: the required form is missing. -/
  | semForma
  deriving DecidableEq

/-- Source: DL 47344/1966 [anexo] art. 1069 n.ºs 1 and 2 (vigor 2019-02-13). The urban lease must be in writing. If the lack
of writing is not attributable to the tenant, he may prove the lease by showing that he uses the place without
opposition of the landlord and has paid the monthly rent for six months. -/
def tituloArrendamento (escrito faltaImputavelAoArrendatario utilizacaoSemOposicao : Bool) (mesesPagos : Nat) :
    TituloArrendamento :=
  if escrito then .escrito
  else if !faltaImputavelAoArrendatario && utilizacaoSemOposicao && decide (6 ≤ mesesPagos) then
    .provadoPeloArrendatario
  else .semForma

/-- During the first five months an unwritten lease cannot be proved under n.º 2, whoever is at fault. -/
theorem sem_prova_antes_de_seis_meses (imp uso : Bool) (m : Nat) (h : m < 6) :
    tituloArrendamento false imp uso m = .semForma := by
  simp [tituloArrendamento]; omega

inductive ParteArrendamento
  | senhorio | arrendatario
  deriving DecidableEq

inductive Encargo
  /-- Current cost of goods or services supplied to the place let. -/
  | correnteDoLocal
  /-- Administration, conservation and use of common parts, or services of common interest. -/
  | partesComuns
  /-- Any other cost. -/
  | outro

structure Estipulacao where
  responsavel : ParteArrendamento
  porEscrito : Bool

/-- Source: DL 47344/1966 [anexo] art. 1078 n.ºs 1, 2 and 3 (vigor 2006-06-27). Who bears a cost: what the parties agreed in
writing; otherwise current costs of the place are the tenant's and, in the lease of an autonomous unit, those of the
common parts are the landlord's. `none`: the article gives no default. -/
def responsavelEncargo (e : Option Estipulacao) (fraccaoAutonoma : Bool) (k : Encargo) : Option ParteArrendamento :=
  let supletivo := match k with
    | .correnteDoLocal => some .arrendatario
    | .partesComuns => if fraccaoAutonoma then some .senhorio else none
    | .outro => none
  match e with
  | some s => if s.porEscrito then some s.responsavel else supletivo
  | none => supletivo

/-- Source: DL 47344/1966 [anexo] art. 1078 n.º 4 (vigor 2006-06-27). The cost is contracted in the name of the one who
must pay it. -/
def contratadoCorrectamente (responsavel titularDoContrato : ParteArrendamento) : Bool :=
  decide (responsavel = titularDoContrato)

/-- Source: DL 47344/1966 [anexo] art. 1078 n.º 5 (vigor 2006-06-27). Cost borne by the tenant but contracted in the name
of the landlord: the landlord must present the proof of payment within one month (counted here from the payment). -/
def comprovativoEmPrazo (responsavel titularDoContrato : ParteArrendamento) (pagamento apresentacao : Date) : Bool :=
  !(decide (responsavel = .arrendatario) && decide (titularDoContrato = .senhorio)) ||
    dentroDe pagamento 1 apresentacao

/-- Source: DL 47344/1966 [anexo] art. 1078 n.º 6 (vigor 2006-06-27). In the case of n.º 5 the tenant's debt falls due
on the last day of the month after that of the landlord's communication (and is paid with the following rent). -/
def vencimentoEncargo (comunicacao : Date) : Date :=
  let p := addMonths ⟨comunicacao.y, comunicacao.m, 1⟩ 1
  ⟨p.y, p.m, Date.daysInMonth p.y p.m⟩

set_option maxHeartbeats 1000000 in
/-- Depending on the day of the communication, the tenant has between 28 and 61 days until the debt falls due. -/
theorem vencimentoEncargo_dias (t : Date) (hv : t.valid = true) (hy : 1 ≤ t.y) :
    t.toDays + 28 ≤ (vencimentoEncargo t).toDays ∧ (vencimentoEncargo t).toDays ≤ t.toDays + 61 := by
  obtain ⟨y, m, d⟩ := t
  simp only at hy
  unfold Date.valid at hv
  have : m = 1 ∨ m = 2 ∨ m = 3 ∨ m = 4 ∨ m = 5 ∨ m = 6 ∨ m = 7 ∨ m = 8 ∨ m = 9 ∨ m = 10 ∨ m = 11 ∨ m = 12 := by
    simp at hv; omega
  cases h1 : Date.isLeap y <;>
  rcases this with rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl <;>
    simp [vencimentoEncargo, Date.daysInMonth, addMonths, Date.toDays, h1] at hv ⊢ <;>
    (try simp [Date.isLeap] at h1) <;> omega

/-- Both bounds are reached: 31 January 2026 and 1 July 2026. -/
theorem vencimentoEncargo_extremos :
    (vencimentoEncargo ⟨2026, 1, 31⟩).toDays = (⟨2026, 1, 31⟩ : Date).toDays + 28 ∧
    (vencimentoEncargo ⟨2026, 7, 1⟩).toDays = (⟨2026, 7, 1⟩ : Date).toDays + 61 := by decide

/-- Source: DL 47344/1966 [anexo] art. 1078 n.º 7 (vigor 2006-06-27). With an agreed fixed monthly sum on account, the
settlement is made every six months: real costs of the six months less six instalments, in cents (positive: the
tenant still owes). -/
def acertoSemestral (quantiaMensal : Cents) (custosReais : Fin 6 → Cents) : Cents :=
  custosReais 0 + custosReais 1 + custosReais 2 + custosReais 3 + custosReais 4 + custosReais 5 - 6 * quantiaMensal

inductive Parentesco
  | linhaRecta
  | colateral (grau : Nat)

/-- A person living in the place let besides the tenant. -/
structure Residente where
  /-- Lives with the tenant in common economy, as a fact. -/
  economiaComumDeFacto : Bool
  uniaoDeFacto : Bool
  /-- Relation of blood or affinity to the tenant. -/
  parenteOuAfim : Option Parentesco
  /-- The law, or a contract not directly about housing, imposes living together or maintenance. -/
  obrigacaoDeConvivenciaOuAlimentos : Bool
  recebeHabitacao : Bool
  servicosHabituaisDaHabitacao : Bool
  arrendatarioForneceAlimentos : Bool
  pagaRetribuicao : Bool

/-- Source: DL 47344/1966 [anexo] art. 1093 n.º 2 (vigor 2006-06-27). Always deemed to live in common economy with the
tenant, even if paying: partner in a de facto union, relatives by blood or affinity in the direct line or up to the
3rd collateral degree, and persons to whom living together or maintenance is owed. -/
def economiaComumPorLei (r : Residente) : Bool :=
  r.uniaoDeFacto || r.obrigacaoDeConvivenciaOuAlimentos ||
    match r.parenteOuAfim with
    | some .linhaRecta => true
    | some (.colateral g) => decide (g ≤ 3)
    | none => false

/-- Source: DL 47344/1966 [anexo] art. 1093 n.º 1 a) and n.º 2 (vigor 2006-06-27). Member of the household. -/
def vivemEmEconomiaComum (r : Residente) : Bool := r.economiaComumDeFacto || economiaComumPorLei r

/-- Source: DL 47344/1966 [anexo] art. 1093 n.º 3 (vigor 2006-06-27). Lodger: outside the household, given housing plus
habitual services related to it, or food, for remuneration. -/
def hospede (r : Residente) : Bool :=
  !vivemEmEconomiaComum r && r.recebeHabitacao &&
    (r.servicosHabituaisDaHabitacao || r.arrendatarioForneceAlimentos) && r.pagaRetribuicao

/-- Source: DL 47344/1966 [anexo] art. 1093 n.º 1 a) and b) (vigor 2006-06-27). Whether this group may live there with the
tenant: household members without limit, and at most three lodgers unless a clause sets another number. -/
def podemResidir (maxHospedesClausula : Option Nat) (rs : List Residente) : Bool :=
  rs.all (fun r => vivemEmEconomiaComum r || hospede r) &&
    decide (rs.countP hospede ≤ maxHospedesClausula.getD 3)

/-- A relative within n.º 2 never uses up one of the lodgers' places, even if he pays for board and lodging. -/
theorem parente_nao_conta (c : Option Nat) (r : Residente) (rs : List Residente) (h : economiaComumPorLei r = true) :
    podemResidir c (r :: rs) = podemResidir c rs := by
  have h1 : vivemEmEconomiaComum r = true := by simp [vivemEmEconomiaComum, h]
  have h2 : hospede r = false := by simp [hospede, h1]
  simp [podemResidir, h1, h2]

/-- Someone outside the household who only rents a room, without services or food, is not a lodger: no group that includes
him is covered by n.º 1 (he needs the authorisation for a sublease, CC 1038 f)). -/
theorem so_quarto_nao_coberto (c : Option Nat) (r : Residente) (rs : List Residente)
    (h : vivemEmEconomiaComum r = false) (h1 : r.servicosHabituaisDaHabitacao = false)
    (h2 : r.arrendatarioForneceAlimentos = false) : podemResidir c (r :: rs) = false := by
  simp [podemResidir, hospede, h, h1, h2]

/-! ## CC 1102 — termination by the landlord for housing -/

/-- Right of the landlord over the property. -/
structure DireitoSenhorio where
  /-- Owner, co-owner or usufructuary. -/
  titular : Bool
  aquisicao : Date
  porSucessao : Bool

/-- Source: DL 47344/1966 [anexo] art. 1102 n.º 1 a) (vigor 2012-11-12). Owner, co-owner or usufructuary for more than two
years, or at any time if acquired by succession. -/
def requisitoA (d : DireitoSenhorio) (hoje : Date) : Bool :=
  d.titular && (decorrido d.aquisicao 24 hoje || d.porSucessao)

/-- Own house in the relevant area (Lisboa, Porto and their neighbouring municipalities, or the municipality itself in
the rest of the country) that meets the housing needs of the person or of his children. -/
inductive CasaPropria
  | nuncaTeve
  | tem (desde : Date)
  | deixouDeTer (em : Date)

/-- Source: DL 47344/1966 [anexo] art. 1102 n.º 1 b) (vigor 2012-11-12). Has been without such a house for more than a
year. -/
def requisitoB (c : CasaPropria) (hoje : Date) : Bool :=
  match c with
  | .nuncaTeve => true
  | .tem _ => false
  | .deixouDeTer em => decorrido em 12 hoje

/-- The other reading of n.º 1 b): has no such house that he has held for more than a year. -/
def requisitoBAlternativo (c : CasaPropria) (hoje : Date) : Bool :=
  match c with
  | .nuncaTeve => true
  | .tem desde => !decorrido desde 12 hoje
  | .deixouDeTer _ => true

/-- The readings differ exactly for a house acquired, or lost, not more than a year ago. -/
theorem requisitoB_leituras (c : CasaPropria) (hoje : Date) :
    requisitoB c hoje ≠ requisitoBAlternativo c hoje ↔
      ∃ d, (c = .tem d ∨ c = .deixouDeTer d) ∧ decorrido d 12 hoje = false := by
  cases c <;> simp [requisitoB, requisitoBAlternativo]

/-- Source: DL 47344/1966 [anexo] art. 1102 n.º 1 (vigor 2012-11-12). Termination for the housing of the landlord: payment
of one year's rent and both requirements (cents). -/
def denunciaHabitacaoSenhorio (rendaMensal pago : Nat) (d : DireitoSenhorio) (casa : CasaPropria) (hoje : Date) : Bool :=
  decide (Law.Civil.ReaisContratos.ind1102 rendaMensal ≤ pago) && requisitoA d hoje && requisitoB casa hoje

/-- Source: DL 47344/1966 [anexo] art. 1102 n.º 3 (vigor 2012-11-12). Termination for the housing of a descendant: alínea a)
for the landlord and alínea b) for the descendant. N.º 3 names no payment. -/
def denunciaHabitacaoDescendente (d : DireitoSenhorio) (casaDoDescendente : CasaPropria) (hoje : Date) : Bool :=
  requisitoA d hoje && requisitoB casaDoDescendente hoje

/-- The other reading: the payment of n.º 1 is a condition of every termination for housing. -/
def denunciaDescendenteComPagamento (rendaMensal pago : Nat) (d : DireitoSenhorio) (casa : CasaPropria) (hoje : Date) :
    Bool :=
  decide (Law.Civil.ReaisContratos.ind1102 rendaMensal ≤ pago) && denunciaHabitacaoDescendente d casa hoje

/-- The readings differ exactly when the requirements are met and less than a year's rent was paid: literally, the same
tenant loses the home with a year's rent if the landlord needs it and with nothing if the landlord's child does. -/
theorem descendente_leituras (r p : Nat) (d : DireitoSenhorio) (c : CasaPropria) (hoje : Date) :
    denunciaHabitacaoDescendente d c hoje ≠ denunciaDescendenteComPagamento r p d c hoje ↔
      p < 12 * r ∧ requisitoA d hoje = true ∧ requisitoB c hoje = true := by
  simp only [denunciaDescendenteComPagamento, denunciaHabitacaoDescendente, Law.Civil.ReaisContratos.ind1102]
  by_cases h : 12 * r ≤ p
  · simp [h]; omega
  · cases requisitoA d hoje <;> cases requisitoB c hoje <;> simp [h] <;> omega

/-! ## CC 1109, 1110-A — non-residential leases -/

/-- A transfer of a business. -/
structure TransferenciaEstabelecimento where
  temporaria : Bool
  onerosa : Bool
  /-- Commercial or industrial establishment installed in the property, whose operation is transferred. -/
  estabelecimentoInstalado : Bool
  /-- The property (or the part of it) is itself held by the transferor under a lease. -/
  localArrendado : Bool
  data : Date

/-- Source: DL 47344/1966 [anexo] art. 1109 n.º 1 (vigor 2006-06-27). Temporary transfer, for consideration, of a property
together with the operation of the establishment in it: governed by the rules on non-residential leases. -/
def locacaoEstabelecimento (t : TransferenciaEstabelecimento) : Bool :=
  t.temporaria && t.onerosa && t.estabelecimentoInstalado

/-- Source: DL 47344/1966 [anexo] art. 1109 n.º 2 (vigor 2006-06-27). In a rented place this transfer needs no authorisation
of the landlord, but must be communicated to him within one month. `none`: n.º 2 does not apply; `some ok`: no
authorisation needed, and whether the communication was in time. -/
def regime1109 (t : TransferenciaEstabelecimento) (comunicacao : Option Date) : Option Bool :=
  if locacaoEstabelecimento t && t.localArrendado then
    some (match comunicacao with | some c => dentroDe t.data 1 c | none => false)
  else none

set_option maxHeartbeats 1000000 in
/-- The month of CC 1109 n.º 2 ends at least 28 days after the transfer, against 14 days under the general rule of CC 1038
g) (when the 14th day is open): the tenant has at least twice the time. -/
theorem mes1109_excede_quinze_dias (C : Cal) (t : Date) (hv : t.valid = true) (hy : 1 ≤ t.y)
    (ho : Law.Prazos.ccOpen C (t.toDays + 14) = true) :
    ccEnd C t.toDays 15 + 14 ≤ (addMonths t 1).toDays := by
  rw [ccEnd_15_aberto C _ ho]
  clear ho
  obtain ⟨y, m, d⟩ := t
  simp only at hy
  unfold Date.valid at hv
  have : m = 1 ∨ m = 2 ∨ m = 3 ∨ m = 4 ∨ m = 5 ∨ m = 6 ∨ m = 7 ∨ m = 8 ∨ m = 9 ∨ m = 10 ∨ m = 11 ∨ m = 12 := by
    simp at hv; omega
  cases h1 : Date.isLeap y <;>
  rcases this with rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl <;>
    simp [Date.daysInMonth, addMonths, Date.toDays, h1, Nat.min_def] at hv ⊢ <;> (repeat' split) <;>
    (try simp [Date.isLeap] at h1) <;> omega

/-- Grounds of termination by the landlord in CC 1101. -/
inductive FundamentoDenuncia
  /-- a) housing of the landlord or his children. -/
  | habitacao
  /-- b) demolition or deep works. -/
  | obras
  /-- c) notice of at least five years. -/
  | preAviso
  deriving DecidableEq

/-- Source: DL 47344/1966 [anexo] art. 1110-A n.º 1 (vigor 2019-02-13). Grounds open to the landlord of a non-residential
lease: only CC 1101 b) and c). -/
def fundamentoAdmitido : FundamentoDenuncia → Bool
  | .habitacao => false
  | .obras | .preAviso => true

/-- Source: DL 47344/1966 [anexo] art. 1110-A n.º 3 (vigor 2019-02-13). The lease was the object of a trespasse in the
three years before the reference date. -/
def trespasseRecente (trespasse : Option Date) (referencia : Date) : Bool :=
  match trespasse with
  | some t => decide (t ≤ referencia) && dentroDe t 36 referencia
  | none => false

/-- Source: DL 47344/1966 [anexo] art. 1110-A n.ºs 2, 3 and 4 (vigor 2019-02-13). Compensation of the tenant, in cents: the
proven damage caused by the end of the contract; nothing after a recent trespasse; in case b) the indemnity of art. 6
n.º 1 a) of DL 157/2006 (`indemnizacaoObras`) is deducted, down to zero. The text orders the deduction without asking
whether that indemnity was paid or the tenant was rehoused instead. -/
def indemnizacaoArrendatario (f : FundamentoDenuncia) (prejuizo indemnizacaoObras : Nat) (recente : Bool) : Nat :=
  if !fundamentoAdmitido f || recente then 0
  else if f = .obras then prejuizo - indemnizacaoObras else prejuizo

/-- Source: DL 47344/1966 [anexo] art. 1110-A n.º 2 (vigor 2019-02-13). Separate compensation of the workers of the
establishment: their proven damage, with neither the exclusion of n.º 3 nor the deduction of n.º 4. -/
def indemnizacaoTrabalhadores (f : FundamentoDenuncia) (prejuizo : Nat) : Nat :=
  if fundamentoAdmitido f then prejuizo else 0

/-- Works (case b), no recent trespasse: when the indemnity of DL 157/2006 is paid, the tenant receives in all the larger of the
two amounts, never their sum. -/
theorem obras_total (prejuizo ind : Nat) :
    ind + indemnizacaoArrendatario .obras prejuizo ind false = max ind prejuizo := by
  simp [indemnizacaoArrendatario, fundamentoAdmitido]; omega

/-- With the five-year notice of CC 1101 c), a trespasse made in the three years before the communication is never in the
three years before the end of the contract. Counting n.º 3 back from one or from the other therefore excludes
different tenants. -/
theorem trespasse_leituras (t comunicacao cessacao : Date) (ht : 1 ≤ t.m ∧ t.m ≤ 12)
    (hc : 1 ≤ comunicacao.m ∧ comunicacao.m ≤ 12) (hd : comunicacao.d ≤ 31)
    (h5 : addMonths comunicacao 60 ≤ cessacao) (h : trespasseRecente (some t) comunicacao = true) :
    trespasseRecente (some t) cessacao = false := by
  simp only [trespasseRecente, dentroDe, Bool.and_eq_true, decide_eq_true_eq] at h
  have h1 : t.key ≤ comunicacao.key := h.1
  simp only [Date.key] at h1
  have h2 : (addMonths t 36).key < (addMonths comunicacao 60).key :=
    addMonths_lt t comunicacao 36 60 ht hc (by omega)
  have h3 : (addMonths comunicacao 60).key ≤ cessacao.key := h5
  have h4 : ¬ (cessacao ≤ addMonths t 36) := by
    show ¬ (cessacao.key ≤ (addMonths t 36).key); omega
  simp [trespasseRecente, dentroDe, h4]

/-! ## CC 1143 — form of the loan -/

/-- Form of a loan contract, from the weakest to the strongest. -/
inductive FormaMutuo
  | semDocumento | assinadoPeloMutuario | particularAutenticado | escrituraPublica
  deriving DecidableEq

/-- Source: DL 47344/1966 [anexo] art. 1143 (vigor 2008-07-21). Formal validity of a loan (cents): above 25 000 € a public
deed or an authenticated private document; above 2500 € at least a document signed by the borrower; otherwise no form.
`leiEspecial` is the answer of a special statute, if one applies. -/
def mutuoFormalmenteValido (leiEspecial : Option Bool) (valor : Nat) (f : FormaMutuo) : Bool :=
  match leiEspecial with
  | some r => r
  | none =>
    if 2500000 < valor then f = .particularAutenticado || f = .escrituraPublica
    else if 250000 < valor then f ≠ .semDocumento
    else true

/-- The requirement looks at each contract: a sum between 25 000 € and 50 000 € lent under a signed document is invalid as
one loan, and valid in form as two. -/
theorem mutuo_fraccionado (v : Nat) (h : 2500000 < v) (h' : v ≤ 5000000) :
    mutuoFormalmenteValido none v .assinadoPeloMutuario = false ∧
    ∃ a b, a + b = v ∧ mutuoFormalmenteValido none a .assinadoPeloMutuario = true ∧
      mutuoFormalmenteValido none b .assinadoPeloMutuario = true := by
  refine ⟨by simp [mutuoFormalmenteValido, h], 2500000, v - 2500000, by omega, by decide, ?_⟩
  have : ¬ (2500000 < v - 2500000) := by omega
  simp [mutuoFormalmenteValido, this]

/-! ## CC 1192 — return of a deposited thing -/

inductive FundamentoRecusa
  | depositanteNaoProprietario
  | depositanteSemOutroDireito
  /-- Any other ground, on which n.º 1 is silent; `admitido` says if the law accepts it. -/
  | outro (admitido : Bool)

/-- Source: DL 47344/1966 [anexo] art. 1192 n.º 1 (vigor 1900-01-01). Grounds on which the depositary may refuse to return
the thing to the depositor: never that he is not the owner or has no other right over it. -/
def recusaAdmitida : FundamentoRecusa → Bool
  | .depositanteNaoProprietario | .depositanteSemOutroDireito => false
  | .outro admitido => admitido

/-- What the depositary knows of a criminal origin of the thing; dates are day numbers. -/
inductive OrigemCriminosa
  | desconhecida
  /-- Known, with the day of the report (if made) and the day of a claim by the person entitled (if any). -/
  | conhecida (participadaEm reclamadaEm : Option Nat)

inductive Restituicao
  /-- May return it to the depositor. -/
  | aoDepositante
  /-- Can be released only by judicial deposit of the thing. -/
  | soConsignacaoEmDeposito
  /-- May not (or not yet) return it to the depositor. -/
  | vedadaAoDepositante
  deriving DecidableEq

inductive Destinatario
  | pessoaAQuemFoiSubtraida | ministerioPublico

/-- Source: DL 47344/1966 [anexo] art. 1192 n.º 3 (vigor 1900-01-01). To whom the deposit must be reported, immediately, once the
depositary learns that the thing comes from a crime (`none`: no such duty). -/
def deveParticiparA (sabeDoCrime sabeAQuemFoiSubtraida : Bool) : Option Destinatario :=
  if sabeDoCrime then
    some (if sabeAQuemFoiSubtraida then .pessoaAQuemFoiSubtraida else .ministerioPublico)
  else none

/-- Source: DL 47344/1966 [anexo] art. 1192 n.º 3 (vigor 1900-01-01). After learning of the crime, the depositor can have
the thing back only once it was reported and fifteen days from the report have passed without a claim. -/
def prazoReclamacaoVencido (C : Cal) (hoje : Nat) : OrigemCriminosa → Bool
  | .desconhecida => true
  | .conhecida none _ => false
  | .conhecida (some p) r => decide (ccEnd C p 15 < hoje) &&
      match r with
      | some k => decide (ccEnd C p 15 < k)
      | none => true

/-- Source: DL 47344/1966 [anexo] art. 1192 n.ºs 2 and 3 (vigor 1900-01-01). What the depositary may do today: while a claim of
ownership by a third person against him is pending, only deposit the thing in court; otherwise return it to the
depositor, subject to n.º 3. -/
def restituicao (C : Cal) (hoje : Nat) (reivindicacaoPendente : Bool) (o : OrigemCriminosa) : Restituicao :=
  if reivindicacaoPendente then .soConsignacaoEmDeposito
  else if prazoReclamacaoVencido C hoje o then .aoDepositante
  else .vedadaAoDepositante

/-- A depositary who knows of the crime and does not report it can never lawfully return the thing to the depositor,
however long he waits. -/
theorem sem_participacao_nunca (C : Cal) (hoje : Nat) (b : Bool) (r : Option Nat) :
    restituicao C hoje b (.conhecida none r) ≠ .aoDepositante := by
  cases b <;> simp [restituicao, prazoReclamacaoVencido]

/-! ## CC 1220 — denunciation of defects -/

/-- Source: DL 47344/1966 [anexo] art. 1220 n.º 1 (vigor 1900-01-01). The act of day `acto` is within the thirty days after the
discovery of the defect (day numbers). -/
def dentroDosTrintaDias (C : Cal) (descobrimento acto : Nat) : Bool := decide (acto ≤ ccEnd C descobrimento 30)

/-- Source: DL 47344/1966 [anexo] art. 1220 n.ºs 1 and 2 (vigor 1900-01-01). On the day `hoje`, whether the owner has lost the
rights of the following articles: the thirty days are over without a denunciation to the contractor, or an equivalent
recognition of the defect by the contractor, inside them. -/
def direitosCaducados (C : Cal) (hoje descobrimento : Nat) (denuncia reconhecimento : Option Nat) : Bool :=
  decide (ccEnd C descobrimento 30 < hoje) &&
    !(denuncia.any (dentroDosTrintaDias C descobrimento) || reconhecimento.any (dentroDosTrintaDias C descobrimento))

/-- The other reading: a recognition at any time replaces the denunciation. -/
def direitosCaducadosAlternativo (C : Cal) (hoje descobrimento : Nat) (denuncia reconhecimento : Option Nat) : Bool :=
  decide (ccEnd C descobrimento 30 < hoje) &&
    !(denuncia.any (dentroDosTrintaDias C descobrimento) || reconhecimento.isSome)

/-- The readings differ exactly when the contractor recognises the defect only after the thirty days and there was no
denunciation in time. -/
theorem reconhecimento_leituras (C : Cal) (hoje s : Nat) (d r : Option Nat) :
    direitosCaducados C hoje s d r ≠ direitosCaducadosAlternativo C hoje s d r ↔
      ccEnd C s 30 < hoje ∧ d.any (dentroDosTrintaDias C s) = false ∧ ∃ k, r = some k ∧ ccEnd C s 30 < k := by
  unfold direitosCaducados direitosCaducadosAlternativo
  cases r with
  | none => simp
  | some k =>
    cases h : d.any (dentroDosTrintaDias C s) <;> by_cases h2 : ccEnd C s 30 < hoje <;>
      simp [h2, dentroDosTrintaDias]

end Law.Acts.DL_47344_1966.P002
