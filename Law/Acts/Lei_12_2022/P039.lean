import Law.Common
import Law.Prazos.Auxiliares

/-!
# Lei 12/2022 (Orçamento do Estado para 2022), batch 039: arts. 102 to 163

## Articles formalized
art. 102 (2022 debt-regularisation agreements of local authorities: ≤ 25 years, 2019-12-31 read as 2021-12-31,
payers of n.os 3/4, early amortisation ≥ one instalment, art. 52 limit exception by despacho, art. 61 exemption,
30 % interest reduction within 180 days), 103 (n.º 2: 40 % instead of 20 % of the available margin, 2022, co-financed
projects), 113 (resource-condition referential + 25 % for the subsequent social unemployment benefit, age ≥ 52 and
art. 57 access), 117 (annulment of social-security credits), 119 (FNRE cap 50 000 000 €, interest waiver if paid by
2022-06-30, n.º 4 onerosidade and n.º 6 dispensation until 2026-12-31), 122 (n.os 2/3 information deadlines),
124 (Garantia para a Infância: 840 € in 2022, 1 200 € in 2023; abono 600 € in 2023; 30-day regulation),
134 (leasing cap 32 638 000 €), 135 (advances of EU funds: per-group caps, compensation, deadlines, IFAP 15 000 000 €),
136 (treasury unity: who is bound, sanctions of n.º 8), 137 (State and other guarantee ceilings), 138 / 139 (use of
chapter 60 / 70 balances), 141 (net borrowing 16 200 000 000 €), 142 (IHRU 50 000 000 €, 5-year capital use),
143 (gross issuance ceiling, 50-year term), 144 (15 % FX exposure), 145 (floating debt 25 000 000 000 €),
147 (n.º 4: + 1 000 000 000 €), 149 (JMJ direct award, 10-day remittance to the TdC, efficacy, debt-limit exclusion),
152 (credit line extended to end 2022, 18-month grace), 153 (2-year residence permits issued in 2022, 3-year renewals),
154 (quota suspended in 2022; priority deemed verified after 15 working days), 163 (firefighter associations: reference
budget, 0 % / + 5,43 % band, 125 % for groupings, 6 % to the FPSB).

Triaged: none.

## Modelling choices and readings
* Money is `Cents`; rates are milli-percent and percentages are kept exact (`Law.scaled`, 10⁻⁵ cent).
* Entry into force: art. 338 (read in the DB) says the law enters into force the day after publication; the publication
  date 2022-06-27 is the DB header of the act. So `entradaEmVigor = 2022-06-28`.
* Art. 102 n.º 13: "no prazo máximo de 180 dias a contar da entrada em vigor" counted as 180 calendar days after
  2022-06-28. The last is 25 December 2022, a Sunday and a holiday, and passes to Monday the 26th
  (Código Civil, art. 279 e), `passaFim`; so do the ends of art. 122 n.os 2 and 3). This falls
  inside "Em 2022" of n.º 1 (`janela180_dentro_de_2022`), so the two
  periods do not conflict. The 25-year ceiling is counted in months (300).
* Art. 102 n.º 10 covers both debt newly recognised and debt already recognised by 2021-12-31, i.e. every debt of an
  agreement: the exception then turns only on the despacho (`n10_so_depende_do_despacho`).
* Art. 103 n.º 2: the ordinary 20 % is Lei 73/2013 art. 52 n.º 3 b), read in the DB only in its version in force from
  2024-01-01; it is used as the baseline for 2022 on the assumption that the 20 % was the same then. Art. 103 cites
  "Lei n.º 73/2013, de 7 de setembro" where art. 102 says "de 3 de setembro": a date slip, not a finding.
* Art. 113: the referential of DL 220/2006 art. 24 n.º 2 is 80 % of the IAS (read in the DB, version vigor 2026-08-14);
  + 25 % gives exactly 100 % of the IAS (`referencial_agravado_e_ias`). "Não podem ultrapassar" is read as ≤.
* Art. 117: the age/amount grounds apply only to debts "por contribuições, prestações ou rendas" (input flag).
* Art. 124 n.º 2: the support is the difference between the target and the abono, never negative; n.º 3 is a target
  for the abono itself (`complemento_2023_com_abono_alvo`: 600 € of support when the abono reaches its 600 € target).
* Art. 135 n.º 3: compensation between the caps is read as keeping only the global sum (4 235 000 000 €).
* Art. 136 n.º 8 b): the retention starts "no segundo mês seguinte à verificação": month + 2.
* Art. 137 n.º 5: the extra 2 000 000 000 € is read as available only for the a)/b) responsibilities.
* Art. 149 n.º 4: the remittance is a condition of efficacy; whether a late remittance (after 10 days) still makes the
  contract effective is not said. Efficacy is modelled as "remitted by the date considered"; timeliness separately.
* Art. 149 n.º 3: the remittance "até 10 dias após a sua celebração" that ends on a Sunday or a
  holiday passes to the next working day (Código Civil, art. 279 e), `passaFim`). The other reading:
  the judicial holidays also count as holidays, because the file goes to a court.
* Art. 135 n.os 1 and 9: "até ao final do exercício orçamental de 2023" is the close of an
  accounting period and stays at 31 December 2023, a Sunday. The other reading: the regularisation
  may be made on 2 January 2024.
* Art. 154 n.º 2: working days are an input count (holidays are not modelled).
* Art. 163: Lei 94/2015 art. 4 n.º 6/7 and art. 8 (read in the DB) give the ordinary band − 5 % / + 10 %, 110 % for
  groupings and 5 % for the FPSB; 2022 narrows the band to 0 % / + 5,43 % (`banda2022_dentro_da_geral`), and raises
  groupings to 125 % and the FPSB to 6 %. The art. 4 n.º 2 formula itself is "(ver documento original)": parameter.
  Whether the n.º 3 band also caps the 125 % of groupings (n.º 5) is not said; the two are modelled separately.

## Year comparisons (other Budget laws read in the DB)
* Net borrowing (art. 141 here): Lei 75-B/2020 art. 177 19 900 000 000 €, Lei 24-D/2022 art. 110 16 000 000 000 €
  (`endividamento_por_ano`).
* State guarantees n.º 1: Lei 75-B/2020 art. 173 5 000 000 000 €, Lei 24-D/2022 art. 106 3 500 000 000 €; other public
  persons: 6 000 000 000 € (2021), 1 000 000 000 € (2022 and 2023) (`garantias_por_ano`).
* Floating debt 25 000 000 000 € and FX exposure 15 % unchanged in 2021, 2022, 2023 (`flutuante_e_cambial_constantes`).

## Notes (not findings)
* Art. 102 n.º 7: if the outstanding balance is below one instalment no early amortisation is possible; harmless,
  since then the next payment settles the debt.
* Art. 119 n.º 6 dispenses n.º 4 "ainda que por entidades sem fins lucrativos", while n.º 4 only reaches public
  occupants: for private occupants the dispensation has no object. Harmless.
* Arts. 138 / 139: in both, the special account closes 7 days after the last payment date (`contas_fecham_7_dias_depois`).

## Findings
None.

## Left out
Art. 102 n.os 2 (other terms of the DL 5/2019 annex), 5, 8, 9, 11 (non-application of other rules; despacho content);
103 n.os 1, 3; 113 n.os 2, 3; 119 n.os 1, 3; 122 n.os 1, 4–7 (information duties without a deadline); 124 n.º 1
"pobreza extrema" (input); 135 n.os 6, 7; 136 n.os 2, 6, 7, 9, 10; 137 n.º 7; 141 n.os 2, 3 (definition, input);
143 n.º 1 b) valuation rules; 147 n.os 1–3 (kinds of operations); 149 n.º 2; 152 n.º 1 conditions of the DL 64/2021
line; 163 n.os 1, 4.
-/

namespace Law.Acts.Lei_12_2022.P039

open Law
open Law.Prazos (passaFim)

def euro : Cents := 100
def cem : Rate := 100000

/-! ## Entry into force -/

/-- Source: Lei 12/2022 [corpo] art. 338 (vigor 1900-01-01). Entry into force the day after publication (2022-06-27). -/
def entradaEmVigor : Date := Date.addDays ⟨2022, 6, 27⟩ 1

theorem entradaEmVigor_eq : entradaEmVigor = ⟨2022, 6, 28⟩ := by decide +kernel

/-! ## Art. 102 — debt-regularisation agreements -/

/-- Source: Lei 12/2022 [corpo] art. 102 n.º 13 (vigor 1900-01-01). Last day to conclude an agreement with the 30 % benefit. -/
def limiteCelebracao : Date := passaFim (entradaEmVigor.addDays 180)

/-- Source: Lei 12/2022 [corpo] art. 102 n.º 1 (vigor 1900-01-01). Agreement concluded in 2022, payment period ≤ 25 years. -/
def acordoAdmissivel (celebracao : Date) (periodoMeses : Nat) : Bool :=
  celebracao.y == 2022 && periodoMeses ≤ 25 * 12

/-- Source: Lei 12/2022 [corpo] art. 102 n.º 13 (vigor 1900-01-01). Agreement with the 30 % interest reduction: within 180 days. -/
def acordoComReducao (celebracao : Date) (periodoMeses : Nat) : Bool :=
  acordoAdmissivel celebracao periodoMeses && decide (entradaEmVigor ≤ celebracao) && decide (celebracao ≤ limiteCelebracao)

theorem limiteCelebracao_eq : limiteCelebracao = ⟨2022, 12, 26⟩ := by decide +kernel

/-- The 180-day window of n.º 13 ends inside 2022, so it never extends the "Em 2022" of n.º 1. -/
theorem janela180_dentro_de_2022 (c : Date) (hm : c.m ≤ 12) (hd : c.d ≤ 31)
    (h1 : entradaEmVigor ≤ c) (h2 : c ≤ limiteCelebracao) : c.y = 2022 := by
  rw [entradaEmVigor_eq] at h1; rw [limiteCelebracao_eq] at h2
  have a : (2022 * 10000 + 6 * 100 + 28 : Nat) ≤ c.y * 10000 + c.m * 100 + c.d := h1
  have b : c.y * 10000 + c.m * 100 + c.d ≤ (2022 * 10000 + 12 * 100 + 26 : Nat) := h2
  omega

/-- Source: Lei 12/2022 [corpo] art. 102 n.º 2 (vigor 1900-01-01). References to 2019-12-31 read as 2021-12-31. -/
def dataReferencia (d : Date) : Date := if d = ⟨2019, 12, 31⟩ then ⟨2021, 12, 31⟩ else d

/-- Source: Lei 12/2022 [corpo] art. 102 n.º 13 (vigor 1900-01-01). Interest due after the 30 % reduction of interest
fallen due by 2021-12-31 (10⁻⁵ cent). -/
def jurosAposReducao (jurosVencidos2021 : Cents) : Int := scaled jurosVencidos2021 70000

/-- Source: Lei 12/2022 [corpo] art. 102 n.º 3 (vigor 1900-01-01). With a concession or DL 90/2009 partnership, payment
must go through a bank account funded by own funds or by the operator's collections. -/
def meioPagamentoValido (concessaoOuParceria viaContaProvisionada : Bool) : Bool :=
  !concessaoOuParceria || viaContaProvisionada

/-- Source: Lei 12/2022 [corpo] art. 102 n.º 4 (vigor 1900-01-01). A capital-holder of the operator may pay when the
municipality holds no direct stake, under a contract in favour of a third party guaranteeing full payment. -/
def pagamentoPorParticipante (autarquiaParticipaDiretamente contratoTerceiroIntegral : Bool) : Bool :=
  !autarquiaParticipaDiretamente && contratoTerceiroIntegral

/-- Source: Lei 12/2022 [corpo] art. 102 n.º 6 (vigor 1900-01-01). Early amortisation only on instalment dates; n.º 7:
at least one instalment (and not more than the balance). -/
def amortizacaoAdmissivel (emDataPrestacao : Bool) (prestacao valor saldo : Cents) : Bool :=
  emDataPrestacao && decide (prestacao ≤ valor) && decide (valor ≤ saldo)

/-- Source: Lei 12/2022 [corpo] art. 102 n.º 10 (vigor 1900-01-01). Exceeding the art. 52 n.º 1 limit may be authorised by
joint despacho, for debt newly recognised or already recognised by 2021-12-31. -/
def ultrapassagemAutorizada (dividaNovaReconhecida : Bool) (despacho : Bool) : Bool :=
  (dividaNovaReconhecida || !dividaNovaReconhecida) && despacho

theorem n10_so_depende_do_despacho (n d : Bool) : ultrapassagemAutorizada n d = d := by
  cases n <;> cases d <;> rfl

/-- Source: Lei 12/2022 [corpo] art. 102 n.º 12 (vigor 1900-01-01). Art. 61 Lei 73/2013 does not apply to a municipality
that exceeds the art. 52 n.º 3 a) limit through these agreements. -/
def sujeitoArt61 (outrasCondicoesArt61 excedeAlinea3aPorAcordo : Bool) : Bool :=
  outrasCondicoesArt61 && !excedeAlinea3aPorAcordo

/-! ## Art. 103 n.º 2 — margin 40 % -/

/-- Source: Lei 73/2013 [corpo] art. 52 n.º 3 b) (vigor 2024-01-01). Ordinary share of the available margin: 20 %. -/
def margemOrdinaria : Rate := 20000

/-- Source: Lei 12/2022 [corpo] art. 103 n.º 2 (vigor 1900-01-01). In 2022, 40 % only for the national financing of
co-financed projects (non-eligible investment component). -/
def margemPct (ano : Nat) (cofinanciadoNaoElegivel : Bool) : Rate :=
  if ano = 2022 && cofinanciadoNaoElegivel then 40000 else margemOrdinaria

/-- Maximum increase in debt (10⁻⁵ cent) given the margin available at the start of the year. -/
def aumentoMaximo (ano : Nat) (cof : Bool) (margemDisponivel : Cents) : Int :=
  scaled margemDisponivel (margemPct ano cof)

theorem margem2022_dobro (m : Cents) : aumentoMaximo 2022 true m = 2 * aumentoMaximo 2022 false m := by
  simp [aumentoMaximo, margemPct, margemOrdinaria, scaled]; omega

/-! ## Art. 113 — subsequent social unemployment benefit -/

/-- Source: DL 220/2006 [corpo] art. 24 n.º 2 (vigor 2026-08-14). Monthly income per adult equivalent may not exceed 80 % of the IAS. -/
def referencialBase : Rate := 80000

/-- Source: Lei 12/2022 [corpo] art. 113 n.º 1 (vigor 1900-01-01). Special condition: ≥ 52 at the initial unemployment
and access to the early-pension regime of DL 220/2006 art. 57. -/
def condicaoEspecial (idadeDesempregoInicial : Nat) (acessoArt57 : Bool) : Bool :=
  decide (52 ≤ idadeDesempregoInicial) && acessoArt57

/-- Source: Lei 12/2022 [corpo] art. 113 n.º 1 (vigor 1900-01-01). Referential (milli-percent of the IAS), + 25 % in the special case. -/
def referencial (idade : Nat) (acessoArt57 : Bool) : Int :=
  if condicaoEspecial idade acessoArt57 then referencialBase * 125 / 100 else referencialBase

/-- Source: Lei 12/2022 [corpo] art. 113 n.º 2 (vigor 1900-01-01). Resource condition met (other requirements still apply). -/
def condicaoRecursos (ias rendimentoPorPessoa : Cents) (idade : Nat) (acessoArt57 demaisRequisitos : Bool) : Bool :=
  demaisRequisitos && decide (rendimentoPorPessoa * cem ≤ ias * referencial idade acessoArt57)

theorem referencial_agravado_e_ias (i : Nat) (a : Bool) (h : condicaoEspecial i a = true) :
    referencial i a = cem := by simp [referencial, h, referencialBase, cem]

/-! ## Art. 117 — annulment of social-security credits -/

structure Credito where
  semJustificacao : Bool
  insuficientementeDocumentado : Bool
  semBensPenhoraveis : Bool
  porContribuicoesPrestacoesRendas : Bool
  montante : Cents
  idadeAnos : Nat

/-- Source: Lei 12/2022 [corpo] art. 117 (vigor 1900-01-01). Grounds for annulment: unjustified, poorly documented, no
attachable assets, or (contributions/benefits/rents) ≥ 20 years old, or < 50 € and ≥ 10 years old. -/
def anulavel (c : Credito) : Bool :=
  c.semJustificacao || c.insuficientementeDocumentado || c.semBensPenhoraveis ||
  (c.porContribuicoesPrestacoesRendas &&
    (decide (20 ≤ c.idadeAnos) || (decide (c.montante < 50 * euro) && decide (10 ≤ c.idadeAnos))))

/-- A documented debt of 50 € or more, with assets, between 10 and 19 years old cannot be annulled. -/
theorem lacuna_10_a_19_anos (c : Credito) (h1 : c.semJustificacao = false)
    (h2 : c.insuficientementeDocumentado = false) (h3 : c.semBensPenhoraveis = false)
    (hm : 50 * euro ≤ c.montante) (ha : c.idadeAnos < 20) : anulavel c = false := by
  unfold Cents at *
  simp [anulavel, h1, h2, h3]
  intro _; constructor
  · omega
  · intro h; exact absurd (Int.lt_of_lt_of_le h hm) (Int.lt_irrefl _)

/-! ## Art. 119 — capitalisation and onerosidade -/

/-- Source: Lei 12/2022 [corpo] art. 119 n.º 2 (vigor 1900-01-01). FEFSS investment in the FNRE: at most 50 000 000 €. -/
def investimentoFNREAdmissivel (investimento : Cents) : Bool := decide (investimento ≤ 50000000 * euro)

/-- Source: Lei 12/2022 [corpo] art. 119 n.º 5 (vigor 1900-01-01). 2020 counterparts paid without default interest if paid by 2022-06-30. -/
def semJurosMora (pagamento : Date) : Bool := decide (pagamento ≤ ⟨2022, 6, 30⟩)

/-- Source: Lei 12/2022 [corpo] art. 119 n.º 6 (vigor 1900-01-01). Dispensation of n.º 4 for low-density buildings, at most until 2026-12-31. -/
def dispensaN6 (baixaDensidade ocupadoSemContratoNaEntrada interesseRelevante autorizacao : Bool) (d : Date) : Bool :=
  baixaDensidade && ocupadoSemContratoNaEntrada && interesseRelevante && autorizacao && decide (d ≤ ⟨2026, 12, 31⟩)

/-- Source: Lei 12/2022 [corpo] art. 119 n.º 4 (vigor 1900-01-01). Onerosidade rules apply to IGFSS buildings used by
public entities without a lease, until a lease is signed, unless dispensed under n.º 6. -/
def aplicaOnerosidade (ocupanteEntidadePublica comContrato dispensado : Bool) : Bool :=
  ocupanteEntidadePublica && !comContrato && !dispensado

/-! ## Art. 122 — information deadlines -/

/-- Source: Lei 12/2022 [corpo] art. 122 n.º 2 (vigor 1900-01-01). Social benefits of year `y` sent to the AT by the end of February of `y+1`. -/
def prazoPrestacoes (y : Nat) : Date := passaFim ⟨y + 1, 2, Date.daysInMonth (y + 1) 2⟩

/-- Source: Lei 12/2022 [corpo] art. 122 n.º 3 (vigor 1900-01-01). IRS income data: 60 days after the filing deadline. -/
def prazoRendimentosIRS (prazoEntregaIRS : Date) : Date := passaFim (prazoEntregaIRS.addDays 60)

/-- Source: Lei 12/2022 [corpo] art. 122 n.º 3 (vigor 1900-01-01). Changes: by the end of the second month after the change. -/
def prazoAlteracao (alteracao : Date) : Date :=
  let m := alteracao.m + 2
  let (y, m) := if m > 12 then (alteracao.y + 1, m - 12) else (alteracao.y, m)
  passaFim ⟨y, m, Date.daysInMonth y m⟩

example : prazoPrestacoes 2023 = ⟨2024, 2, 29⟩ := by decide +kernel
example : prazoAlteracao ⟨2022, 11, 15⟩ = ⟨2023, 1, 31⟩ := by decide +kernel

/-- 30 April 2023 is a Sunday, and 1 May a holiday. -/
example : prazoAlteracao ⟨2023, 2, 15⟩ = ⟨2023, 5, 2⟩ := by decide +kernel

/-! ## Art. 124 — Garantia para a Infância -/

/-- Source: Lei 12/2022 [corpo] art. 124 n.º 2 (vigor 1900-01-01). Annual global amount guaranteed: 840 € in 2022, 1 200 € in 2023. -/
def alvoGarantia (ano : Nat) : Option Cents :=
  if ano = 2022 then some (840 * euro) else if ano = 2023 then some (1200 * euro) else none

/-- Source: Lei 12/2022 [corpo] art. 124 n.º 1 (vigor 1900-01-01). Under 18, in a household in extreme poverty. -/
def elegivelGarantia (idade : Nat) (pobrezaExtrema : Bool) : Bool := decide (idade < 18) && pobrezaExtrema

/-- Source: Lei 12/2022 [corpo] art. 124 n.º 2 (vigor 1900-01-01). Annual support complementing the abono up to the target. -/
def complemento (ano idade : Nat) (pobrezaExtrema : Bool) (abonoAnual : Cents) : Cents :=
  if elegivelGarantia idade pobrezaExtrema then
    match alvoGarantia ano with
    | some a => max 0 (a - abonoAnual)
    | none => 0
  else 0

theorem total_atinge_alvo (ano idade : Nat) (p : Bool) (ab a : Cents)
    (he : elegivelGarantia idade p = true) (ha : alvoGarantia ano = some a) :
    a ≤ ab + complemento ano idade p ab := by
  unfold Cents at *
  simp only [complemento, he, ha, if_true]; omega

/-- Source: Lei 12/2022 [corpo] art. 124 n.º 3 (vigor 1900-01-01). Abono target for 2023 (1st and 2nd brackets, under 18): 600 €/year. -/
def alvoAbono2023 (escalao idade : Nat) : Option Cents :=
  if (escalao = 1 || escalao = 2) && idade < 18 then some (600 * euro) else none

theorem complemento_2023_com_abono_alvo (idade : Nat) (h : idade < 18) :
    complemento 2023 idade true (600 * euro) = 600 * euro := by
  have he : elegivelGarantia idade true = true := by simp [elegivelGarantia, h]
  have hc : complemento 2023 idade true (600 * euro) = max 0 (1200 * euro - 600 * euro) := by
    simp [complemento, he, alvoGarantia]
  rw [hc]; rfl

/-- Source: Lei 12/2022 [corpo] art. 124 n.º 4 (vigor 1900-01-01). Regulatory decree within 30 days of entry into force. -/
def prazoRegulamentacao124 : Date := entradaEmVigor.addDays 30

/-! ## Art. 134 — leasing -/

/-- Source: Lei 12/2022 [corpo] art. 134 (vigor 1900-01-01). Leasing instalments authorised up to 32 638 000 €. -/
def encargosLocacaoAutorizados (encargos : Cents) : Bool := decide (encargos ≤ 32638000 * euro)

/-! ## Art. 135 — advances of EU funds -/

inductive GrupoFundos | federFseFc | feaderPescas | famiFsi
  deriving DecidableEq, Repr

/-- Source: Lei 12/2022 [corpo] art. 135 n.º 2 (vigor 1900-01-01). Caps on outstanding advances, by group of funds. -/
def limiteAntecipacao : GrupoFundos → Cents
  | .federFseFc => 3000000000 * euro
  | .feaderPescas => 1200000000 * euro
  | .famiFsi => 35000000 * euro

def soma (a : GrupoFundos → Cents) : Cents := a .federFseFc + a .feaderPescas + a .famiFsi

/-- Source: Lei 12/2022 [corpo] art. 135 n.º 3 (vigor 1900-01-01). n.º 4: amounts include advances not regularised by 2021;
with compensation authorised only the global sum binds. -/
def dentroLimites (novas pendentes2021 : GrupoFundos → Cents) (compensacao : Bool) : Bool :=
  let a := fun g => novas g + pendentes2021 g
  if compensacao then decide (soma a ≤ soma limiteAntecipacao)
  else decide (a .federFseFc ≤ limiteAntecipacao .federFseFc) && decide (a .feaderPescas ≤ limiteAntecipacao .feaderPescas)
    && decide (a .famiFsi ≤ limiteAntecipacao .famiFsi)

theorem limite_global_135 : soma limiteAntecipacao = 4235000000 * euro := by decide

/-- Source: Lei 12/2022 [corpo] art. 135 n.º 1 (vigor 1900-01-01). n.º 5: regularise on EU reimbursement, at the latest by end 2023. -/
def prazoRegularizacao (reembolsoUE : Option Date) : Date :=
  match reembolsoUE with
  | some d => if d ≤ ⟨2023, 12, 31⟩ then d else ⟨2023, 12, 31⟩
  | none => ⟨2023, 12, 31⟩

/-- Source: Lei 12/2022 [corpo] art. 135 n.º 8 (vigor 1900-01-01). IFAP public-storage operations up to 15 000 000 €. -/
def ifapAdmissivel (montante : Cents) : Bool := decide (montante ≤ 15000000 * euro)

/-- Source: Lei 12/2022 [corpo] art. 135 n.º 9 (vigor 1900-01-01). IFAP regularisation: end of the year, or end 2023 if on account of EU funds. -/
def prazoIFAP (anoOperacao : Nat) (porContaFundosEuropeus : Bool) : Date :=
  if porContaFundosEuropeus then ⟨2023, 12, 31⟩ else ⟨anoOperacao, 12, 31⟩

/-! ## Art. 136 — treasury unity -/

inductive Entidade | servicoOuSFA | igfss | excecionadaLei | ensinoSuperior | epnf | outra
  deriving DecidableEq, Repr

/-- Source: Lei 12/2022 [corpo] art. 136 n.º 1 (vigor 1900-01-01). n.º 3 exclusions, n.º 4 extension, n.º 5 dispensation by the Government. -/
def obrigadaUnidade (e : Entidade) (dispensada : Bool) : Bool :=
  !dispensada && match e with
    | .servicoOuSFA | .ensinoSuperior | .epnf => true
    | _ => false

/-- Source: Lei 12/2022 [corpo] art. 136 n.º 8 (vigor 1900-01-01). Sanctions within bounds: extra cativação ≤ 5 % of the
goods-and-services appropriation, retention ≤ one twelfth of the appropriation (staff costs excluded). -/
def sancoesDentroLimites (cativacao dotacaoBensServicos retencao dotacaoSemPessoal : Cents) : Bool :=
  decide (cativacao * cem ≤ dotacaoBensServicos * 5000) && decide (12 * retencao ≤ dotacaoSemPessoal)

/-- Source: Lei 12/2022 [corpo] art. 136 n.º 8 b) (vigor 1900-01-01). Retention from the second month after the breach is verified. -/
def mesInicioRetencao (y m : Nat) : Nat × Nat := if m + 2 > 12 then (y + 1, m + 2 - 12) else (y, m + 2)

/-! ## Art. 137 — guarantees -/

/-- Source: Lei 12/2022 [corpo] art. 137 n.º 1 (vigor 1900-01-01). n.os 2, 3, 9, 10, 11: separate ceilings in addition to n.º 1. -/
structure GarantiasEstado where
  geral : Cents
  exportacao : Cents
  contragarantia : Cents
  hospitalMadeira : Cents
  bad : Cents
  sofid : Cents

/-- Source: Lei 12/2022 [corpo] art. 137 n.º 1 (vigor 1900-01-01). Each State-guarantee ceiling (net annual flows). -/
def garantiasEstadoAdmissiveis (g : GarantiasEstado) : Bool :=
  decide (g.geral ≤ 4000000000 * euro) && decide (g.exportacao ≤ 1500000000 * euro) &&
  decide (g.contragarantia ≤ 500000000 * euro) && decide (g.hospitalMadeira ≤ 158700000 * euro) &&
  decide (g.bad ≤ 400000000 * euro) && decide (g.sofid ≤ 15000000 * euro)

/-- Source: Lei 12/2022 [corpo] art. 137 n.º 4 (vigor 1900-01-01). n.º 5: + 2 000 000 000 € only for InvestEU / non-public / EU-fund cover. -/
def outrasPessoasAdmissivel (geral especialN5 : Cents) : Bool :=
  decide (geral ≤ 1000000000 * euro) && decide (geral + especialN5 ≤ 3000000000 * euro)

/-- Source: Lei 12/2022 [corpo] art. 137 n.º 6 (vigor 1900-01-01). IGFSS guarantees for IPSS: up to 48 500 000 €. -/
def igfssAdmissivel (montante : Cents) : Bool := decide (montante ≤ 48500000 * euro)

/-- Source: Lei 12/2022 [corpo] art. 137 n.º 8 (vigor 1900-01-01). Guarantees per autonomous region ≤ 12 % of its 2020 total debt. -/
def garantiaRegiaoAdmissivel (garantia dividaTotal2020 : Cents) : Bool :=
  decide (garantia * cem ≤ dividaTotal2020 * 12000)

/-- Source: Lei 75-B/2020 [decreto] art. 173 n.º 1 (vigor 1900-01-01). 2021 State-guarantee ceiling (n.º 5: 6 000 000 000 € other persons). -/
def garantias2021 : Cents × Cents := (5000000000 * euro, 6000000000 * euro)

/-- Source: Lei 24-D/2022 [decreto] art. 106 n.º 1 (vigor 1900-01-01). 2023 State-guarantee ceiling (n.º 4: 1 000 000 000 € other persons). -/
def garantias2023 : Cents × Cents := (3500000000 * euro, 1000000000 * euro)

theorem garantias_por_ano :
    garantias2021.1 > 4000000000 * euro ∧ 4000000000 * euro > garantias2023.1 ∧
    garantias2021.2 = 6 * (1000000000 * euro) ∧ garantias2023.2 = 1000000000 * euro := by decide

/-! ## Arts. 138 / 139 — chapter 60 and 70 balances -/

/-- Source: Lei 12/2022 [corpo] art. 138 n.º 1 (vigor 1900-01-01). Chapter 60 balances: payment by 2023-02-15, obligation by 2022-12-31. -/
def saldoCap60Utilizavel (pagamento constituicao : Date) (quantiaConhecida : Bool) : Bool :=
  decide (pagamento ≤ ⟨2023, 2, 15⟩) && decide (constituicao ≤ ⟨2022, 12, 31⟩) && quantiaConhecida

/-- Source: Lei 12/2022 [corpo] art. 138 n.º 2 (vigor 1900-01-01). Special account closed by 2023-02-22. -/
def encerramentoCap60 : Date := ⟨2023, 2, 22⟩

/-- Source: Lei 12/2022 [corpo] art. 139 n.º 1 (vigor 1900-01-01). Chapter 70 balances: payment by 2023-02-14, obligation by 2022-12-31. -/
def saldoCap70Utilizavel (pagamento constituicao : Date) (quantiaConhecida : Bool) : Bool :=
  decide (pagamento ≤ ⟨2023, 2, 14⟩) && decide (constituicao ≤ ⟨2022, 12, 31⟩) && quantiaConhecida

/-- Source: Lei 12/2022 [corpo] art. 139 n.º 2 (vigor 1900-01-01). Special account closed by 2023-02-21. -/
def encerramentoCap70 : Date := ⟨2023, 2, 21⟩

theorem contas_fecham_7_dias_depois :
    Date.addDays ⟨2023, 2, 15⟩ 7 = encerramentoCap60 ∧ Date.addDays ⟨2023, 2, 14⟩ 7 = encerramentoCap70 := by decide

/-! ## Arts. 141–147 — borrowing -/

/-- Source: Lei 12/2022 [corpo] art. 141 n.º 1 (vigor 1900-01-01). n.º 4: net borrowing cap plus legally admitted pre-financing. -/
def limiteEndividamento (antecipacao : Cents) : Cents := 16200000000 * euro + antecipacao

/-- Source: Lei 12/2022 [corpo] art. 147 n.º 4 (vigor 1900-01-01). Extra net borrowing for secondary-market / derivative operations. -/
def limiteGestao147 : Cents := 1000000000 * euro

/-- Source: Lei 12/2022 [corpo] art. 142 n.º 1 (vigor 1900-01-01). IHRU loans ≤ 50 000 000 €; n.º 2: they count within the art. 141 cap. -/
def endividamentoAdmissivel (antecipacao estado ihru gestao147 : Cents) : Bool :=
  decide (ihru ≤ 50000000 * euro) && decide (gestao147 ≤ limiteGestao147) &&
  decide (estado + ihru ≤ limiteEndividamento antecipacao)

/-- Source: Lei 12/2022 [corpo] art. 142 n.º 3 (vigor 1900-01-01). Maximum period of capital use for these loans: 5 years. -/
def prazoUtilizacaoCapitalAnos : Nat := 5

/-- Source: Lei 12/2022 [corpo] art. 143 n.º 1 (vigor 1900-01-01). n.º 2: FRDP amortisations from privatisation receipts excluded. -/
def limiteEmissaoBruta (antecipacao amortizacoes amortFRDPPrivatizacoes outrasReducoes : Cents) : Cents :=
  limiteEndividamento antecipacao + limiteGestao147 + (amortizacoes - amortFRDPPrivatizacoes) + outrasReducoes

/-- Source: Lei 12/2022 [corpo] art. 143 n.º 3 (vigor 1900-01-01). Loans and operations of n.º 1: term at most 50 years. -/
def emissaoAdmissivel (antecipacao amort frdp outras produto : Cents) (prazoAnos : Nat) : Bool :=
  decide (produto ≤ limiteEmissaoBruta antecipacao amort frdp outras) && decide (prazoAnos ≤ 50)

/-- Source: Lei 12/2022 [corpo] art. 144 n.º 1 (vigor 1900-01-01). Uncovered FX exposure ≤ 15 % of direct State debt. -/
def exposicaoCambialAdmissivel (exposicao dividaDireta : Cents) : Bool :=
  decide (exposicao * cem ≤ dividaDireta * 15000)

/-- Source: Lei 12/2022 [corpo] art. 145 (vigor 1900-01-01). Outstanding floating debt at any moment ≤ 25 000 000 000 €. -/
def limiteFlutuante : Cents := 25000000000 * euro

/-- Source: Lei 75-B/2020 [decreto] art. 177 n.º 1 (vigor 1900-01-01). 2021 net borrowing cap. -/
def endividamento2021 : Cents := 19900000000 * euro

/-- Source: Lei 24-D/2022 [decreto] art. 110 n.º 1 (vigor 1900-01-01). 2023 net borrowing cap. -/
def endividamento2023 : Cents := 16000000000 * euro

theorem endividamento_por_ano :
    endividamento2021 - limiteEndividamento 0 = 3700000000 * euro ∧
    limiteEndividamento 0 - endividamento2023 = 200000000 * euro := by decide

/-- Source: Lei 75-B/2020 [decreto] art. 181 (vigor 1900-01-01). 2021 floating-debt ceiling; art. 180 n.º 1: 15 % FX exposure. -/
def flutuante2021 : Cents × Rate := (25000000000 * euro, 15000)

/-- Source: Lei 24-D/2022 [decreto] art. 115 (vigor 1900-01-01). 2023 floating-debt ceiling; art. 114 n.º 1: 15 % FX exposure. -/
def flutuante2023 : Cents × Rate := (25000000000 * euro, 15000)

theorem flutuante_e_cambial_constantes :
    flutuante2021 = (limiteFlutuante, 15000) ∧ flutuante2023 = (limiteFlutuante, 15000) := by decide

/-! ## Art. 149 — World Youth Day contracts -/

/-- Source: Lei 12/2022 [corpo] art. 149 n.º 1 (vigor 1900-01-01). Direct award for JMJ contracts below the CCP art. 474 n.º 3/4 threshold (parameter). -/
def ajusteDiretoJMJ (destinaJMJ : Bool) (valor limiarArt474 : Cents) : Bool := destinaJMJ && decide (valor < limiarArt474)

/-- Source: Lei 12/2022 [corpo] art. 149 n.º 3 (vigor 1900-01-01). Electronic remittance to the TdC within 10 days of conclusion. -/
def remessaTempestiva (celebracao remessa : Date) : Bool :=
  decide (remessa ≤ passaFim (celebracao.addDays 10))

/-- Contract of 30 June 2022: the 10th day, 10 July, is a Sunday. -/
example : [⟨2022, 7, 11⟩, ⟨2022, 7, 12⟩].map (remessaTempestiva ⟨2022, 6, 30⟩) = [true, false] := by
  decide +kernel

/-- Source: Lei 12/2022 [corpo] art. 149 n.º 4 (vigor 1900-01-01). Remittance is a condition of efficacy (incl. payments). -/
def eficaz (remessa : Option Date) (hoje : Date) : Bool :=
  match remessa with
  | some d => decide (d ≤ hoje)
  | none => false

/-- Source: Lei 12/2022 [corpo] art. 149 n.º 5 (vigor 1900-01-01). JMJ 2023 charges excluded from the art. 52 Lei 73/2013 debt. -/
def dividaRelevanteArt52 (divida encargosJMJ2023 : Cents) : Cents := divida - encargosJMJ2023

/-! ## Arts. 152–154 -/

/-- Source: Lei 12/2022 [corpo] art. 152 n.º 1 (vigor 1900-01-01). Access to the DL 64/2021 credit line until end 2022. -/
def acessoLinha (pedido : Date) : Bool := decide (pedido ≤ ⟨2022, 12, 31⟩)

/-- Source: Lei 12/2022 [corpo] art. 152 n.º 3 (vigor 1900-01-01). Capital grace period: 18 months. -/
def carenciaMeses : Nat := 18

/-- Source: Lei 12/2022 [corpo] art. 152 n.º 2 (vigor 1900-01-01). Portaria within 30 days of entry into force. -/
def prazoPortaria152 : Date := entradaEmVigor.addDays 30

/-- Source: Lei 12/2022 [corpo] art. 153 (vigor 1900-01-01). Temporary residence permits issued in 2022: valid 2 years from issue. -/
def validadeAR (emissao : Date) : Option Date :=
  if emissao.y = 2022 then some ⟨emissao.y + 2, emissao.m, emissao.d⟩ else none

/-- Source: Lei 12/2022 [corpo] art. 153 (vigor 1900-01-01). Renewals for successive periods of 3 years. -/
def fimRenovacao (fimAnterior : Date) : Date := ⟨fimAnterior.y + 3, fimAnterior.m, fimAnterior.d⟩

/-- Source: Lei 12/2022 [corpo] art. 154 n.º 1 (vigor 1900-01-01). Global quota for subordinate-work visas suspended in 2022. -/
def contingenteSuspenso (ano : Nat) : Bool := ano == 2022

/-- Source: Lei 12/2022 [corpo] art. 154 n.º 2 (vigor 1900-01-01). Priority principle verified when the offer is not filled
by priority citizens within 15 working days of its presentation. -/
def prioridadeVerificada (preenchidaPorPrioritarios : Bool) (diasUteisDecorridos : Nat) : Bool :=
  !preenchidaPorPrioritarios && decide (15 ≤ diasUteisDecorridos)

/-! ## Art. 163 — firefighters -/

/-- Source: Lei 12/2022 [corpo] art. 163 n.º 2 (vigor 1900-01-01). 2022 reference budget: 29 713 284,60 €. -/
def orcamentoReferencia2022 : Cents := 2971328460

/-- Source: Lei 12/2022 [corpo] art. 163 n.º 3 (vigor 1900-01-01). Per-AHB transfer (10⁻⁵ cent): the formula result clamped
between last year's amount and + 5,43 %. -/
def transferencia2022 (formula anterior : Cents) : Int :=
  max (anterior * cem) (min (formula * cem) (anterior * 105430))

/-- Source: Lei 94/2015 [decreto] art. 4 n.º 6 (vigor 1900-01-01). Ordinary band: at most − 5 % / + 10 % on last year. -/
def transferenciaGeral (formula anterior : Cents) : Int :=
  max (anterior * 95000) (min (formula * cem) (anterior * 110000))

theorem banda2022_dentro_da_geral (f a : Cents) (ha : 0 ≤ a) :
    a * 95000 ≤ transferencia2022 f a ∧ transferencia2022 f a ≤ a * 110000 := by
  unfold Cents at *
  simp only [transferencia2022, cem]; omega

theorem nunca_desce_2022 (f a : Cents) : a * cem ≤ transferencia2022 f a := by
  unfold Cents at *
  simp only [transferencia2022, cem]; omega

/-- Source: Lei 12/2022 [corpo] art. 163 n.º 5 (vigor 1900-01-01). AHB groupings: 125 % of the formula in 2022. -/
def agrupamento2022 (formula : Cents) : Int := scaled formula 125000

/-- Source: Lei 94/2015 [decreto] art. 4 n.º 7 (vigor 1900-01-01). AHB groupings ordinarily: 110 % of the formula. -/
def agrupamentoGeral (formula : Cents) : Int := scaled formula 110000

/-- Source: Lei 12/2022 [corpo] art. 163 n.º 6 (vigor 1900-01-01). Transfer to the FPSB in 2022: 6 % (base as in Lei 94/2015 art. 8). -/
def fpsb2022 (verbaAHB : Cents) : Int := scaled verbaAHB 6000

/-- Source: Lei 94/2015 [decreto] art. 8 (vigor 1900-01-01). Ordinary FPSB transfer: 5 % of the amount transferred to AHB. -/
def fpsbGeral (verbaAHB : Cents) : Int := scaled verbaAHB 5000

theorem reforcos_2022 (f v : Cents) (hf : 0 ≤ f) (hv : 0 ≤ v) :
    agrupamentoGeral f ≤ agrupamento2022 f ∧ fpsbGeral v ≤ fpsb2022 v := by
  unfold Cents at *
  simp only [agrupamentoGeral, agrupamento2022, fpsbGeral, fpsb2022, scaled]; omega

end Law.Acts.Lei_12_2022.P039
