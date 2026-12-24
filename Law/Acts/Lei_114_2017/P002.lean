import Law.Common
import Law.Prazos.Auxiliares

/-!
# Lei 114/2017 (Orçamento do Estado para 2018), batch 002: arts. 58 to 119

## Articles formalized
art. 58 (service-acquisition contracts: cap, renewal cap, dispensation, communication in 30 days, prior authorization,
scope, exemptions, who authorizes, nullity), 63 (pre-retirement time counted for CGA pensions), 64 (passage to
reserve restricted to four cases), 69 (transfers to the autonomous regions), 70 (regional borrowing), 71 (50 % of the
Madeira Central Hospital), 76 (30 days to open negotiations), 77 (local-authority shares), 78 (variable IRS share,
duodécimos by the 15th), 79 (freguesia presidents' pay, option by end of Q1 2018), 82 (available funds, 85 % cap,
exclusion), 83 (debt-settlement agreements, 25 years), 86 (exceptional borrowing above the debt limit), 90
(decentralisation debt, 20 years), 93 (10 % arrears reduction and retention), 101 (debt substitution), 103 (late
budget), 105 (budgeted property-sale revenue), 106 and 107 (leasing and urban rehabilitation percentage), 110
(extraordinary pension update), 112 (compulsory military service time), 116 (FEFSS transfers), 119 (data exchange
deadlines).
All 24 articles of the batch are formalized; none is triaged.

## Modelling choices and readings
* Money is `Cents`; durations of loans are in whole years as the text states them. Legal parameters that the text
  takes from other laws (the percentages of the debt limit of Lei 73/2013, the maximum term of art.
  51 n.º 3, the IAS, the art. 39 retention ceiling, the discount rate of Regulamento 480/2014) are
  inputs, never filled in from memory. Present values of loan charges are computed outside and
  passed in.
* Facts left to judgment or to an administrative act ("situações excecionais", "devidamente fundamentadas", approvals,
  despachos, pareceres) are `Bool` inputs.
* Art. 58 n.º 2: the text says the 2018 value may not exceed (a) the 2017 value (aggregated per counterparty) "ou"
  (b) the unit price where determinable. `respeitaN2` reads it cumulatively (a always, b in addition when the price is
  determinable); `respeitaN2Alt` reads "ou" as alternatives. `n2_cumulativa_implica_alternativa` and `n2_leituras_diferem`
  show the difference. N.º 2 and n.º 5 partition the contracts by object/counterparty (`n2_n5_particao`).
* Art. 58 n.º 16 is applied literally: any act in breach of the article is null, including a late communication
  (n.º 4), where the communication is due. The global ceiling of n.º 1 is not in `nulo58`: it is a
  total of the service for the year, and no single contract breaches it. Where n.º 11 (regions) and
  n.º 12 (higher education) both apply, n.º 12 is given priority (the text does not say).
* Art. 63 n.º 3: periods before the 55th birthday count only if the burden of that part of the pension is not CGA's;
  the 55th birthday is the same month and day 55 years after birth; for a birth on 29 February, the
  28th (the rule of Código Civil, art. 279 c); the other reading: 1 March).
* Ends of periods: a last day on a Sunday or holiday passes to the next working day (Código Civil,
  art. 279 e), `passaFim`), in arts. 58 n.º 4, 76 n.º 2, 78 n.º 2, 112 n.º 3 and 119 n.os 2, 3. The
  days are consecutive (the other reading of art. 58 n.º 4: working days, as in an administrative
  procedure). The end of art. 79 n.º 2, 31 March 2018, was a Saturday and does not pass.
* Art. 70 n.º 3: the 75 000 000 € are read as the total of the two regions; the other reading: that
  amount for each.
* Art. 82 n.º 2: "85 % da média ..., deduzida dos montantes de receita com caráter pontual": deduction before the 85 %
  or after; the text does not say. `limiteReceita82` takes the one-off revenue out of each year,
  before the mean. Other readings: the one-off revenue of the two years out of the mean, once
  (`limiteReceita82NaMedia`), or out of the 85 % (`limiteReceita82Alt`). `limite82_na_media_menor`
  and `limite82_alt_menor` show the order.
* Art. 82 n.º 6: the exclusion takes effect strictly after approval of the accounts and from (inclusive) the date of
  communication to DGAL; both must have occurred.
* Art. 78 n.º 2: 420 662 180 € is not divisible into twelve whole-cent parts (`duodecimo78_resto`); the text says
  nothing about the remainder, the module gives the floor of the twelfth and the remainder separately.
* Art. 90 n.º 4: "variação do serviço da dívida" is read as the signed change (new minus old). With a non-negative
  reading the exception could never apply, because condition b) of n.º 3 fails only when the present value did not
  fall (`excecao90_vazia_se_variacao_nao_negativa`). Art. 101 n.º 3 has the same words but refers to the condition on
  debt service, where the exception is reachable (`excecao101_alcancavel`). Not claimed as a defect: the signed reading
  is coherent.
* Arts. 90 n.º 5 and 101 n.º 4: the new loan may include the penalty for early repayment, so the
  penalty is left out of the test that total debt does not rise. The strict reading, no exception to
  that test, is the same function with a penalty of 0. The penalty always counts in the present
  value of the charges. Art. 90 n.º 5 asks for a loan or lease to repay and for a lower present
  value («desde que cumpra o previsto na parte final da alínea b) do n.º 3»): the exception of n.º 4
  does not replace that condition, so the penalty stays in the test then. The other reading: it
  does.
* Art. 105 n.º 1: "média aritmética simples das receitas arrecadadas nos 36 meses": the module takes the budgeted
  revenue to be compared with the sum of the 36 months divided by three (an annual figure) in `mediaAnual105`; the
  month-by-month average is `mediaMensal105`. N.º 2 sets no ceiling once a contract is shown (`sem_teto_com_contrato`).
* Art. 110 n.º 3: the update of January 2018 is deducted from the 10 € or 6 €. The other reading:
  n.º 3 only says that the pension compared with 1,5 IAS is the one after January, and the amount is
  paid in full (`atualizacaoExtraordinaria110` with a January update of 0). In both, a pensioner at
  the threshold ends with more than one a cent above it, if January gave less than the 10 € or 6 €
  by more than a cent (`pensao110_degrau`).
* Art. 116 n.º 1: only non-negative balances are transferred (a deficit cannot be).

## Findings
None.

## Left out
Art. 58 n.os 13 to 15 (procedure for the Assembly of the Republic, multi-year authorization, ICT opinion); art. 63 none;
art. 69 n.os 3 to 5; art. 71 n.º 1; art. 76 n.º 1; art. 77 n.os 2, 3, 6; art. 79 n.º 1, the
deduction of the monthly compensation (its amounts are in another law), and n.º 3; art. 82 n.os 1,
3, 4; art. 83 n.os 2 to 6 and 8; art. 90 n.os 2, 6, 7; art. 101 n.os 5, 6; art. 103 n.os 4 to 6;
art. 107 n.º 2; art. 110 n.os 5 to 8; art. 112:
the content of the implementing legislation; art. 119 n.os 1, 4 to 7.
-/

namespace Law.Acts.Lei_114_2017.P002

open Law
open Law.Prazos (addMonths passaFim)

/-- Number of cents in one euro. -/
def euro : Cents := 100

theorem daysInMonth_bounds (y m : Nat) : 28 ≤ Date.daysInMonth y m ∧ Date.daysInMonth y m ≤ 31 := by
  unfold Date.daysInMonth
  split <;> (try split) <;> omega

/-! ## Art. 58 -/

/-- The kinds of entity of n.º 7. -/
inductive Entidade58 where
  | orgaoLTFP (entidadeDoN1Art61 : Bool)
  | outraPessoaColetivaPublica
  | empresaPublicaOuSEE
  | gabineteLei75_2014
  | fundacaoOuOutraEntidadePublica

/-- Source: Lei 114/2017 [corpo] art. 58 n.º 7 a), b), c), d), e) (vigor 1900-01-01). The article applies to every listed
entity, except the services of the entities of art. 61 n.º 1, which are carved out of alínea a). -/
def abrangida58 : Entidade58 → Bool
  | .orgaoLTFP excluida => !excluida
  | _ => true

/-- The exemptions of n.os 8, 9 and 10, one flag per alínea. -/
structure Isencoes58 where
  n8a : Bool := false
  n8b : Bool := false
  n8c : Bool := false
  n8d : Bool := false
  n8e : Bool := false
  n9a : Bool := false
  n9b : Bool := false
  n9c : Bool := false
  n10 : Bool := false

/-- Source: Lei 114/2017 [corpo] art. 58 n.º 8 a), b), c), d), e) (vigor 1900-01-01). n.º 2 does not apply to the cases
of n.os 8 (any alínea), 9 (any alínea) and 10. -/
def isentoN2 (i : Isencoes58) : Bool :=
  i.n8a || i.n8b || i.n8c || i.n8d || i.n8e || i.n9a || i.n9b || i.n9c || i.n10

/-- Source: Lei 114/2017 [corpo] art. 58 n.º 9 a), b), c), n.º 10 (vigor 1900-01-01). n.º 5 does not apply to the cases of
n.os 9 and 10. -/
def isentoN5 (i : Isencoes58) : Bool := i.n9a || i.n9b || i.n9c || i.n10

/-- Source: Lei 114/2017 [corpo] art. 58 n.º 10, n.º 12 (vigor 1900-01-01). n.º 4 does not apply to the case of n.º 10, nor
in higher-education institutions. -/
def isentoN4 (i : Isencoes58) (ensinoSuperior : Bool) : Bool := i.n10 || ensinoSuperior

/-- Source: Lei 114/2017 [corpo] art. 58 n.º 1 (vigor 1900-01-01). Total paid in 2018 on service contracts (without those
co-financed by European or international funds and MFEEE) may not exceed the total paid in 2017. -/
def respeitaN1 (pago2018 pago2017 : Cents) : Bool := decide (pago2018 ≤ pago2017)

/-- Source: Lei 114/2017 [corpo] art. 58 n.º 2 a) (vigor 1900-01-01). The 2017 reference: the aggregate of all the
contracts of the counterparty when it provides more than one service to the same buyer, otherwise the contract's own. -/
def referencia2017 (individual agregado : Cents) (maisDeUmServico : Bool) : Cents :=
  if maisDeUmServico then agregado else individual

/-- Source: Lei 114/2017 [corpo] art. 58 n.º 2 a), b) (vigor 1900-01-01). Cumulative reading: the 2018 value does not
exceed the 2017 reference and, when the unit price is arithmetically determinable (pair 2018 price, 2017 price), it does
not exceed it either. -/
def respeitaN2 (valor2018 ref2017 : Cents) (preco : Option (Cents × Cents)) : Bool :=
  decide (valor2018 ≤ ref2017) &&
    (match preco with
     | some (p2018, p2017) => decide (p2018 ≤ p2017)
     | none => true)

/-- Source: Lei 114/2017 [corpo] art. 58 n.º 2 a), b) (vigor 1900-01-01). Alternative reading of "ou": it is enough to
respect one of the two ceilings. -/
def respeitaN2Alt (valor2018 ref2017 : Cents) (preco : Option (Cents × Cents)) : Bool :=
  decide (valor2018 ≤ ref2017) ||
    (match preco with
     | some (p2018, p2017) => decide (p2018 ≤ p2017)
     | none => false)

theorem n2_cumulativa_implica_alternativa (v r : Cents) (p : Option (Cents × Cents)) :
    respeitaN2 v r p = true → respeitaN2Alt v r p = true := by
  unfold respeitaN2 respeitaN2Alt
  intro h
  simp only [Bool.and_eq_true] at h
  simp [h.1]

/-- The two readings of n.º 2 differ: a value above the 2017 reference with a unit price not above the 2017 price is
accepted by the alternative reading and rejected by the cumulative one (and, symmetrically, the reverse is impossible). -/
theorem n2_leituras_diferem :
    respeitaN2 120 100 (some (10, 10)) = false ∧ respeitaN2Alt 120 100 (some (10, 10)) = true := by
  decide

/-- Source: Lei 114/2017 [corpo] art. 58 n.º 3 (vigor 1900-01-01). The Finance member may dispense n.os 1 and 2 only in
exceptional situations justified in advance by the head of the service and after approval by the sector member. -/
def dispensaValida58 (situacaoExcecional fundamentadaPreviamente aprovacaoMembroSetorial
    despachoFinancas : Bool) : Bool :=
  situacaoExcecional && fundamentadaPreviamente && aprovacaoMembroSetorial && despachoFinancas

/-- Source: Lei 114/2017 [corpo] art. 58 n.º 4 (vigor 1900-01-01). Last day to communicate a contract: 30 days from signing. -/
def prazoComunicacao58 (assinatura : Date) : Date := passaFim (assinatura.addDays 30)

/-- 1 July 2018 is a Sunday. -/
example : prazoComunicacao58 ⟨2018, 6, 1⟩ = ⟨2018, 7, 2⟩ := by decide +kernel

/-- Source: Lei 114/2017 [corpo] art. 58 n.º 4, n.º 10, n.º 12 (vigor 1900-01-01). The communication is on time when
made by the deadline; it is not required for the cases of n.º 10 and for higher-education institutions. -/
def comunicacaoCumprida58 (i : Isencoes58) (ensinoSuperior : Bool) (assinatura comunicacao : Date) : Bool :=
  isentoN4 i ensinoSuperior || decide (comunicacao ≤ prazoComunicacao58 assinatura)

/-- Source: Lei 114/2017 [corpo] art. 58 n.º 2, n.º 5 (vigor 1900-01-01). N.º 2 covers a contract with the same object or
the same counterparty as one in force in 2017. -/
def aplicaN2 (mesmoObjeto mesmaContraparte : Bool) : Bool := mesmoObjeto || mesmaContraparte

/-- Source: Lei 114/2017 [corpo] art. 58 n.º 5 (vigor 1900-01-01). N.º 5 covers a new contract with different object and
different counterparty from those in force in 2017. -/
def aplicaN5 (mesmoObjeto mesmaContraparte : Bool) : Bool := !mesmoObjeto && !mesmaContraparte

/-- N.os 2 and 5 cover every contract and never the same one: no gap and no overlap. -/
theorem n2_n5_particao (o c : Bool) : aplicaN2 o c = !aplicaN5 o c := by
  cases o <;> cases c <;> rfl

/-- Source: Lei 114/2017 [corpo] art. 58 n.º 5, n.º 6, n.º 3 (vigor 1900-01-01). The sector member may authorize a new
contract only if n.º 1 is assured (through the compensation) or the Finance member dispenses it. -/
def autorizacaoN5Concedivel (n1Assegurado dispensaConcedida : Bool) : Bool := n1Assegurado || dispensaConcedida

/-- The two despachos of n.º 6. -/
inductive Despacho58 where
  | desfavoravel
  | remessaAFinancas
  deriving DecidableEq

/-- Source: Lei 114/2017 [corpo] art. 58 n.º 6 a), b) (vigor 1900-01-01). When n.º 1 is not assured the sector member
must issue an unfavourable despacho or send the request to the Finance member for the dispensation of n.º 3. -/
def despachosN6 (n1Assegurado : Bool) : List Despacho58 :=
  if n1Assegurado then [] else [.desfavoravel, .remessaAFinancas]

/-- Who receives communications and gives authorizations. -/
inductive Autoridade58 where
  | membroFinancas
  | membroSetorial
  | presidenteOrgaoExecutivoRegional
  | orgaoExecutivoRegional
  | reitorOuPresidente
  deriving DecidableEq

/-- Source: Lei 114/2017 [corpo] art. 58 n.º 4, n.º 10, n.º 11, n.º 12 (vigor 1900-01-01). To whom
the n.º 4 communication goes: the Finance member; the president of the executive body in the regions
and regional business sector; nobody in the cases of n.º 10 and in higher education (n.º 12, given
priority). -/
def destinatarioComunicacao (isencoes : Isencoes58) (regional ensinoSuperior : Bool) :
    Option Autoridade58 :=
  if isentoN4 isencoes ensinoSuperior then none
  else if regional then some .presidenteOrgaoExecutivoRegional
  else some .membroFinancas

/-- Source: Lei 114/2017 [corpo] art. 58 n.º 3, n.º 5, n.º 11, n.º 12 (vigor 1900-01-01). Who authorizes: the dispensation
(`dispensa = true`, n.º 3) is the Finance member's and the new contract (n.º 5) the sector member's, replaced by the
regional executive body in regions and by the rector or president in higher education. -/
def autorizador58 (dispensa regional ensinoSuperior : Bool) : Autoridade58 :=
  if ensinoSuperior then .reitorOuPresidente
  else if regional then .orgaoExecutivoRegional
  else if dispensa then .membroFinancas
  else .membroSetorial

/-- A contract and the facts that matter to art. 58. -/
structure Contrato58 where
  entidade : Entidade58
  isencoes : Isencoes58 := {}
  ensinoSuperior : Bool := false
  mesmoObjeto : Bool
  mesmaContraparte : Bool
  respeitaN2 : Bool
  dispensaConcedida : Bool := false
  autorizacaoPrevia : Bool := false
  comunicadoAtempo : Bool

/-- Source: Lei 114/2017 [corpo] art. 58 n.os 2 to 5, 10, 12, 16 (vigor 1900-01-01). The act is null
when the entity is covered and it breaches n.º 2 (without dispensation), n.º 5 (without prior
authorization, itself a dispensation or an assured compensation) or n.º 4 (communication). -/
def nulo58 (c : Contrato58) : Bool :=
  abrangida58 c.entidade &&
    ((aplicaN2 c.mesmoObjeto c.mesmaContraparte && !isentoN2 c.isencoes && !c.respeitaN2 && !c.dispensaConcedida) ||
     (aplicaN5 c.mesmoObjeto c.mesmaContraparte && !isentoN5 c.isencoes && !c.autorizacaoPrevia) ||
     (!isentoN4 c.isencoes c.ensinoSuperior && !c.comunicadoAtempo))

/-- A university that renews within n.º 2 owes no communication; another service does. -/
example : [true, false].map (fun ensinoSuperior =>
    nulo58 { entidade := .outraPessoaColetivaPublica, ensinoSuperior, mesmoObjeto := true,
             mesmaContraparte := true, respeitaN2 := true, comunicadoAtempo := false }) =
    [false, true] := by decide

/-- A contract of an entity outside the article is never null under it. -/
theorem nulo58_fora_do_ambito (c : Contrato58) (h : abrangida58 c.entidade = false) : nulo58 c = false := by
  simp [nulo58, h]

/-! ## Art. 63 -/

/-- Source: Lei 114/2017 [corpo] art. 63 n.º 1, n.º 2 (vigor 1900-01-01). A period of reduced or suspended contract by
pre-retirement counts for aposentação only for CGA subscribers who are not public-employment contract holders, after
the law's entry into force, while subscriber and employer keep paying contributions at the normal rate. -/
def periodoReleva63 (posteriorAEntradaEmVigor subscritorCGA naoTitularContratoFP preReforma
    contribuicoesNormaisMantidas : Bool) : Bool :=
  posteriorAEntradaEmVigor && subscritorCGA && naoTitularContratoFP && preReforma && contribuicoesNormaisMantidas

/-- The 55th birthday: same month and day 55 years after birth, or 28 February. -/
def aniversario55 (nascimento : Date) : Date := addMonths nascimento (12 * 55)

example : [⟨1964, 2, 29⟩, ⟨1964, 3, 1⟩].map aniversario55 = [⟨2019, 2, 28⟩, ⟨2019, 3, 1⟩] := by
  decide

/-- Source: Lei 114/2017 [corpo] art. 63 n.º 3 (vigor 1900-01-01). Days of the period `[inicio, fim)` that count: those
before the 55th birthday count only when the burden of the corresponding part of the pension is not the CGA's. -/
def diasRelevantes63 (inicio fim nascimento : Date) (encargoDaCGA : Bool) : Nat :=
  fim.toDays - (if encargoDaCGA && inicio.toDays < (aniversario55 nascimento).toDays
    then (aniversario55 nascimento).toDays else inicio.toDays)

theorem diasRelevantes63_le (i f n : Date) (b : Bool) : diasRelevantes63 i f n b ≤ f.toDays - i.toDays := by
  unfold diasRelevantes63
  split
  · rename_i hc
    simp at hc
    omega
  · omega

theorem diasRelevantes63_antes_dos_55 (i f n : Date) (h : f.toDays ≤ (aniversario55 n).toDays) :
    diasRelevantes63 i f n true = 0 := by
  unfold diasRelevantes63
  split
  · omega
  · rename_i hc
    simp at hc
    omega

/-! ## Art. 64 -/

/-- Facts about a member of the forces of art. 64. -/
structure Passagem64 where
  abrangido : Bool
  saudeAtestada : Bool
  limiteIdadeOuPermanenciaAtingido : Bool
  condicoesLegaisReunidas : Bool
  anosServico : Nat
  idade : Nat
  adequacaoEfetivosEmReestruturacao : Bool
  excluidoPromocao : Bool
  /-- c): the statutes attach this consequence to the exclusion. -/
  consequenciaEstatutaria : Bool
  condicoesJaReunidasNaEntradaEmVigor : Bool

/-- Source: Lei 114/2017 [corpo] art. 64 b) (vigor 1900-01-01). Alínea b): limits of age or of time in rank reached, or
the legal conditions met after 36 years of service and 55 years of age to adjust numbers in a restructuring. -/
def alineaB64 (p : Passagem64) : Bool :=
  p.limiteIdadeOuPermanenciaAtingido ||
    (p.condicoesLegaisReunidas && decide (36 ≤ p.anosServico) && decide (55 ≤ p.idade) && p.adequacaoEfetivosEmReestruturacao)

/-- Source: Lei 114/2017 [corpo] art. 64 a), b), c), d) (vigor 1900-01-01). Passage to reserve, pre-retirement or
availability of the listed forces is possible only in the four cases a) to d). -/
def passagemPermitida64 (p : Passagem64) : Bool :=
  !p.abrangido || p.saudeAtestada || alineaB64 p ||
    (p.excluidoPromocao && p.consequenciaEstatutaria) || p.condicoesJaReunidasNaEntradaEmVigor

/-- Without the age or time-in-rank limits, the restructuring route of alínea b) needs 36 years of service and 55 of age. -/
theorem alineaB64_exige_36_e_55 (p : Passagem64) (h1 : p.limiteIdadeOuPermanenciaAtingido = false)
    (h : alineaB64 p = true) : 36 ≤ p.anosServico ∧ 55 ≤ p.idade := by
  simp [alineaB64, h1] at h
  omega

/-! ## Art. 69 -/

inductive Regiao where
  | acores
  | madeira
  deriving DecidableEq

/-- Source: Lei 114/2017 [corpo] art. 69 n.º 1 a), b) (vigor 1900-01-01). Transfer under art. 48 of the Lei das Finanças
das Regiões Autónomas: 185 182 464 € (Açores), 177 413 491 € (Madeira). -/
def transferencia48 : Regiao → Cents
  | .acores => 185182464 * euro
  | .madeira => 177413491 * euro

/-- Source: Lei 114/2017 [corpo] art. 69 n.º 2 a), b) (vigor 1900-01-01). Transfer under art. 49: 74 072 986 € (Açores),
70 965 397 € (Madeira). -/
def transferencia49 : Regiao → Cents
  | .acores => 74072986 * euro
  | .madeira => 70965397 * euro

/-- Source: Lei 114/2017 [corpo] art. 69 n.º 1, n.º 2 (vigor 1900-01-01). Total transferred to a region. -/
def totalTransferencia69 (r : Regiao) : Cents := transferencia48 r + transferencia49 r

/-- The art. 49 amount of each region is exactly 40 % of its art. 48 amount, rounded up to the euro. -/
theorem transferencia49_e_40_por_cento (r : Regiao) :
    transferencia49 r / euro = (2 * (transferencia48 r / euro) + 4) / 5 := by
  cases r <;> decide

/-! ## Art. 70 -/

/-- Source: Lei 114/2017 [corpo] art. 70 n.º 1, n.º 2 (vigor 1900-01-01). A region may contract a loan raising net debt
only for the excepted purposes (projects co-financed by EU funds, reimbursable grants or financial instruments) and only
while its total debt (net of those amounts) does not exceed 50 % of the previous year's regional GDP. -/
def emprestimoRegional70 (aumentaEndividamentoLiquido financiamentoExcecionado : Bool)
    (dividaTotalLiquida pibAnoAnterior : Cents) : Bool :=
  !aumentaEndividamentoLiquido ||
    (financiamentoExcecionado && decide (2 * dividaTotalLiquida ≤ pibAnoAnterior))

/-- Source: Lei 114/2017 [corpo] art. 70 n.º 3 (vigor 1900-01-01). Funded debt for consolidation and arrears
regularisation, up to 75 000 000 € in total, with the Finance member's authorization. -/
def emprestimoConsolidacao70 (jaContraido novo : Cents) (autorizado : Bool) : Bool :=
  autorizado && decide (jaContraido + novo ≤ 75000000 * euro)

/-! ## Art. 71 -/

/-- Source: Lei 114/2017 [corpo] art. 71 n.º 2 (vigor 1900-01-01). The State pays 50 % of the construction expense of the
Madeira Central Hospital, as the works are in condition to be paid (the expense passed in is the payable expense). -/
def apoioHospital71 (despesaPagavel : Cents) : Cents := despesaPagavel * 50 / 100

theorem apoioHospital71_limites (d : Cents) : 2 * apoioHospital71 d ≤ d ∧ d ≤ 2 * apoioHospital71 d + 1 := by
  unfold apoioHospital71
  simp only [Cents] at *
  omega

/-! ## Art. 76 -/

/-- Source: Lei 114/2017 [corpo] art. 76 n.º 2 (vigor 1900-01-01). Negotiations with the Madeira Government must open
within 30 days of the law's entry into force (a date the article does not state, hence a parameter). -/
def prazoNegociacoes76 (entradaEmVigor : Date) : Date := passaFim (entradaEmVigor.addDays 30)

/-- Source: Lei 114/2017 [corpo] art. 76 n.º 2 (vigor 1900-01-01). The opening is on time when on or before the deadline. -/
def negociacoesAtempo76 (entradaEmVigor abertura : Date) : Bool := decide (abertura ≤ prazoNegociacoes76 entradaEmVigor)

/-! ## Arts. 77 and 78 -/

/-- Source: Lei 114/2017 [corpo] art. 77 n.º 1 a) (vigor 1900-01-01). General subvention to the FEF: 1 844 491 677 €. -/
def fef77 : Cents := 1844491677 * euro

/-- Source: Lei 114/2017 [corpo] art. 77 n.º 1 b) (vigor 1900-01-01). Specific subvention to the FSM: 163 325 967 €. -/
def fsm77 : Cents := 163325967 * euro

/-- Source: Lei 114/2017 [corpo] art. 77 n.º 1 c) (vigor 1900-01-01). Participation of 5 % in IRS, set at 483 994 435 €;
the rate is in milli-percent. -/
def irsMunicipios77 : Cents := 483994435 * euro
def taxaParticipacaoIRS77 : Rate := 5000

/-- Source: Lei 114/2017 [corpo] art. 77 n.º 1 (vigor 1900-01-01). Sum of the three municipal shares. -/
def totalMunicipios77 : Cents := fef77 + fsm77 + irsMunicipios77

/-- Source: Lei 114/2017 [corpo] art. 77 n.º 5 (vigor 1900-01-01). Global general subvention for the freguesias:
197 775 207 €. -/
def subvencaoFreguesias77 : Cents := 197775207 * euro

/-- What the FSM may finance. -/
inductive FinalidadeFSM where
  | preEscolar
  | primeiroCiclo
  | transportesEscolares3Ciclo
  | outra
  deriving DecidableEq

/-- Source: Lei 114/2017 [corpo] art. 77 n.º 4 (vigor 1900-01-01). The FSM is used exclusively for pre-school and
first-cycle competences and school transport of the third cycle. -/
def finalidadeFSMValida : FinalidadeFSM → Bool
  | .outra => false
  | _ => true

/-- Source: Lei 114/2017 [corpo] art. 78 n.º 1 (vigor 1900-01-01). Variable IRS participation: 420 662 180 €. -/
def irsVariavel78 : Cents := 420662180 * euro

/-- Source: Lei 114/2017 [corpo] art. 78 n.º 2 (vigor 1900-01-01). Each of the twelve monthly instalments, rounded down. -/
def duodecimo78 : Cents := irsVariavel78 / 12

/-- Source: Lei 114/2017 [corpo] art. 78 n.º 2 (vigor 1900-01-01). Cents left over after twelve equal instalments; the
text does not say who receives them. -/
def duodecimo78Resto : Cents := irsVariavel78 % 12

/-- Source: Lei 114/2017 [corpo] art. 78 n.º 2 (vigor 1900-01-01). The instalment of `mes` of `ano` is paid on time when
paid on or before the 15th of that month. -/
def pagamentoAtempo78 (ano mes : Nat) (data : Date) : Bool :=
  decide (data ≤ passaFim ⟨ano, mes, 15⟩)

/-- 15 April 2018 is a Sunday, and 15 August a holiday. -/
example : [pagamentoAtempo78 2018 4 ⟨2018, 4, 16⟩, pagamentoAtempo78 2018 4 ⟨2018, 4, 17⟩,
    pagamentoAtempo78 2018 8 ⟨2018, 8, 16⟩] = [true, false, true] := by
  decide +kernel

theorem duodecimo78_resto : 12 * duodecimo78 + duodecimo78Resto = irsVariavel78 ∧ duodecimo78Resto ≠ 0 := by
  decide

/-! ## Art. 79 -/

/-- Source: Lei 114/2017 [corpo] art. 79 n.º 1 (vigor 1900-01-01). Amount distributed in 2018 for the pay of the
presidents of the juntas in full-time or half-time regime: 8 003 084 €. -/
def montante79 : Cents := 8003084 * euro

/-- Source: Lei 114/2017 [corpo] art. 79 n.º 2 (vigor 1900-01-01). The option for the full-time or half-time regime must
be requested to DGAL by the end of the first quarter of 2018. -/
def opcaoAtempo79 (pedido : Date) : Bool := decide (pedido ≤ ⟨2018, 3, 31⟩)

/-! ## Art. 82 -/

/-- Source: Lei 114/2017 [corpo] art. 82 n.º 2 (vigor 1900-01-01). Mean of the effective revenue of the two last years in
the same periods. -/
def mediaDoisAnos82 (anoMenosUm anoMenosDois : Cents) : Cents := (anoMenosUm + anoMenosDois) / 2

/-- Source: Lei 114/2017 [corpo] art. 82 n.º 2 (vigor 1900-01-01). Ceiling of the expected own
revenue of entities with arrears at 31 December 2017: 85 % of the mean of the two last years, each
one without its one-off or extraordinary revenue. -/
def limiteReceita82 (anoMenosUm pontualMenosUm anoMenosDois pontualMenosDois : Cents) : Cents :=
  85 * (anoMenosUm - pontualMenosUm + (anoMenosDois - pontualMenosDois)) / 200

/-- Source: Lei 114/2017 [corpo] art. 82 n.º 2 (vigor 1900-01-01). Other reading: the one-off
revenue of the two years deducted once from the mean, before the 85 %. -/
def limiteReceita82NaMedia (media pontual : Cents) : Cents := 85 * (media - pontual) / 100

/-- 1000 € and 1200 €, of which 200 € one-off: 850 €, or 765 € in the other reading. -/
example : limiteReceita82 (1000 * euro) 0 (1200 * euro) (200 * euro) = 850 * euro ∧
    limiteReceita82NaMedia (mediaDoisAnos82 (1000 * euro) (1200 * euro)) (200 * euro) =
      765 * euro := by decide

/-- Source: Lei 114/2017 [corpo] art. 82 n.º 2 (vigor 1900-01-01). Other reading: 85 % of the mean, then the one-off
revenue deducted. -/
def limiteReceita82Alt (media pontual : Cents) : Cents := 85 * media / 100 - pontual

theorem limite82_na_media_menor (receitaUm receitaDois pontualUm pontualDois : Cents)
    (hu : 0 ≤ pontualUm) (hd : 0 ≤ pontualDois) :
    limiteReceita82NaMedia (mediaDoisAnos82 receitaUm receitaDois) (pontualUm + pontualDois) ≤
      limiteReceita82 receitaUm pontualUm receitaDois pontualDois := by
  unfold limiteReceita82NaMedia mediaDoisAnos82 limiteReceita82
  simp only [Cents] at *
  omega

theorem limite82_alt_menor (m p : Cents) (h : 0 ≤ p) :
    limiteReceita82Alt m p ≤ limiteReceita82NaMedia m p := by
  unfold limiteReceita82Alt limiteReceita82NaMedia
  simp only [Cents] at *
  omega

inductive Autarquia where
  | municipio
  | freguesia
  deriving DecidableEq

/-- Source: Lei 114/2017 [corpo] art. 82 n.º 5 (vigor 1900-01-01). A municipality or freguesia is excluded from Lei 8/2012
and DL 127/2012 in 2018 if at 31 December 2017 it met the reporting duties to the Tribunal de Contas and DGAL and its own
debt limit (the municipal one for municipalities, the freguesia one for freguesias). -/
def excluida82 (tipo : Autarquia) (reporteTC reporteDGAL limiteMunicipal limiteFreguesia : Bool) : Bool :=
  reporteTC && reporteDGAL && (match tipo with | .municipio => limiteMunicipal | .freguesia => limiteFreguesia)

/-- Source: Lei 114/2017 [corpo] art. 82 n.º 6 (vigor 1900-01-01). The exclusion takes effect after the approval of the
accounts and from the date of the communication of compliance to DGAL. -/
def exclusaoEfetiva82 (hoje aprovacaoContas comunicacaoDGAL : Date) : Bool :=
  decide (aprovacaoContas < hoje) && decide (comunicacaoDGAL ≤ hoje)

/-! ## Art. 83 -/

/-- Source: Lei 114/2017 [corpo] art. 83 n.º 1 (vigor 1900-01-01). In 2018, local authorities with overdue recognised debt to
multimunicipal water, sanitation or waste systems, or to State-municipality partnerships, may agree its settlement over at
most 25 years (300 months). -/
def acordoRegularizacaoValido83 (anoCelebracao prazoMeses : Nat) (dividaVencidaReconhecida credorAbrangido : Bool) : Bool :=
  decide (anoCelebracao = 2018) && dividaVencidaReconhecida && credorAbrangido && decide (prazoMeses ≤ 300)

/-- Source: Lei 114/2017 [corpo] art. 83 n.º 7 (vigor 1900-01-01). Exceeding the debt limit because debt not recognised
before 31 December 2017, and not counted for the limit until then, is recognised may be authorized
by a joint despacho of the members for finance, local authorities and environment. -/
def ultrapassagemAutorizada83 (dividaNaoReconhecidaAte2017 naoRelevavaParaLimite despachoFinancas
    despachoAutarquias despachoAmbiente : Bool) : Bool :=
  dividaNaoReconhecidaAte2017 && naoRelevavaParaLimite &&
    despachoFinancas && despachoAutarquias && despachoAmbiente

/-- Source: Lei 114/2017 [corpo] art. 83 n.º 9 (vigor 1900-01-01). A local authority that exceeds the limit of n.º 8 by
concluding the agreements is not subject to art. 61 of Lei 73/2013. -/
def sujeitaArt61Lei73_83 (celebrouAcordos ultrapassouLimiteN8 : Bool) : Bool := !(celebrouAcordos && ultrapassouLimiteN8)

/-! ## Art. 86 -/

/-- A loan taken to exceed the debt limit under art. 86. -/
structure Emprestimo86 where
  finalidadeExclusivaAouB : Bool
  valorAtualizadoEncargos : Cents
  pagamentosDeterminados : Cents
  margemNoMomento : Cents
  margemInicio2018 : Cents

/-- Source: Lei 114/2017 [corpo] art. 86 n.º 1, n.º 2 a), b) (vigor 1900-01-01). The limit may be exceeded only by a loan
used exclusively to pay a final judicial or arbitral decision or to buy out a concession, whose present value of charges
does not exceed the payments determined, and when the municipality's available debt margin is not less than at the start
of 2018. -/
def ultrapassagemLicita86 (e : Emprestimo86) : Bool :=
  e.finalidadeExclusivaAouB && decide (e.valorAtualizadoEncargos ≤ e.pagamentosDeterminados) &&
    decide (e.margemInicio2018 ≤ e.margemNoMomento)

/-- Source: Lei 114/2017 [corpo] art. 86 n.º 3, n.º 4 (vigor 1900-01-01). A municipality that exceeded the limit must end
2018 with a margin (without the loan's impact) not below the start-of-year one; failing it is treated, for financial
liability, as exceeding the limit. Returns whether the municipality is treated as having exceeded the limit. -/
def equiparadoAUltrapassagem86 (ultrapassouPorEstaVia : Bool) (margemFinalSemEmprestimo margemInicio2018 : Cents) : Bool :=
  ultrapassouPorEstaVia && decide (margemFinalSemEmprestimo < margemInicio2018)

/-- Source: Lei 114/2017 [corpo] art. 86 n.º 5 (vigor 1900-01-01). The regime also covers homologated agreements and
extrajudicial agreements on legal situations constituted before 31 December 2017 and reflected in the 2017 account. -/
def acordoAbrangido86 (constituicaoDaSituacao : Date) (refletidaNaConta2017 : Bool) : Bool :=
  decide (constituicaoDaSituacao < ⟨2017, 12, 31⟩) && refletidaNaConta2017

/-- Source: Lei 114/2017 [corpo] art. 86 n.º 6 (vigor 1900-01-01). Maximum term in years: that of the general rule
(`prazoGeral`, art. 51 n.º 3 of Lei 73/2013) or, in duly justified exceptional situations, 35 years. -/
def prazoMaximo86 (prazoGeral : Nat) (excecionalFundamentada : Bool) : Nat :=
  if excecionalFundamentada then 35 else prazoGeral

/-- Source: Lei 114/2017 [corpo] art. 86 n.º 7 (vigor 1900-01-01). The municipality remains bound by art. 52 n.º 3 a) of
Lei 73/2013 unless it has joined the FAM. -/
def mantemObrigacaoArt52N3a_86 (acedeuFAM : Bool) : Bool := !acedeuFAM

/-! ## Art. 90 -/

/-- Source: Lei 114/2017 [corpo] art. 90 n.º 1 (vigor 1900-01-01). Debt arising from decentralisation does not count for
the debt limit of art. 52 of Lei 73/2013. -/
def dividaRelevanteArt52_90 (dividaTotal dividaDescentralizacao : Cents) : Cents := dividaTotal - dividaDescentralizacao

/-- Source: Lei 114/2017 [corpo] art. 90 n.º 1 (vigor 1900-01-01). Nor does the additional
revenue count for that limit. -/
def receitaRelevanteArt52N90 (receitaTotal receitaDescentralizacao : Cents) : Cents :=
  receitaTotal - receitaDescentralizacao

/-- Source: Lei 114/2017 [corpo] art. 90 n.º 4 (vigor 1900-01-01). The exception: the reduction of the present value of
total charges (old minus new) exceeds the variation (new minus old, signed) of debt service. -/
def excecao90 (vaVelho vaNovo variacaoServico : Cents) : Bool := decide (variacaoServico < vaVelho - vaNovo)

/-- Source: Lei 114/2017 [corpo] art. 90 n.º 3, n.º 4, n.º 5 (vigor 1900-01-01). A new loan to pay decentralisation debt
may run at most 20 years; it must not raise total debt and, when it repays existing loans or leases, its present value of
total charges (capital, interest, commissions, penalties) must be below that of the debt repaid,
except under n.º 4.

The part of the loan that pays the penalty of n.º 5 (`penalizacao`) is out of the total-debt test,
if there is debt to repay and the present value falls. -/
def novoEmprestimo90Licito (prazoAnos : Nat) (dividaAntes dividaDepois penalizacao : Cents)
    (pagaVigentes : Bool)
    (vaVelho vaNovo variacaoServico : Cents) : Bool :=
  let descontada := if pagaVigentes && decide (vaNovo < vaVelho) then penalizacao else 0
  decide (prazoAnos ≤ 20) && decide (dividaDepois - descontada ≤ dividaAntes) &&
    (!pagaVigentes || decide (vaNovo < vaVelho) || excecao90 vaVelho vaNovo variacaoServico)

/-- A debt of 100 000 € repaid with a loan of 102 000 €, 2000 € of them for the penalty; in the
strict reading the loan is refused. -/
example : novoEmprestimo90Licito 20 (100000 * euro) (102000 * euro) (2000 * euro) true 120 110 0 =
      true ∧
    novoEmprestimo90Licito 20 (100000 * euro) (102000 * euro) 0 true 120 110 0 = false := by decide

/-- No penalty is taken out with nothing to repay, nor when the present value rises. -/
example : novoEmprestimo90Licito 20 100 1000 900 false 0 0 0 = false ∧
    novoEmprestimo90Licito 20 100000 102000 2000 true 100 105 (-10) = false := by decide

/-- With the variation of debt service read as a non-negative amount, the exception of n.º 4 can never apply: condition b)
of n.º 3 fails only when the present value did not fall, and then there is no reduction to exceed the variation. -/
theorem excecao90_vazia_se_variacao_nao_negativa (vaVelho vaNovo v : Cents) (hv : 0 ≤ v) (h : ¬ vaNovo < vaVelho) :
    excecao90 vaVelho vaNovo v = false := by
  unfold excecao90
  simp only [Cents] at *
  simp
  omega

/-! ## Art. 93 -/

/-- Source: Lei 114/2017 [corpo] art. 93 n.º 1, n.º 2 (vigor 1900-01-01). Minimum reduction, in addition to the PAEL one,
of 10 % (rounded up to the cent) of the payments in arrears over 90 days recorded in SIIAL in September 2017; not
required of municipalities bound to a municipal adjustment programme. -/
def reducaoMinima93 (arrears90Setembro2017 : Cents) (programaDeAjustamento : Bool) : Cents :=
  if programaDeAjustamento then 0 else (arrears90Setembro2017 + 9) / 10

/-- Source: Lei 114/2017 [corpo] art. 93 n.º 3 (vigor 1900-01-01). When the reduction is not met, the State transfers are
withheld in the amount of the shortfall, up to the limit of art. 39 of Lei 73/2013 (an input). -/
def retencao93 (arrears90Setembro2017 reducaoEfetiva limiteArt39 : Cents) (programaDeAjustamento : Bool) : Cents :=
  min limiteArt39 (max 0 (reducaoMinima93 arrears90Setembro2017 programaDeAjustamento - reducaoEfetiva))

/-- Source: Lei 114/2017 [corpo] art. 93 n.º 4 (vigor 1900-01-01). A municipality's contribution to the FAM is not part of
the total debt for the limit of art. 52 n.º 1 of Lei 73/2013. -/
def dividaTotalRelevante93 (dividaTotal contribuicaoFAM : Cents) : Cents := dividaTotal - contribuicaoFAM

theorem retencao93_nula_se_cumpre (a r l : Cents) (p : Bool) (h : reducaoMinima93 a p ≤ r) (hl : 0 ≤ l) :
    retencao93 a r l p = 0 := by
  unfold retencao93
  simp only [Cents] at *
  omega

theorem retencao93_limitada (a r l : Cents) (p : Bool) : retencao93 a r l p ≤ l := by
  unfold retencao93
  simp only [Cents] at *
  omega

/-! ## Art. 101 -/

/-- Source: Lei 114/2017 [corpo] art. 101 n.º 1 (vigor 1900-01-01). A municipality qualifies if its total debt is below 2,25
times the mean net current revenue of the three previous years, i.e. below 3/4 of their sum. -/
def qualifica101 (dividaTotal somaReceitaCorrenteLiquida3Anos : Cents) : Bool :=
  decide (4 * dividaTotal < 3 * somaReceitaCorrenteLiquida3Anos)

/-- Source: Lei 114/2017 [corpo] art. 101 n.º 3 (vigor 1900-01-01). The debt-service condition may fail if the reduction of
the present value of total charges exceeds the variation (new minus old, signed) of the debt service. -/
def excecao101 (vaVelho vaNovo variacaoServico : Cents) : Bool := decide (variacaoServico < vaVelho - vaNovo)

/-- Source: Lei 114/2017 [corpo] art. 101 n.os 1 to 4 (vigor 1900-01-01). A substitution loan in
2018 is lawful if it only repays debt in force at 31 December 2017, the present value of its total
charges falls, total debt does not rise (without the penalty of n.º 4) and debt service falls, or
the exception of n.º 3 applies. -/
def substituicaoLicita101 (ano : Nat) (qualifica aplicacaoExclusiva : Bool) (vaVelho vaNovo : Cents)
    (dividaAntes dividaDepois penalizacao servicoAntes servicoDepois : Cents) : Bool :=
  decide (ano = 2018) && qualifica && aplicacaoExclusiva && decide (vaNovo < vaVelho) &&
    decide (dividaDepois - penalizacao ≤ dividaAntes) &&
    (decide (servicoDepois < servicoAntes) || excecao101 vaVelho vaNovo (servicoDepois - servicoAntes))

/-- The exception of n.º 3 is reachable: the service rises by 5 but the present value falls by 10. -/
theorem excecao101_alcancavel :
    substituicaoLicita101 2018 true true 100 90 50 50 0 10 15 = true := by
  decide

/-! ## Art. 103 -/

/-- The budget in execution. -/
inductive Orcamento103 where
  | anteriorComModificacoes
  | novoAprovado
  deriving DecidableEq

/-- Source: Lei 114/2017 [corpo] art. 103 n.º 1, n.º 2, n.º 3 (vigor 1900-01-01). In 2018, while the local authority's
budget is not approved, the 2017 budget (with its changes up to 31 December 2017) and the 2017 multi-year framework stay
in execution; their annual limits and duration are not altered. -/
def orcamentoEmExecucao103 (aprovado : Bool) : Orcamento103 :=
  if aprovado then .novoAprovado else .anteriorComModificacoes

/-! ## Art. 105 -/

/-- Source: Lei 114/2017 [corpo] art. 105 n.º 1 (vigor 1900-01-01). Annual-equivalent mean of property-sale revenue: the sum
of the 36 months before the month of preparation, divided by three. -/
def mediaAnual105 (receitas36Meses : List Cents) : Cents := receitas36Meses.foldl (· + ·) 0 / 3

/-- Source: Lei 114/2017 [corpo] art. 105 n.º 1 (vigor 1900-01-01). Literal month-by-month mean (sum over 36). -/
def mediaMensal105 (receitas36Meses : List Cents) : Cents := receitas36Meses.foldl (· + ·) 0 / 36

/-- Source: Lei 114/2017 [corpo] art. 105 n.º 1, n.º 2 (vigor 1900-01-01). The property-sale revenue budgeted for 2019 may
not exceed the mean, unless a contract already concluded for the sale is shown. -/
def orcamentacaoLicita105 (orcamentada media : Cents) (contratoDemonstrado : Bool) : Bool :=
  decide (orcamentada ≤ media) || contratoDemonstrado

/-- Source: Lei 114/2017 [corpo] art. 105 n.º 3 (vigor 1900-01-01). If the sale does not materialise
in the year foreseen,
the budgeted revenue (and the expenditure resulting from it) is reduced by the unrealised amount. -/
def receitaReduzida105 (orcamentada naoRealizado : Cents) : Cents := orcamentada - naoRealizado

/-- Once a contract is shown, the text sets no upper bound on the budgeted revenue. -/
theorem sem_teto_com_contrato (o m : Cents) : orcamentacaoLicita105 o m true = true := by
  simp [orcamentacaoLicita105]

/-! ## Arts. 106 and 107 -/

/-- Source: Lei 114/2017 [corpo] art. 106 (vigor 1900-01-01). In 2018 the percentage of art. 52 n.º 3 b) of Lei 73/2013
(`base`, milli-percent) may be widened to 60 % exclusively for buying leased goods with purchase option, when the
monthly instalment of the loan is below that of the lease and the joint opinion of the finance and local-authority
members exists. -/
def percentagemAdmissivel106 (base : Rate) (ano : Nat) (soAquisicaoLocacao encargoMensalMenor parecerConjunto : Bool) : Rate :=
  if ano = 2018 && soAquisicaoLocacao && encargoMensalMenor && parecerConjunto then max base 60000 else base

/-- Source: Lei 114/2017 [corpo] art. 107 n.º 1 (vigor 1900-01-01). In 2018 the same percentage may be widened to 30 %
exclusively because of loans for urban rehabilitation operations. -/
def percentagemAdmissivel107 (base : Rate) (ano : Nat) (soReabilitacaoUrbana : Bool) : Rate :=
  if ano = 2018 && soReabilitacaoUrbana then max base 30000 else base

theorem percentagem106_nunca_reduz (b : Rate) (a : Nat) (x y z : Bool) : b ≤ percentagemAdmissivel106 b a x y z := by
  unfold percentagemAdmissivel106
  simp only [Rate] at *
  split <;> omega

/-! ## Art. 110 -/

/-- Source: Lei 114/2017 [corpo] art. 110 n.º 1, n.º 2 (vigor 1900-01-01). 10 € per pensioner, 6 €
if at least one of the pensions was updated between 2011 and 2015. -/
def base110 (atualizadaEntre2011e2015 : Bool) : Cents :=
  if atualizadaEntre2011e2015 then 6 * euro else 10 * euro

/-- Source: Lei 114/2017 [corpo] art. 110 n.os 1 to 4 (vigor 1900-01-01). Extraordinary update in
August 2018, for the pensions of n.º 4 when the global pension (after January 2018) is at most 1,5
times the IAS: the base amount less the annual update of January 2018 (`janeiro`). -/
def atualizacaoExtraordinaria110 (ias pensaoGlobal janeiro : Cents)
    (pensaoAbrangida atualizadaEntre2011e2015 : Bool) : Cents :=
  if pensaoAbrangida && decide (2 * pensaoGlobal ≤ 3 * ias) then
    max 0 (base110 atualizadaEntre2011e2015 - janeiro)
  else 0

/-- A pension of 400 € that rose 7 € in January, with an IAS of 428,90 €: 3 €. -/
example : atualizacaoExtraordinaria110 42890 (400 * euro) (7 * euro) true false = 3 * euro := by
  decide

/-- Cliff: for every IAS, the pensioner `p` at the threshold (the last amount with `2p ≤ 3 IAS`) ends August with more
than the one a cent above (`p + 1`), who gets nothing, if January gave less than the base by more
than a cent. -/
theorem pensao110_degrau (ias p janeiro : Cents) (b : Bool) (h1 : 2 * p ≤ 3 * ias)
    (h2 : 3 * ias < 2 * (p + 1)) (hj : janeiro + 1 < base110 b) :
    p + 1 + atualizacaoExtraordinaria110 ias (p + 1) janeiro true b <
      p + atualizacaoExtraordinaria110 ias p janeiro true b := by
  have e1 : decide (2 * p ≤ 3 * ias) = true := by simpa using h1
  have e2 : decide (2 * (p + 1) ≤ 3 * ias) = false := by simp; omega
  unfold atualizacaoExtraordinaria110
  rw [e1, e2]
  simp only [Cents, Bool.and_true, Bool.and_false, if_true, Bool.false_eq_true, if_false] at *
  omega

/-! ## Art. 112 -/

/-- Source: Lei 114/2017 [corpo] art. 112 n.º 1, n.º 2 (vigor 1900-01-01). Compulsory military service and its bonuses count
in full for aposentação or reforma, whatever the social-security scheme at the time and without any payment; this covers
those who have not yet asked for it or whose process is still open. -/
def tempoMilitarContado112 (tempoServico bonificacoes : Nat) (jaRequereu processoConcluido : Bool) : Option Nat :=
  if jaRequereu && processoConcluido then none else some (tempoServico + bonificacoes)

/-- Source: Lei 114/2017 [corpo] art. 112 n.º 3 (vigor 1900-01-01). The Government approves the implementing legislation
within 30 days of the law's entry into force. -/
def prazoLegislacao112 (entradaEmVigor : Date) : Date := passaFim (entradaEmVigor.addDays 30)

/-! ## Art. 116 -/

/-- Source: Lei 114/2017 [corpo] art. 116 n.º 1 (vigor 1900-01-01). Amount transferred to the FEFSS: the annual balance of the
previdential system (only if positive) plus the revenue from sale of assets. -/
def transferenciaFEFSS116 (saldoAnual receitasAlienacao : Cents) : Cents := max 0 saldoAnual + receitasAlienacao

/-- Source: Lei 114/2017 [corpo] art. 116 n.º 2 (vigor 1900-01-01). The FEFSS participation in the Fundo Nacional de
Reabilitação do Edificado is at most 50 000 000 €. -/
def participacaoFNRE116Licita (investimento : Cents) : Bool := decide (investimento ≤ 50000000 * euro)

/-! ## Art. 119 -/

/-- Source: Lei 114/2017 [corpo] art. 119 n.º 2 (vigor 1900-01-01). Social security and CGA send to AT the benefits paid in
year `ano` by the end of February of the following year. -/
def prazoEnvioPrestacoes119 (ano : Nat) : Date :=
  passaFim ⟨ano + 1, 2, Date.daysInMonth (ano + 1) 2⟩

/-- 28 February 2021 is a Sunday. -/
example : prazoEnvioPrestacoes119 2020 = ⟨2021, 3, 1⟩ := by decide +kernel

/-- Source: Lei 114/2017 [corpo] art. 119 n.º 3 (vigor 1900-01-01). AT sends the income of the IRS annexes within 60 days
after the deadline for delivering the declaration. -/
def prazoEnvioRendimentos119 (prazoEntregaIRS : Date) : Date :=
  passaFim (prazoEntregaIRS.addDays 60)

/-- Last day of the second month after the month of `alteracao`. -/
def ultimoDiaSegundoMes (alteracao : Date) : Date :=
  let m := alteracao.m + 2
  let y := if 12 < m then alteracao.y + 1 else alteracao.y
  let m' := if 12 < m then m - 12 else m
  ⟨y, m', Date.daysInMonth y m'⟩

/-- Source: Lei 114/2017 [corpo] art. 119 n.º 3 (vigor 1900-01-01). When the income changes, AT
sends it by the end of the second month after the change. -/
def prazoEnvioAlteracao119 (alteracao : Date) : Date := passaFim (ultimoDiaSegundoMes alteracao)

/-- 30 September 2018 is a Sunday. -/
example : prazoEnvioAlteracao119 ⟨2018, 7, 10⟩ = ⟨2018, 10, 1⟩ := by decide +kernel

theorem ultimoDiaSegundoMes_valid (t : Date) (h : t.valid = true) :
    (ultimoDiaSegundoMes t).valid = true := by
  unfold Date.valid at h ⊢
  simp only [Bool.and_eq_true, decide_eq_true_eq] at h ⊢
  unfold ultimoDiaSegundoMes
  by_cases hm : 12 < t.m + 2
  · have hb := daysInMonth_bounds (t.y + 1) (t.m + 2 - 12)
    simp only [hm, if_true]
    omega
  · have hb := daysInMonth_bounds t.y (t.m + 2)
    simp only [hm, if_false]
    omega

end Law.Acts.Lei_114_2017.P002
