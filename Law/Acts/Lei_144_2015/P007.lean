import Law.Common
import Law.Prazos.Suspensos

/-!
# Lei 144/2015 (resolução alternativa de litígios de consumo), batch 007

## Articles formalized
* art. 4 n.º 5 b), d), n.º 6 c), d): yearly deadlines of the Direção-Geral do Consumidor (DGC) and of the
  Direção-Geral da Política de Justiça (DGPJ): 30 April (financing / reports on the previous year) and 31 March of
  the following year (satisfaction survey).
* art. 6-A e), f): one dissemination initiative per month on average; publication of the financing sources by
  31 March for the previous year.
* art. 8 n.º 2 to 9: independence safeguards, the cascade of n.os 3-5 when a conflict of interest is disclosed
  (substitute → abstain and propose another entity → continue only if the parties do not object), the
  supplier-owned entity requirements of n.º 6 (paritary designating organ, designation of at least three years,
  three-year cooling-off), the independent budget of n.º 7 and its paritary exception (n.º 8), n.º 9.
* art. 10 n.º 2, 3, 5, 6: no compulsory lawyer, free or reduced fee, 90-day decision period from the complete
  file, extendable at most twice by equal periods for special complexity (ceiling 270 days).
* art. 11 n.º 1, 2, 3: refusal grounds, the minimum one-year filing period for voluntary procedures, the 15
  working-day explanation duty, value limits that must not significantly compromise access.
* art. 16 n.º 2: 10-day duty to communicate changes to the information of n.º 1 a) to h) (not i)).
* art. 17 n.º 4, 5: removal from the list after three months of continued non-compliance without "fundamento
  atendível".
* art. 24: six-month adaptation period from entry into force; non-registration bars activity (n.º 2).
* art. 26: entry into force 15 days after publication (2015-09-08, from the DB header) = 2015-09-23.

Triaged: art. 22 (organisational competence and the RJCE pointer).

## Modelling choices and readings
* Periods in months/years use DL 47344/1966 [anexo] art. 279 b) and c) (read in this session): the start day is
  not counted; a month period ends on the corresponding day, or on the last day of the month when there is none
  (`addMonths`).
* The last day of a period or a fixed date for an act passes from a Sunday or holiday to the next
  working day (art. 279 e), `Law.Prazos.passaFim`): the yearly publications and reports, the duty
  of art. 16 n.º 2, the decision of art. 10, the filing period of art. 11 n.º 1 e), the three
  months to comply of art. 17 n.º 5 and the six months of art. 24. The entry into force, the three
  years of art. 8 n.º 6 and the average of art. 6-A e) do not. Art. 10 n.º 6 extensions add days
  to the period, and only the final end passes. The calendar has the national holidays; the
  regional and municipal ones are not in it.
* Art. 10 n.º 5 "90 dias" are calendar days (the text does not say "úteis"). Art. 11 n.º 2 "15 dias úteis" is
  taken as an input count of working days already elapsed.
* Art. 26 "15 dias após a data da sua publicação" is read as the 15th day after publication (2015-09-23).
* Art. 6-A e) "em média, uma iniciativa mensal" is read over a reporting period of `meses` months: at least
  `meses` initiatives.
* Judgment facts ("especial complexidade", "supérfluo ou vexatório", "taxa de valor reduzido", "não comprometam
  significativamente", "fundamento atendível", "motivo justificado") are `Bool` inputs.

## Theorems
* `art4_6A_centros_antes_da_DGC_2019_2040`: for the deadlines of 2019 to 2040, the centres'
  publication deadline (31 March) is strictly before the DGC's deadline for publishing the totality
  of the centres' financing (30 April), both ends passed.
* `art10_prazo_maximo`, `art10_sem_complexidade_90`: the decision period never exceeds 270 days, and is 90 days
  without special complexity.
* `art11_e_nunca_dentro_de_um_ano`: whatever valid period an entity sets, a consumer who files within one year of
  the complaint to the supplier cannot be refused under n.º 1 e) (needs `addMonths_mono`).
* `art8_conflito_so_continua_sem_oposicao`: a conflicted person stays in charge only if the parties, informed,
  do not object.
* `art17_nao_retira_antes_de_3_meses`, `art17_fundamento_impede`.
* `art24_leituras_diferem` (see notes).

## Findings
None.

## Notes (not findings)
* Art. 24 n.º 1 requires the centres to *request* registration within six months; n.º 2 attaches the bar to the
  *non-registration* within that period. A centre that requested in time but whose registration is decided by the
  DGC after the six months is barred on the literal reading of n.º 2 and not barred on the reading that the
  sanction follows the duty of n.º 1 (`art24_leituras_diferem`). The provisions are transitional (spent since
  2016-03-23), so this is recorded as a note.
* Art. 17 n.º 6 "Nos termos do disposto no artigo anterior" seems to point at n.º 5 of the same article; harmless.
* Art. 4 n.º 5 c) and n.º 6 b) give the same task to both directorates "em articulação"; organisational.

## Left out
As organisational / without a decidable condition: art. 4 n.os 1-4, 5 a), c), 6 a), b); art. 6-A
a)-d), g); art. 10 n.os 1, 4; art. 16 n.os 1, 3, 4 (content lists); art. 17 n.os 1-3, 6.
-/

namespace Law.Acts.Lei_144_2015.P007

open Law
open Law.Prazos (passaFim)

/-! ## Period computation (Código Civil art. 279) -/

/-- Source: DL 47344/1966 [anexo] art. 279 c) (vigor 1900-01-01). A period of `k` months from `t` ends on the
corresponding day of the last month, or on that month's last day when there is no corresponding day. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let mm := t.m - 1 + k
  let y := t.y + mm / 12
  let m := mm % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Source: DL 47344/1966 [anexo] art. 279 b) (vigor 1900-01-01). A period of `k` days from event `t` excludes the
day of the event: it ends on `t + k`. -/
def addDaysPrazo (t : Date) (k : Nat) : Date := Date.addDays t k

/-- An act on day `a` is within a period that ends on `fim` (art. 279 c): "termina às 24 horas"). -/
def dentroDoPrazo (a fim : Date) : Prop := a ≤ fim

instance (a fim : Date) : Decidable (dentroDoPrazo a fim) := inferInstanceAs (Decidable (a ≤ fim))

/-- Day `a` is after a period for an act that ends on `fim`, passed from a Sunday or holiday. A day
up to `fim` itself is never after it. Source: DL 47344/1966 [anexo] art. 279 e) (vigor
1900-01-01). -/
def foraDoPrazo (a fim : Date) : Bool := decide (fim < a) && decide (passaFim fim < a)

theorem daysInMonth_le_31 (y m : Nat) : Date.daysInMonth y m ≤ 31 := by
  unfold Date.daysInMonth
  split <;> (try split) <;> omega

theorem addMonths_mono (t : Date) {a b : Nat} (h : a ≤ b) :
    (addMonths t a).key ≤ (addMonths t b).key := by
  rcases Nat.lt_or_ge a b with hab | hab
  · have h1 := daysInMonth_le_31 (t.y + (t.m - 1 + a) / 12) ((t.m - 1 + a) % 12 + 1)
    have h2 := daysInMonth_le_31 (t.y + (t.m - 1 + b) / 12) ((t.m - 1 + b) % 12 + 1)
    unfold addMonths Date.key
    simp only
    generalize Date.daysInMonth (t.y + (t.m - 1 + a) / 12) ((t.m - 1 + a) % 12 + 1) = da at *
    generalize Date.daysInMonth (t.y + (t.m - 1 + b) / 12) ((t.m - 1 + b) % 12 + 1) = db at *
    -- strictly later (year, month): the month/year part dominates the day (≤ 31 < 100)
    omega
  · have : a = b := by omega
    subst this
    exact Nat.le_refl _

/-! ## Art. 26 and art. 24: entry into force and transitional period -/

/-- Publication date of Lei 144/2015 (DB header: Diário da República n.º 175/2015, Série I de 2015-09-08). -/
def publicacao : Date := ⟨2015, 9, 8⟩

/-- Source: Lei 144/2015 [corpo] art. 26 (vigor 1900-01-01). Entry into force 15 days after publication. -/
def entradaEmVigor : Date := addDaysPrazo publicacao 15

example : entradaEmVigor = ⟨2015, 9, 23⟩ := by decide +kernel

/-- Source: Lei 144/2015 [corpo] art. 24 n.º 1, n.º 3, n.º 4 (vigor 1900-01-01). Last day of the
six-month adaptation period (centres, DL 146/99 entities and suppliers), counted from entry into
force. -/
def fimAdaptacao : Date := passaFim (addMonths entradaEmVigor 6)

example : fimAdaptacao = ⟨2016, 3, 23⟩ := by decide +kernel

/-- Source: Lei 144/2015 [corpo] art. 24 n.º 1, n.º 2 (vigor 1900-01-01). Whether a consumer-arbitration centre
(authorized and operating at entry into force) is barred from resolving consumer disputes, literal reading of
n.º 2: barred when it is not *registered* by the end of the six months (`registo = none` means never registered). -/
def art24_impedidoLiteral (registo : Option Date) : Bool :=
  match registo with
  | none => true
  | some r => decide (fimAdaptacao < r)

/-- Source: Lei 144/2015 [corpo] art. 24 n.º 1, n.º 2 (vigor 1900-01-01). Alternative reading: the bar follows the
duty of n.º 1, i.e. the centre is barred only if it did not *request* registration within six months. -/
def art24_impedidoPedido (pedido : Option Date) : Bool :=
  match pedido with
  | none => true
  | some p => decide (fimAdaptacao < p)

/-- A centre that requested on 2016-03-01 and was registered on 2016-04-15 is barred on the literal reading and
not on the request-based one. -/
theorem art24_leituras_diferem :
    art24_impedidoLiteral (some ⟨2016, 4, 15⟩) = true ∧
    art24_impedidoPedido (some ⟨2016, 3, 1⟩) = false := by decide +kernel

/-! ## Art. 4 and art. 6-A: yearly deadlines -/

/-- Source: Lei 144/2015 [corpo] art. 4 n.º 5 b), n.º 5 d), n.º 6 d) (vigor 2019-03-01). DGC
publication of the centres' total financing and quality compliance, DGC report and DGPJ report: by
30 April of year `y`, on year `y - 1`. -/
def art4Prazo30Abril (anoReferencia : Nat) : Date := passaFim ⟨anoReferencia + 1, 4, 30⟩

/-- Source: Lei 144/2015 [corpo] art. 4 n.º 6 c) (vigor 2019-03-01). DGPJ satisfaction survey: by
31 March of the year after the year it concerns. -/
def art4PrazoInquerito (anoReferencia : Nat) : Date := passaFim ⟨anoReferencia + 1, 3, 31⟩

/-- Source: Lei 144/2015 [corpo] art. 6-A f) (vigor 2019-03-01). Each centre publishes its financing
sources and amounts (planned and received) for the previous year by 31 March. -/
def art6APrazoFinanciamento (anoReferencia : Nat) : Date := passaFim ⟨anoReferencia + 1, 3, 31⟩

/-- Source: Lei 144/2015 [corpo] art. 4 n.º 5 b), n.º 5 d), n.º 6 c), n.º 6 d) (vigor 2019-03-01). A publication or
report on `anoReferencia` made on day `d` is on time. -/
def art4_cumprido (prazo : Nat → Date) (anoReferencia : Nat) (d : Date) : Bool :=
  decide (dentroDoPrazo d (prazo anoReferencia))

theorem art4_6A_centros_antes_da_DGC_2019_2040 (i : Fin 22) :
    art6APrazoFinanciamento (2018 + i.val) < art4Prazo30Abril (2018 + i.val) := by
  revert i
  decide +kernel

/-- 30 April 2023 was a Sunday and 1 May is a holiday. -/
example : art4Prazo30Abril 2022 = ⟨2023, 5, 2⟩ := by
  decide +kernel

/-- Source: Lei 144/2015 [corpo] art. 6-A e) (vigor 2019-03-01). "em média, uma iniciativa mensal de divulgação":
over a period of `meses` months, at least `meses` initiatives. -/
def art6A_divulgacaoCumprida (meses iniciativas : Nat) : Bool := decide (meses ≤ iniciativas)

/-- One month with no initiative can be compensated within the period (the duty is an average). -/
example : art6A_divulgacaoCumprida 12 12 = true := rfl

/-! ## Art. 8: independence and impartiality -/

/-- Source: Lei 144/2015 [corpo] art. 8 n.º 2 a), b), c) (vigor 1900-01-01). Safeguards for the natural persons in
charge of the procedure. -/
structure Art8Salvaguardas where
  recebeInstrucoesDasPartes : Bool
  destituivelSemMotivoJustificado : Bool
  remuneradoEmFuncaoDoResultado : Bool

/-- Source: Lei 144/2015 [corpo] art. 8 n.º 2 a), b), c) (vigor 1900-01-01). All three safeguards are met. -/
def art8_salvaguardasOk (s : Art8Salvaguardas) : Bool :=
  !s.recebeInstrucoesDasPartes && !s.destituivelSemMotivoJustificado && !s.remuneradoEmFuncaoDoResultado

/-- Outcome of a disclosed conflict (art. 8 n.os 3-5). -/
inductive Art8Desfecho
  | semConflito
  | substituida
  | propostaOutraEntidade      -- n.º 4: person abstains, parties invited to go to another entity
  | continuaSemOposicao        -- n.º 5: parties informed, no objection
  | abstemSe                   -- n.º 5: parties object; the person cannot continue
  deriving DecidableEq, Repr

/-- Source: Lei 144/2015 [corpo] art. 8 n.º 2 d), n.º 3, n.º 4, n.º 5 (vigor 1900-01-01). Cascade when a
circumstance under n.º 2 d) is disclosed. -/
def art8_desfecho (circunstancia podeSubstituir outraEntidadeDisponivel partesOpoem : Bool) : Art8Desfecho :=
  if !circunstancia then .semConflito
  else if podeSubstituir then .substituida
  else if outraEntidadeDisponivel then .propostaOutraEntidade
  else if partesOpoem then .abstemSe
  else .continuaSemOposicao

/-- Whether the person affected by the circumstance (or, absent one, the person) directs the procedure. -/
def art8_dirige : Art8Desfecho → Bool
  | .semConflito => true
  | .continuaSemOposicao => true
  | _ => false

theorem art8_conflito_so_continua_sem_oposicao (s o p : Bool) :
    art8_dirige (art8_desfecho true s o p) = true ↔ (s = false ∧ o = false ∧ p = false) := by
  cases s <;> cases o <;> cases p <;> decide

/-- Inputs for an entity whose persons in charge are employed and paid by the supplier that owns it (n.º 6). -/
structure Art8n6 where
  orgaoParitario : Bool          -- a) collegial organ with equal numbers of consumer and supplier representatives
  processoTransparente : Bool    -- a)
  anosDesignacao : Nat           -- b)
  separadaEOrcamentoProprio : Bool -- d)

/-- Source: Lei 144/2015 [corpo] art. 8 n.º 6 a), b), d) (vigor 1900-01-01). Additional requirements when the persons
in charge are employees of the supplier owning the entity: paritary transparent designation, for at least three
years, structural separation and sufficient independent budget. -/
def art8_n6Ok (x : Art8n6) : Bool :=
  x.orgaoParitario && x.processoTransparente && decide (3 ≤ x.anosDesignacao) && x.separadaEOrcamentoProprio

/-- Source: Lei 144/2015 [corpo] art. 8 n.º 6 c) (vigor 1900-01-01). Cooling-off: the person may not work for the
supplier (or its professional organisation / association) before three years after the end of functions. -/
def art8_n6cPodeTrabalhar (fimFuncoes inicioTrabalho : Date) : Bool :=
  decide (addMonths fimFuncoes 36 < inicioTrabalho)

/-- Source: Lei 144/2015 [corpo] art. 8 n.º 7, n.º 8 (vigor 1900-01-01). Persons employed and paid by a professional
organisation or association of which the supplier is a member need an independent, specific and sufficient
budget, unless they sit in a paritary collegial entity. -/
def art8_n7Ok (orcamentoIndependenteSuficiente entidadeColegialParitaria : Bool) : Bool :=
  entidadeColegialParitaria || orcamentoIndependenteSuficiente

/-- Source: Lei 144/2015 [corpo] art. 8 n.º 9 (vigor 1900-01-01). A collegial RAL entity is independent through equal
representation of consumer associations and suppliers. -/
def art8_n9Ok (representantesConsumidores representantesFornecedores : Nat) : Bool :=
  representantesConsumidores == representantesFornecedores

/-! ## Art. 10: effectiveness and accessibility -/

/-- Source: Lei 144/2015 [corpo] art. 10 n.º 2, n.º 3 (vigor 1900-01-01). Accessibility: no compulsory lawyer,
representation by third parties allowed, and the procedure is free or for a reduced fee (judgment input). -/
def art10_acessivel (exigeAdvogado permiteRepresentacao gratuito taxaReduzida : Bool) : Bool :=
  !exigeAdvogado && permiteRepresentacao && (gratuito || taxaReduzida)

/-- Source: Lei 144/2015 [corpo] art. 10 n.º 5, n.º 6 (vigor 1900-01-01). Decision period in days: 90 from receipt
of the complete file, plus up to two extensions of equal length, only when the dispute is especially complex.
Extensions beyond two are ignored. -/
def art10_prazoDias (especialComplexidade : Bool) (prorrogacoes : Nat) : Nat :=
  if especialComplexidade then 90 * (1 + min prorrogacoes 2) else 90

/-- Source: Lei 144/2015 [corpo] art. 10 n.º 5, n.º 6 (vigor 1900-01-01). Last day to decide. -/
def art10DataLimite (processoCompleto : Date) (especialComplexidade : Bool) (prorrogacoes : Nat) :
    Date :=
  passaFim (addDaysPrazo processoCompleto (art10_prazoDias especialComplexidade prorrogacoes))

theorem art10_prazo_maximo (c : Bool) (k : Nat) : art10_prazoDias c k ≤ 270 := by
  unfold art10_prazoDias; split <;> omega

theorem art10_sem_complexidade_90 (k : Nat) : art10_prazoDias false k = 90 := rfl

/-- The 270th day is Sunday, 6 October 2024. -/
example : art10DataLimite ⟨2024, 1, 10⟩ true 2 = ⟨2024, 10, 7⟩ := by decide +kernel

/-! ## Art. 11: refusal to deal with a dispute -/

/-- Inputs for the refusal grounds of art. 11 n.º 1. -/
structure Art11Caso where
  contactouFornecedor : Bool       -- a)
  superfluoOuVexatorio : Bool      -- b)
  pendenteOuDecidido : Bool        -- c)
  valor : Cents                    -- d)
  limiteMin : Cents                -- d), n.º 3
  limiteMax : Cents
  voluntario : Bool                -- e) procedure of voluntary nature
  reclamacaoFornecedor : Date      -- e) date of complaint to the supplier
  apresentacaoRAL : Date           -- e) date of filing with the RAL entity
  prazoMeses : Nat                 -- e) period set in advance by the entity, in months

/-- Source: Lei 144/2015 [corpo] art. 11 n.º 1 e) (vigor 1900-01-01). The filing period set by the entity is
admissible for voluntary procedures only if it is not shorter than one year from the complaint to the supplier. -/
def art11_prazoAdmissivel (voluntario : Bool) (prazoMeses : Nat) : Bool :=
  !voluntario || decide (12 ≤ prazoMeses)

/-- Source: Lei 144/2015 [corpo] art. 11 n.º 1 e) (vigor 1900-01-01). Ground e): the consumer filed after the
entity's period (only for voluntary procedures and an admissible period). -/
def art11FundamentoE (x : Art11Caso) : Bool :=
  x.voluntario && art11_prazoAdmissivel x.voluntario x.prazoMeses &&
    foraDoPrazo x.apresentacaoRAL (addMonths x.reclamacaoFornecedor x.prazoMeses)

/-- Source: Lei 144/2015 [corpo] art. 11 n.º 1 a) to e), n.º 3 (vigor 1900-01-01). The entity may (if its
procedural rules so provide) refuse the dispute. `limitesRazoaveis` is the n.º 3 judgment that the value limits do
not significantly compromise access. -/
def art11PodeRecusar (x : Art11Caso) (limitesRazoaveis : Bool) : Bool :=
  !x.contactouFornecedor || x.superfluoOuVexatorio || x.pendenteOuDecidido ||
    (limitesRazoaveis && (decide (x.valor < x.limiteMin) || decide (x.limiteMax < x.valor))) ||
    art11FundamentoE x

/-- Source: Lei 144/2015 [corpo] art. 11 n.º 2 (vigor 1900-01-01). The reasoned explanation to both parties is
on time if given within 15 working days from receipt of the complaint file. -/
def art11_explicacaoTempestiva (diasUteisDecorridos : Nat) : Bool := decide (diasUteisDecorridos ≤ 15)

/-- A consumer who files within one year of the complaint to the supplier can never be refused under e). -/
theorem art11_e_nunca_dentro_de_um_ano (x : Art11Caso)
    (h : x.apresentacaoRAL ≤ addMonths x.reclamacaoFornecedor 12) :
    art11FundamentoE x = false := by
  unfold art11FundamentoE art11_prazoAdmissivel
  cases hv : x.voluntario
  · simp
  · by_cases hp : 12 ≤ x.prazoMeses
    · have hm := addMonths_mono x.reclamacaoFornecedor hp
      have h' : x.apresentacaoRAL.key ≤ (addMonths x.reclamacaoFornecedor 12).key := h
      have : ¬ (addMonths x.reclamacaoFornecedor x.prazoMeses < x.apresentacaoRAL) := by
        intro hlt
        have : (addMonths x.reclamacaoFornecedor x.prazoMeses).key < x.apresentacaoRAL.key := hlt
        omega
      simp [foraDoPrazo, this]
    · simp [hp]

/-! ## Art. 16 n.º 2: changes to registered information -/

/-- The items of art. 16 n.º 1. -/
inductive Art16Alinea | a | b | c | d | e | f | g | h | i
  deriving DecidableEq, Repr

/-- Source: Lei 144/2015 [corpo] art. 16 n.º 2 (vigor 1900-01-01). Changes to items a) to h) must be communicated to
the DGC within 10 days of occurring; item i) (the compliance declaration) is not covered. Returns the deadline,
if any. -/
def art16PrazoComunicacao (alinea : Art16Alinea) (alteracao : Date) : Option Date :=
  if alinea = .i then none else some (passaFim (addDaysPrazo alteracao 10))

/-! ## Art. 17 n.º 4, n.º 5: removal from the list -/

/-- Source: Lei 144/2015 [corpo] art. 17 n.º 4, n.º 5 (vigor 1900-01-01). On day `hoje`, the DGC removes the entity
from the list if, three months after its communication, it still does not comply, without a "fundamento
atendível". -/
def art17Retira (comunicacaoDGC hoje : Date)
    (continuaIncumprimento fundamentoAtendivel : Bool) : Bool :=
  continuaIncumprimento && !fundamentoAtendivel &&
    foraDoPrazo hoje (addMonths comunicacaoDGC 3)

/-- Source: Lei 144/2015 [corpo] art. 17 n.º 5 (vigor 1900-01-01). A removed entity may not resolve national or
cross-border consumer disputes through a RAL procedure. -/
def art17_podeDirimir (retirada : Bool) : Bool := !retirada

theorem art17_nao_retira_antes_de_3_meses (c h : Date) (i f : Bool)
    (hh : h ≤ addMonths c 3) : art17Retira c h i f = false := by
  have : ¬ (addMonths c 3 < h) := by
    have : h.key ≤ (addMonths c 3).key := hh
    intro hlt
    have : (addMonths c 3).key < h.key := hlt
    omega
  simp [art17Retira, foraDoPrazo, this]

theorem art17_fundamento_impede (c h : Date) (i : Bool) : art17Retira c h i true = false := by
  simp [art17Retira]

end Law.Acts.Lei_144_2015.P007
