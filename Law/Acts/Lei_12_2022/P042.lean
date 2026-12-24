import Law.Common
import Law.Prazos.Auxiliares

/-!
# Lei 12/2022 (Orçamento do Estado para 2022), batch 042: arts. 328, 330, 337

## Articles formalized
* art. 328 (transitional rule for the complemento garantia para a infância: first payment in the 1.º trimestre of 2023,
  based on the 2022 abono and the CIRS art. 78.º-A deduction on 2021 income liquidated in 2022; Segurança Social sends
  the data to the AT by 2022-12-31; the reference value is reached within two years).
* art. 330 (effective dates of tax amendments: CFI / EBF art. 36.º-A from 2022-01-01; list I CIVA additions from
  2022-07-01; verba 2.37 ceases on 2025-06-30; CPPT art. 227.º / CPC art. 738.º 12 months after publication;
  DL 198/2012 art. 3.º from 2023-01-01).
* art. 337 (effects of DL 137/2014 art. 86 postponed to 2023-01-01).

Triaged: none.

## Modelling choices and readings
* Art. 328 n.º 1 is checked against the general schedule of art. 327 (same act, read in the DB): data sent by the end
  of the year in which the abono is paid (n.º 2), payment in the 1.º trimestre of the year after the IRS liquidation
  (n.º 4), the liquidation being the one made in the year the abono was paid (n.º 1/3). For abono year 2022 the
  transitional dates coincide with the general rule (`art328_coincide_art327`); art. 328 n.º 1 therefore adds only
  the explicit first year. The ends of these periods pass from a Sunday or holiday to the next
  working day (Código Civil, art. 279 e), `passaFim`).
* Art. 328 n.º 2: "alcançado no prazo de dois anos" gives no intermediate schedule and no start date; the start is a
  parameter and the rule is only that the full reference value (CIRS art. 78.º-A maximum, a parameter) is due from
  start + 2 years. Nothing is said about the interim amounts: they are an input bounded by the reference.
* Art. 330 n.º 4: "12 meses após a publicação" with publication on 2022-06-27 (DRE header) is read as the same
  calendar day twelve months later, 2023-06-27, inclusive.
* Art. 330 n.º 3: "cessa a sua vigência em 30 de junho de 2025" is read as 2025-06-30 being the last day of effect.
* Art. 337: DL 137/2014 art. 86 (read in the DB) says its art. 13 n.º 2 "produz efeitos a partir de 1 de janeiro de
  2016"; "é prorrogada até ao dia 1 de janeiro de 2023" is read as the new start date, inclusive.

## Notes (not findings)
* Art. 330 n.º 1 is retroactive (2022-01-01 precedes the 2022-06-27 publication) — `n1_retroativo`; it concerns tax
  benefits (CFI, EBF), not new burdens, so no conflict is claimed.
* The content of the amendments themselves (CFI, EBF, CIVA list I, CPPT, CPC, DL 198/2012) is not modelled here.

## Findings
None.

## Left out
None.
-/

namespace Law.Acts.Lei_12_2022.P042

open Law
open Law.Prazos (passaFim)

/-! ## Art. 327 general schedule (context for art. 328) -/

/-- Source: Lei 12/2022 [corpo] art. 327 n.º 2 (vigor 1900-01-01). Deadline for Segurança Social to send the data to
the AT: end of the year in which the abono is paid. -/
def prazoTransmissaoGeral (anoAbono : Nat) : Date := passaFim ⟨anoAbono, 12, 31⟩

/-- 31 December 2023 is a Sunday. -/
example : prazoTransmissaoGeral 2023 = ⟨2024, 1, 2⟩ := by decide +kernel

/-- Source: Lei 12/2022 [corpo] art. 327 n.º 4 (vigor 1900-01-01). The transfer is made in the 1.º trimestre of the
year after the IRS liquidation (which, by n.º 1/3, is the liquidation made in the year the abono was paid). -/
def janelaPagamentoGeral (anoLiquidacao : Nat) (d : Date) : Bool :=
  decide (Date.mk (anoLiquidacao + 1) 1 1 ≤ d) &&
    decide (d ≤ passaFim (Date.mk (anoLiquidacao + 1) 3 31))

/-- 31 March 2024 is Easter Sunday. -/
example : [⟨2024, 4, 1⟩, ⟨2024, 4, 2⟩].map (janelaPagamentoGeral 2023) = [true, false] := by
  decide +kernel

/-! ## Art. 328 -/

/-- Source: Lei 12/2022 [corpo] art. 328 n.º 1 (vigor 1900-01-01). Year of the abono taken into account for the first
payment: 2022. -/
def anoAbonoInicial : Nat := 2022

/-- Source: Lei 12/2022 [corpo] art. 328 n.º 1 (vigor 1900-01-01). IRS deduction used: on 2021 income, liquidated in
2022. -/
def anoRendimentosInicial : Nat := 2021

/-- Source: Lei 12/2022 [corpo] art. 328 n.º 1 (vigor 1900-01-01). Year of the IRS liquidation used: 2022. -/
def anoLiquidacaoInicial : Nat := 2022

/-- Source: Lei 12/2022 [corpo] art. 328 n.º 1 (vigor 1900-01-01). Segurança Social must send the art. 327 n.º 2 data
to the AT by 31 December 2022. -/
def prazoTransmissaoInicial : Date := passaFim ⟨2022, 12, 31⟩

/-- 31 December 2022 is a Saturday: it does not pass. -/
theorem prazoTransmissaoInicial_eq : prazoTransmissaoInicial = ⟨2022, 12, 31⟩ := by
  decide +kernel

/-- Source: Lei 12/2022 [corpo] art. 328 n.º 1 (vigor 1900-01-01). Transmission on date `d` is timely. -/
def transmissaoTempestiva (d : Date) : Bool := decide (d ≤ prazoTransmissaoInicial)

/-- Source: Lei 12/2022 [corpo] art. 328 n.º 1 (vigor 1900-01-01). The first payment is made in the 1.º trimestre of
2023. -/
def janelaPrimeiroPagamento (d : Date) : Bool :=
  decide (Date.mk 2023 1 1 ≤ d) && decide (d ≤ passaFim (Date.mk 2023 3 31))

/-- Source: Lei 12/2022 [corpo] art. 328 n.º 2 (vigor 1900-01-01). Year from which the full reference value is due,
given the (unstated) start year of the two-year period. -/
def anoReferenciaPlena (anoInicio : Nat) : Nat := anoInicio + 2

/-- Source: Lei 12/2022 [corpo] art. 328 n.º 2 (vigor 1900-01-01). The reference amount actually used in year `ano`
complies: never above the reference value (art. 327 n.º 1 ceiling) and equal to it once the two years have run. -/
def referenciaConforme (anoInicio ano : Nat) (referencia usado : Cents) : Bool :=
  decide (usado ≤ referencia) && (decide (ano < anoReferenciaPlena anoInicio) || decide (usado = referencia))

/-- Art. 328 n.º 1 coincides with the general art. 327 schedule for abono (and liquidation) year 2022: same
transmission deadline, same payment window. -/
theorem art328_coincide_art327 :
    prazoTransmissaoInicial = prazoTransmissaoGeral anoAbonoInicial ∧
    ∀ d, janelaPrimeiroPagamento d = janelaPagamentoGeral anoLiquidacaoInicial d := by
  refine ⟨rfl, fun d => rfl⟩

/-- The deduction year used is the year before the abono year (income of 2021 liquidated in 2022). -/
theorem rendimentos_ano_anterior :
    anoRendimentosInicial + 1 = anoAbonoInicial ∧ anoLiquidacaoInicial = anoAbonoInicial := by decide

/-- The transmission deadline precedes every admissible first-payment date. -/
theorem transmissao_antes_pagamento (d : Date) (h : janelaPrimeiroPagamento d = true) :
    prazoTransmissaoInicial < d := by
  simp [janelaPrimeiroPagamento] at h
  obtain ⟨h1, _⟩ := h
  rw [prazoTransmissaoInicial_eq]
  show (Date.mk 2022 12 31).key < d.key
  have : (Date.mk 2023 1 1).key ≤ d.key := h1
  simp [Date.key] at *
  omega

/-! ## Art. 330 -/

/-- The amendments whose effective dates art. 330 fixes. -/
inductive Alteracao
  | cfi_ebf          -- n.º 1: CFI arts. 1, 2, 7, 25, 43 and EBF art. 36.º-A
  | listaI_civa      -- n.º 2: additions to list I of CIVA (art. 288)
  | cppt_cpc         -- n.º 4: CPPT art. 227.º and CPC art. 738.º
  | dl198_2012       -- n.º 5: DL 198/2012 art. 3.º
  deriving DecidableEq, Repr

/-- Publication date of Lei 12/2022 (DRE header: Diário da República n.º 122/2022, Série I de 2022-06-27). -/
def publicacao : Date := ⟨2022, 6, 27⟩

/-- Source: Lei 12/2022 [corpo] art. 330 n.º 4 (vigor 1900-01-01). "12 meses após a publicação": same calendar day
twelve months later. -/
def dozeMesesAposPublicacao : Date := ⟨publicacao.y + 1, publicacao.m, publicacao.d⟩

/-- Source: Lei 12/2022 [corpo] art. 330 n.º 1, 2, 4, 5 (vigor 1900-01-01). First day of effect of each amendment. -/
def inicioEfeitos : Alteracao → Date
  | .cfi_ebf => ⟨2022, 1, 1⟩
  | .listaI_civa => ⟨2022, 7, 1⟩
  | .cppt_cpc => dozeMesesAposPublicacao
  | .dl198_2012 => ⟨2023, 1, 1⟩

/-- Source: Lei 12/2022 [corpo] art. 330 n.º 1, 2, 4, 5 (vigor 1900-01-01). The amendment produces effects on `d`. -/
def produzEfeitos (a : Alteracao) (d : Date) : Bool := decide (inicioEfeitos a ≤ d)

/-- Source: Lei 12/2022 [corpo] art. 330 n.º 3 (vigor 1900-01-01). Last day of verba 2.37 of list I of CIVA. -/
def fimVerba2_37 : Date := ⟨2025, 6, 30⟩

/-- Source: Lei 12/2022 [corpo] art. 330 n.º 2, 3 (vigor 1900-01-01). Verba 2.37 applies on `d`: from 2022-07-01
(n.º 2, as an addition to list I) up to and including 2025-06-30 (n.º 3). -/
def verba2_37Aplicavel (d : Date) : Bool :=
  produzEfeitos .listaI_civa d && decide (d ≤ fimVerba2_37)

theorem dozeMeses_eq : dozeMesesAposPublicacao = ⟨2023, 6, 27⟩ := rfl

/-- Verba 2.37 applies exactly on 2022-07-01 … 2025-06-30. -/
theorem verba2_37_janela (d : Date) :
    verba2_37Aplicavel d = true ↔ Date.mk 2022 7 1 ≤ d ∧ d ≤ Date.mk 2025 6 30 := by
  simp [verba2_37Aplicavel, produzEfeitos, inicioEfeitos, fimVerba2_37]

/-- Verba 2.37 lasts exactly three years (1095 + 1 leap day = 1096 days, both ends inclusive). -/
theorem verba2_37_duracao :
    (fimVerba2_37.toDays + 1) - (inicioEfeitos .listaI_civa).toDays = 1096 := by decide

/-- n.º 1 is the only retroactive date: it precedes publication; all other starts are after it. -/
theorem n1_retroativo :
    inicioEfeitos .cfi_ebf < publicacao ∧
    publicacao < inicioEfeitos .listaI_civa ∧
    publicacao < inicioEfeitos .cppt_cpc ∧
    publicacao < inicioEfeitos .dl198_2012 := by decide

/-! ## Art. 337 -/

/-- Source: Lei 12/2022 [corpo] art. 337 (vigor 1900-01-01). New start of the effects foreseen in DL 137/2014
art. 86 (art. 13 n.º 2 of that decree-law): 1 January 2023. -/
def inicioEfeitosDL137 : Date := ⟨2023, 1, 1⟩

/-- Source: DL 137/2014 [corpo] art. 86 (vigor 1900-01-01). Original start of effects of art. 13 n.º 2: 2016-01-01. -/
def inicioOriginalDL137 : Date := ⟨2016, 1, 1⟩

/-- Source: Lei 12/2022 [corpo] art. 337 (vigor 1900-01-01). Art. 13 n.º 2 of DL 137/2014 produces effects on `d`. -/
def dl137Art13n2Produz (d : Date) : Bool := decide (inicioEfeitosDL137 ≤ d)

/-- The postponement leaves 2016 … 2022 without effects that art. 86 originally foresaw: on those days the original
date was already reached but the postponed one is not. -/
theorem dl137_adiado (d : Date) (h1 : inicioOriginalDL137 ≤ d) (h2 : d < inicioEfeitosDL137) :
    decide (inicioOriginalDL137 ≤ d) = true ∧ dl137Art13n2Produz d = false := by
  have : ¬ (inicioEfeitosDL137 ≤ d) := by
    intro h; exact absurd (Nat.lt_of_lt_of_le h2 h) (Nat.lt_irrefl _)
  simp [dl137Art13n2Produz, this, h1]

end Law.Acts.Lei_12_2022.P042
