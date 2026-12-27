import Law.Common
import Law.Prazos.Auxiliares

/-!
# Lei 45-A/2024 (Orçamento do Estado para 2025), batch 040: arts. 129 to 175

## Articles formalized
art. 129 (10 % reduction of arrears over 90 days, PAM exemption, retention on failure), 130 (exceeding the art. 52 n.º 1
Lei 73/2013 debt limit for concession payments: purposes, cumulative conditions, end-2025 margin duty, scope extension,
maturity, n.º 8 share purchases), 131 (FFD: 1 405 370 612 € split into four domains, monthly twelfths by day 15,
delegated competences inside the education line, school balance restitution), 132 (8 500 000 € line; exemption from
art. 22 Lei 73/2013), 133 (FEM: 6 000 000 €, access without calamity declaration, listed RCMs), 135 (urgent expenses up to
100 000 €), 137 (Polis companies: end-2025 deadline, Ria de Aveiro to 2030, 6 000 000 € cap, loss of art. 136), 138 (cap
on budgeted property-sale revenue: 36-month mean, contract exception, reduction), 142 (20 % cap on deductions), 143 (debt
regularisation agreements: 25 years, date substitution, minimum early amortisation, recognised-debt branch, 30 % interest
cut within 180 days), 144 (debt margin raised to 40 % / 100 %), 147 (14 500 000 € animal-welfare split), 150 (transfers to
the autonomous regions), 151 (regional borrowing ban, exceptions under the 50 % GDP ceiling, 150 000 000 € consolidation),
152 (75 000 000 € / 50 000 000 € consigned to debt reduction), 153 (up to 10 052 445 €), 162 (50 % of the Madeira hospital
cost), 170 (reference budget; 125 % for AHB groupings), 173 (judicial deposits: 30-day transfer, forfeiture), 175
(citizen shops: 8 500 000 €, ESTAMO opinion exemption).
Triaged: arts. 155, 163, 169, 171 (`organisational`: studies, programmes and reviews the Government must carry out, no
decidable condition).

## Modelling choices and readings
* Money is `Cents`; percentages are applied exactly in units of 10⁻⁵ cent (`scaled`), the statute never says how to
  round. Entry into force: 1 January 2025 (art. 335, read from the DB).
* Art. 129 n.º 3: "valor em falta, apurado pelo diferencial entre o objetivo estabelecido e o montante de pagamentos em
  atraso registados, acrescido do aumento verificado". Read as: the objective reduction (10 % of the September 2024 stock
  plus the PAEL reduction) minus the reduction achieved (never below zero), plus any increase of the stock. This equals
  the plain excess of the end-2025 stock over the target stock (`retencao129_leituras_coincidem`). A reading that adds the
  increase on top of the plain excess double-counts it whenever the stock grew (`retencao129_dupla_contagem`); not
  adopted. The art. 39 Lei 73/2013 limit is an input.
* Art. 130 n.º 6 (see Findings): two readings are modelled.
* Art. 131 n.º 9: "15 dias corridos contados do início do ano seguinte" is computed with `addDays` from 1 January (the
  starting day not counted), giving 16 January; counting 1 January as day one would give 15 January. Stated, not decided.
* Art. 135: "valor, isolado ou cumulativamente" read as: the cumulative value (which includes the expense itself) must
  not exceed 100 000 €.
* Art. 138 n.º 1: the budgeted revenue is annual, so the mean is the sum of the 36 months divided
  by three, compared exactly (3 × budget ≤ sum). The other reading: the mean is monthly, the sum
  divided by 36.
* Art. 142: the base is the transfers under Lei 73/2013 other than the FSM, including the IRS and VAT participations.
* Art. 143 n.º 13: 180 days counted from 1 January 2025 (starting day not counted) end on 30 June 2025.
* Art. 151: n.º 3 (consolidation debt) is modelled as a separate permission, not as an exception to the 50 % ceiling.
* Judgment facts (exceptional situations, opinions, despachos, "condições excecionais") are `Bool` inputs.
* Year-on-year (block-1 comparison) with Lei 82/2023 (OE 2024), read from the DB and defined locally: arts. 59, 63, 66, 74
  and 76 of Lei 82/2023 carry the same figures as arts. 129, 133, 135, 142 and 144 (10 %, 6 000 000 €, 100 000 €, 20 %,
  40 % / 100 %), with the years moved by one; art. 123 → art. 175 raises the citizen-shop ceiling from 6 000 000 € to
  8 500 000 € (`lojas_2025_maior`); art. 63 n.º 4 → art. 133 n.º 4 adds RCM 126-A/2024 and widens "municípios" to
  "autarquias locais" (`fem_alargado_2025`); art. 60 n.º 1 b) → art. 130 n.º 1 b) replaces "pagamento do valor da
  indemnização determinado ... na decisão administrativa de resgate" by "resgate ... que determine a extinção de todas
  as responsabilidades do município" (`resgate_2025_mais_estrito`).
* Art. 131 n.º 2: a 15th that is a Sunday or a holiday passes to the next working day
  (Código Civil, art. 279 e), `passaFim`).
  The other fixed dates of the module are still nominal.

## Notes (not findings)
* Art. 170 n.º 2 reads "34 788 878 00 €" in the DB (missing decimal comma); taken as 34 788 878,00 €.
* Art. 131 n.º 1: the four domain ceilings add up exactly to the 1 405 370 612 € total (`ffd_soma`); art. 147 n.º 1: the
  six lines add up to 14 500 000 € and c) i)+ii) to 4 200 000 € (`animais_soma`).
* Art. 142 widens the art. 39 Lei 73/2013 base by the VAT participation, so its 20 % cap is never smaller
  (`deducao142_ge_39`).
* Art. 143 n.º 10: the two branches ("não era reconhecida até 31-12-2023 e não relevava" / "já reconhecida até
  31-12-2024") leave out only debt unrecognised at end-2024 that nevertheless counted for the limit
  (`ramo143_10_cobertura`).
* Art. 130 n.º 2 and n.º 3 conditions attach to "o contrato de empréstimo mencionado no número anterior" / "nos termos do
  n.º 1"; the n.º 8 share-purchase loan is not subject to them (`n8_sem_condicoes_n2`).
* Art. 144 raises the 20 % of art. 52 n.º 3 b) Lei 73/2013 (read from the DB) to 40 % and 100 %.

## Findings
* Art. 130 n.º 6: «Ao empréstimo previsto no n.º 1 aplica-se o disposto no n.º 3 do artigo 51.º da Lei n.º 73/2013 ...
  podendo o respetivo prazo de vencimento ... ir até 35 anos». In the DB text of art. 51 (vigor 2024-01-01) n.º 3 is not a
  maturity rule: it allows loans "para exclusiva aplicação na liquidação antecipada de outros empréstimos" (and only
  below 2,25 × revenue); maturities are in n.º 7 (20 / 50 / 30 years). The reference is wrong: the
  words on the "prazo de vencimento" point to n.º 7, whose general term (a), 20 years) is the one
  extended to 35 (`n6_leitura_n7`). `n6_literal_impossivel` confirms that n.º 3 is not the rule
  meant: its exclusive purpose excludes that of art. 130 n.º 1. The same cross-reference is in
  Lei 7-A/2016 art. 48 n.º 4 and Lei 82/2023 art. 60 n.º 6. This is a rule of the 2025 budget, which
  no longer has effect.

## Left out
Art. 131 n.os 3, 5, 7, 8 (reporting, reallocation, PO transfers, meetings); art. 133 n.º 3; art. 137 n.os 2 to 8
(succession of rights and contracts); art. 143 n.os 3 to 5, 8, 9, 11 (payment mechanics, disapplied provisions);
art. 147 n.os 2, 3, 5 to 8 (eligible expenses, planning, reporting); art. 150 n.os 3, 4; art. 151 n.º 4; art. 170 n.os 1,
3; art. 173 n.º 1 mechanics beyond the eligibility test; art. 175 n.º 2.
-/

namespace Law.Acts.Lei_45_A_2024.P040

open Law
open Law.Prazos (passaFim)

/-- Number of cents in one euro. -/
def euro : Cents := 100

/-- Scale of `scaled` values: 1 cent = 100000 units. -/
def k : Int := 100000

/-- Source: Lei 45-A/2024 [decreto] art. 335 (vigor 1900-01-01). Entry into force on 1 January 2025. -/
def entradaEmVigor : Date := ⟨2025, 1, 1⟩

/-! ## Art. 129 -/

/-- Data of one local-administration entity for art. 129. -/
structure Entidade129 where
  /-- Arrears over 90 days on the DGAL platform at September 2024. -/
  stockSet2024 : Cents
  /-- Arrears over 90 days at the end of 2025. -/
  stockFim2025 : Cents
  /-- Reduction already required by the PAEL (Lei 43/2012). -/
  reducaoPAEL : Cents
  /-- Municipality bound to a municipal adjustment programme (Lei 53/2014). -/
  vinculadoPAM : Bool

/-- Source: Lei 45-A/2024 [decreto] art. 129 n.º 1 (vigor 1900-01-01). Required reduction by end-2025: 10 % of the
September 2024 stock, on top of the PAEL reduction (in 10⁻⁵ cent). -/
def objetivoReducao129 (e : Entidade129) : Int :=
  scaled e.stockSet2024 10000 + e.reducaoPAEL * k

/-- Target stock at end-2025 (10⁻⁵ cent). -/
def stockAlvo129 (e : Entidade129) : Int := e.stockSet2024 * k - objetivoReducao129 e

/-- Source: Lei 45-A/2024 [decreto] art. 129 n.os 1, 2 (vigor 1900-01-01). The entity complies if exempt (PAM) or if its
end-2025 stock is at most the target stock. -/
def cumpre129 (e : Entidade129) : Bool :=
  e.vinculadoPAM || decide (e.stockFim2025 * k ≤ stockAlvo129 e)

/-- Source: Lei 45-A/2024 [decreto] art. 129 n.º 3 (vigor 1900-01-01). Shortfall as adopted: objective reduction minus
achieved reduction (floored at 0), plus the increase of the stock (10⁻⁵ cent). -/
def valorEmFalta129 (e : Entidade129) : Int :=
  max 0 (objetivoReducao129 e - max 0 (e.stockSet2024 - e.stockFim2025) * k)
    + max 0 (e.stockFim2025 - e.stockSet2024) * k

/-- Plain excess of the end-2025 stock over the target stock. -/
def excesso129 (e : Entidade129) : Int := max 0 (e.stockFim2025 * k - stockAlvo129 e)

/-- Source: Lei 45-A/2024 [decreto] art. 129 n.º 3 (vigor 1900-01-01). Retention on State-budget transfers on failure:
the shortfall, up to the art. 39 Lei 73/2013 limit (input, in cents). -/
def retencao129 (e : Entidade129) (limite39 : Cents) : Int :=
  if cumpre129 e then 0 else min (limite39 * k) (valorEmFalta129 e)

/-- The adopted reading of n.º 3 equals the plain excess over the target (for non-negative stock and PAEL amount). -/
theorem retencao129_leituras_coincidem (e : Entidade129) (h1 : 0 ≤ e.stockSet2024) (h2 : 0 ≤ e.reducaoPAEL) :
    valorEmFalta129 e = excesso129 e := by
  unfold valorEmFalta129 excesso129 stockAlvo129 objetivoReducao129 scaled k
  simp only [Cents] at *
  omega

/-- Reading that adds "o aumento verificado" on top of the plain excess counts the increase twice exactly when the stock
grew. -/
theorem retencao129_dupla_contagem (e : Entidade129) :
    (excesso129 e + max 0 (e.stockFim2025 - e.stockSet2024) * k ≠ excesso129 e) ↔
      e.stockSet2024 < e.stockFim2025 := by
  unfold k
  simp only [Cents] at *
  omega

/-- A non-exempt entity that fails pays a positive retention whenever the art. 39 limit is positive. -/
theorem retencao129_positiva (e : Entidade129) (l : Cents) (hl : 0 < l) (hc : cumpre129 e = false)
    (h1 : 0 ≤ e.stockSet2024) (h2 : 0 ≤ e.reducaoPAEL) : 0 < retencao129 e l := by
  have hx := retencao129_leituras_coincidem e h1 h2
  unfold retencao129
  rw [hc, hx]
  unfold cumpre129 at hc
  simp at hc
  unfold excesso129
  simp only [Bool.false_eq_true, if_false]
  unfold k at *
  simp only [Cents] at *
  omega

/-- Source: Lei 82/2023 [decreto] art. 59 n.º 1 (vigor 1900-01-01). OE 2024 counterpart: the same 10 % (in milli-percent),
measured on the September 2023 stock, by end-2024. -/
def taxaReducao2024 : Rate := 10000

/-- Same rate both years; only the reference dates move by one year. -/
theorem reducao_igual : taxaReducao2024 = (10000 : Rate) := rfl

/-! ## Art. 130 -/

/-- Purpose of a municipal loan. -/
inductive Finalidade where
  /-- Final judicial/arbitral decision on a water, wastewater or waste concession (n.º 1 a)). -/
  | decisaoJudicial
  /-- Rescue of a concession contract (n.º 1 b)). -/
  | resgate
  /-- Purchase of a private partner's stake in a municipal public company (n.º 8). -/
  | aquisicaoParticipacao
  /-- Early repayment of other loans (art. 51 n.º 3 Lei 73/2013). -/
  | liquidacaoAntecipada
  | outra
  deriving DecidableEq, Repr

/-- A loan contracted in 2025 that would exceed the art. 52 n.º 1 Lei 73/2013 limit. -/
structure Emprestimo130 where
  finalidade : Finalidade
  /-- For a rescue: it extinguishes all liabilities of the municipality towards the concessionaire. -/
  extingueResponsabilidades : Bool
  /-- Favourable opinion of the finance minister (n.º 1 b) or n.º 8). -/
  parecerFinancas : Bool
  /-- For n.º 8: the stake is qualified as a financial operation in national accounts. -/
  operacaoFinanceira : Bool
  /-- Present value of total charges (capital and interest). -/
  valorAtualEncargos : Cents
  /-- Payments determined by the decision or by the rescue. -/
  pagamentosDeterminados : Cents
  margemNaContracao : Cents
  margemInicio2025 : Cents
  prazoAnos : Nat
  excecionalFundamentado : Bool

/-- Source: Lei 45-A/2024 [decreto] art. 130 n.º 1 (vigor 1900-01-01). The purpose allows exceeding the limit: a final
judicial/arbitral decision, or a rescue extinguishing all liabilities with the finance minister's opinion. -/
def finalidadeN1 (e : Emprestimo130) : Bool :=
  match e.finalidade with
  | .decisaoJudicial => true
  | .resgate => e.extingueResponsabilidades && e.parecerFinancas
  | _ => false

/-- Source: Lei 45-A/2024 [decreto] art. 130 n.º 2 (vigor 1900-01-01). Cumulative conditions: present value of charges not
above the payments due, and margin at contraction not below the margin at the start of 2025. -/
def condicoesN2 (e : Emprestimo130) : Bool :=
  decide (e.valorAtualEncargos ≤ e.pagamentosDeterminados) && decide (e.margemInicio2025 ≤ e.margemNaContracao)

/-- Source: Lei 45-A/2024 [decreto] art. 130 n.º 8 (vigor 1900-01-01). Share-purchase loan: allowed with the finance
minister's opinion qualifying the stake as a financial operation. -/
def finalidadeN8 (e : Emprestimo130) : Bool :=
  e.finalidade == .aquisicaoParticipacao && e.parecerFinancas && e.operacaoFinanceira

/-- Source: Lei 45-A/2024 [decreto] art. 130 n.os 1, 2, 8 (vigor 1900-01-01). The loan may exceed the debt limit. -/
def podeUltrapassar130 (e : Emprestimo130) : Bool :=
  (finalidadeN1 e && condicoesN2 e) || finalidadeN8 e

/-- The n.º 2 conditions do not bind a n.º 8 loan. -/
theorem n8_sem_condicoes_n2 (e : Emprestimo130) (h : finalidadeN8 e = true) (_ : condicoesN2 e = false) :
    podeUltrapassar130 e = true := by
  simp [podeUltrapassar130, h]

/-- Source: Lei 45-A/2024 [decreto] art. 130 n.os 3, 4 (vigor 1900-01-01). A municipality that used n.º 1 must end 2025
with a margin (excluding the loan) not below the start-of-year margin; failing that is treated as exceeding the art. 52
n.º 1 limit for financial liability. -/
def equiparadoUltrapassagem130 (usouN1 : Bool) (margemFim2025SemEmprestimo margemInicio2025 : Cents) : Bool :=
  usouN1 && decide (margemFim2025SemEmprestimo < margemInicio2025)

/-- Source: Lei 45-A/2024 [decreto] art. 130 n.º 5 (vigor 1900-01-01). Extension to homologated or extrajudicial
agreements with the same scope, for situations constituted before 31 December 2024 and shown in the 2024 accounts. -/
def acordoAbrangido130 (mesmoAmbito : Bool) (constituicao : Date) (refletidoConta2024 : Bool) : Bool :=
  mesmoAmbito && decide (constituicao < ⟨2024, 12, 31⟩) && refletidoConta2024

/-- Source: Lei 45-A/2024 [decreto] art. 130 n.º 7 (vigor 1900-01-01). The 10 % excess-reduction duty of art. 52 n.º 3 a)
Lei 73/2013 still applies, unless the municipality accessed the FAM. -/
def mantemDeverReducao130 (acedeuFAM : Bool) : Bool := !acedeuFAM

/-- Source: Lei 73/2013 [corpo] art. 51 n.º 3 (vigor 2024-01-01). Loans under this paragraph are "para exclusiva aplicação
na liquidação antecipada de outros empréstimos ou acordos de pagamento". -/
def finalidadeArt51n3 (e : Emprestimo130) : Bool := e.finalidade == .liquidacaoAntecipada

/-- Source: Lei 73/2013 [corpo] art. 51 n.º 7 a) (vigor 2024-01-01). General maximum maturity: 20 years. -/
def prazoMaximoGeral51 : Nat := 20

/-- Source: Lei 45-A/2024 [decreto] art. 130 n.º 6 (vigor 1900-01-01). Maturity under the evident reading (art. 51 n.º 7
a)): 20 years, up to 35 years in exceptional, reasoned cases. -/
def prazoValido130 (e : Emprestimo130) : Bool :=
  decide (e.prazoAnos ≤ prazoMaximoGeral51) || (e.excecionalFundamentado && decide (e.prazoAnos ≤ 35))

/-- Finding: n.º 6 cites art. 51 n.º 3, which is not the rule meant: its exclusive purpose and the
one of the n.º 1 loan exclude each other. The maturities are in art. 51 n.º 7 (`n6_leitura_n7`). -/
theorem n6_literal_impossivel (e : Emprestimo130) : ¬ (finalidadeN1 e = true ∧ finalidadeArt51n3 e = true) := by
  cases e with
  | mk f ex p o v pg m mi pr exc =>
    cases f <;> simp [finalidadeN1, finalidadeArt51n3]

/-- Under the n.º 7 a) reading, the extension matters exactly for terms of 21 to 35 years. -/
theorem n6_leitura_n7 (e : Emprestimo130) (h1 : 20 < e.prazoAnos) (h2 : e.prazoAnos ≤ 35) :
    prazoValido130 e = e.excecionalFundamentado := by
  have a : ¬ e.prazoAnos ≤ 20 := by omega
  simp [prazoValido130, prazoMaximoGeral51, a, h2]

/-- Source: Lei 82/2023 [decreto] art. 60 n.º 1 b) (vigor 1900-01-01). OE 2024 counterpart: payment of the compensation
fixed in the administrative rescue decision, with the finance minister's opinion (no extinction requirement). -/
def finalidadeN1_2024 (e : Emprestimo130) : Bool :=
  match e.finalidade with
  | .decisaoJudicial => true
  | .resgate => e.parecerFinancas
  | _ => false

/-- 2025 is stricter: every 2025 purpose qualified in 2024, and a rescue that does not extinguish all liabilities
qualified in 2024 but not in 2025. -/
theorem resgate_2025_mais_estrito (e : Emprestimo130) :
    (finalidadeN1 e = true → finalidadeN1_2024 e = true) ∧
    (e.finalidade = .resgate → e.parecerFinancas = true → e.extingueResponsabilidades = false →
      finalidadeN1_2024 e = true ∧ finalidadeN1 e = false) := by
  cases e with
  | mk f ex p o v pg m mi pr exc =>
    cases f <;> cases ex <;> cases p <;> simp [finalidadeN1, finalidadeN1_2024]

/-! ## Art. 131 -/

/-- Decentralised domains financed by the FFD. -/
inductive DominioFFD where
  | saude | educacao | cultura | acaoSocial
  deriving DecidableEq, Repr

/-- Source: Lei 45-A/2024 [decreto] art. 131 n.º 1 (vigor 1900-01-01). Total FFD envelope: 1 405 370 612 €. -/
def totalFFD : Cents := 1405370612 * euro

/-- Source: Lei 45-A/2024 [decreto] art. 131 n.º 1 a) a d) (vigor 1900-01-01). Ceiling per domain. -/
def tetoDominio : DominioFFD → Cents
  | .saude => 139694808 * euro
  | .educacao => 1170156599 * euro
  | .cultura => 1330833 * euro
  | .acaoSocial => 94188372 * euro

/-- The four domain ceilings add up exactly to the total. -/
theorem ffd_soma :
    tetoDominio .saude + tetoDominio .educacao + tetoDominio .cultura + tetoDominio .acaoSocial = totalFFD := by
  decide

/-- Source: Lei 45-A/2024 [decreto] art. 131 n.º 2 (vigor 1900-01-01). Monthly twelfth transferred by day 15 of the month,
within the annex II ceiling per municipality and domain (input). Returns the transfer deadline. -/
def prazoDuodecimo131 (ano mes : Nat) : Date := passaFim ⟨ano, mes, 15⟩

/-- 15 June 2025 is a Sunday. -/
example : prazoDuodecimo131 2025 6 = ⟨2025, 6, 16⟩ := by decide +kernel

/-- Source: Lei 45-A/2024 [decreto] art. 131 n.º 2 (vigor 1900-01-01). Cumulative transfers after `meses` twelfths stay
within the annex II ceiling: 12 × transferred ≤ meses × ceiling (exact). -/
def duodecimosDentroTeto131 (transferidoAcumulado tetoAnexoII : Cents) (meses : Nat) : Bool :=
  decide (12 * transferidoAcumulado ≤ (meses : Int) * tetoAnexoII)

/-- Source: Lei 45-A/2024 [decreto] art. 131 n.º 4 (vigor 1900-01-01). Reinforcement allowed only to reflect the update
formulas, by joint despacho. -/
def reforcoPermitido131 (soAtualizacaoFormulas despachoConjunto : Bool) : Bool :=
  soAtualizacaoFormulas && despachoConjunto

/-- Source: Lei 45-A/2024 [decreto] art. 131 n.º 6 (vigor 1900-01-01). Delegated-competence transfers (DL 30/2015
contracts) are included in the education line b): both together within its ceiling. -/
def educacaoDentroTeto131 (descentralizada delegada : Cents) : Bool :=
  decide (descentralizada + delegada ≤ tetoDominio .educacao)

/-- Source: Lei 45-A/2024 [decreto] art. 131 n.º 9 (vigor 1900-01-01). Balance a school grouping must return to the
municipality: received minus spent, if positive. -/
def saldoRestituir131 (recebido despesa : Cents) : Cents := max 0 (recebido - despesa)

/-- Source: Lei 45-A/2024 [decreto] art. 131 n.º 9 (vigor 1900-01-01). Deadline: 15 calendar days counted from the start
of the year following the economic year `ano`. -/
def prazoRestituicao131 (ano : Nat) : Date := Date.addDays ⟨ano + 1, 1, 1⟩ 15

example : prazoRestituicao131 2025 = ⟨2026, 1, 16⟩ := by decide

/-! ## Art. 132 -/

/-- Source: Lei 45-A/2024 [decreto] art. 132 n.º 1 (vigor 1900-01-01). Line for arts. 22 n.os 2, 3 and 71 Lei 73/2013:
8 500 000 €. -/
def verbaAuxilios132 : Cents := 8500000 * euro

/-- Source: Lei 45-A/2024 [decreto] art. 132 n.º 2 (vigor 1900-01-01). Art. 22 Lei 73/2013 does not apply to a transfer
under a contract with the Citizen Shops network, or under national/EU-complementary programmes that contribute to EU
fund execution or cohesion, if previously authorised by the finance and sector ministers. -/
def excluidoArt22_132 (lojaCidadao programaNacional contribuiFundosOuCoesao autorizacaoPrevia : Bool) : Bool :=
  autorizacaoPrevia && (lojaCidadao || (programaNacional && contribuiFundosOuCoesao))

/-! ## Art. 133 -/

/-- Source: Lei 45-A/2024 [decreto] art. 133 n.º 1 (vigor 1900-01-01). Expenditure authorisation of art. 13 n.º 1 DL
225/2009: 6 000 000 €. -/
def autorizacaoFEM : Cents := 6000000 * euro

/-- Resolutions of the Council of Ministers named in art. 133 n.º 4. -/
inductive RCM where
  | rcm102_2020 | rcm83_2022 | rcm126A_2024 | outra
  deriving DecidableEq, Repr

/-- An applicant to the FEM. -/
structure Requerente133 where
  municipio : Bool
  /-- Any local authority (municipality or parish). -/
  autarquia : Bool
  calamidadeDeclarada : Bool
  /-- RCM authorising access without a calamity declaration, given exceptional conditions (n.º 2). -/
  rcmExcecional : Bool
  rcm : RCM
  apoioSelecionado : Bool

/-- Source: Lei 45-A/2024 [decreto] art. 133 n.os 2, 4 (vigor 1900-01-01). Access to the FEM: calamity declaration, or RCM
under exceptional conditions, or a local authority covered by RCM 102/2020, 83/2022 or 126-A/2024 for selected
supports. -/
def acessoFEM2025 (r : Requerente133) : Bool :=
  r.calamidadeDeclarada || r.rcmExcecional ||
    (r.autarquia && r.apoioSelecionado && (r.rcm == .rcm102_2020 || r.rcm == .rcm83_2022 || r.rcm == .rcm126A_2024))

/-- Source: Lei 82/2023 [decreto] art. 63 n.os 1, 2, 4 (vigor 1900-01-01). OE 2024 counterpart: same 6 000 000 €; n.º 4
only for municipalities covered by RCM 102/2020 or 83/2022. -/
def acessoFEM2024 (r : Requerente133) : Bool :=
  r.calamidadeDeclarada || r.rcmExcecional ||
    (r.municipio && r.apoioSelecionado && (r.rcm == .rcm102_2020 || r.rcm == .rcm83_2022))

/-- 2025 widens access: a municipality with access in 2024 keeps it, and a parish under RCM 126-A/2024 gains it. -/
theorem fem_alargado_2025 :
    (∀ r : Requerente133, (r.municipio = true → r.autarquia = true) → acessoFEM2024 r = true → acessoFEM2025 r = true) ∧
    acessoFEM2024 ⟨false, true, false, false, .rcm126A_2024, true⟩ = false ∧
    acessoFEM2025 ⟨false, true, false, false, .rcm126A_2024, true⟩ = true := by
  refine ⟨?_, by decide, by decide⟩
  intro r hm
  cases r with
  | mk mu au ca re rc ap =>
    cases mu <;> cases au <;> cases ca <;> cases re <;> cases ap <;> cases rc <;> simp_all [acessoFEM2024, acessoFEM2025]

/-! ## Art. 135 -/

/-- Source: Lei 45-A/2024 [decreto] art. 135 (vigor 1900-01-01). A municipal urgent expense resulting from fires or
natural catastrophes is excluded from art. 9 DL 127/2012 if its cumulative value does not exceed 100 000 €. -/
def excluidaArt9_135 (municipio urgenteInadiavel incendioOuCatastrofe : Bool) (valorCumulado : Cents) : Bool :=
  municipio && urgenteInadiavel && incendioOuCatastrofe && decide (valorCumulado ≤ 100000 * euro)

/-- Source: Lei 82/2023 [decreto] art. 66 (vigor 1900-01-01). OE 2024 counterpart: the same 100 000 € threshold. -/
def limiteUrgentes2024 : Cents := 100000 * euro

/-! ## Art. 137 -/

/-- Source: Lei 45-A/2024 [decreto] art. 137 n.os 1, 11 (vigor 1900-01-01). Deadline for winding up a Polis company:
end-2025, except Polis Litoral Ria de Aveiro, which exists until end-2030. -/
def prazoExtincao137 (riaDeAveiro : Bool) : Date :=
  if riaDeAveiro then ⟨2030, 12, 31⟩ else ⟨2025, 12, 31⟩

/-- Source: Lei 45-A/2024 [decreto] art. 137 n.º 9 (vigor 1900-01-01). Allocation of the share-capital balance by the
environment minister, with finance authorisation, up to 6 000 000 €. -/
def alocacaoPermitida137 (montante : Cents) (autorizacaoFinancas : Bool) : Bool :=
  autorizacaoFinancas && decide (montante ≤ 6000000 * euro)

/-- Source: Lei 45-A/2024 [decreto] art. 137 n.º 10 (vigor 1900-01-01). Art. 136 stops applying to Polis companies not
wound up by the n.º 1 deadline, unless exceptional, reasoned and authorised by the finance minister. -/
def art136Aplicavel137 (extincao : Option Date) (hoje : Date) (excecionalAutorizado : Bool) : Bool :=
  let prazo := prazoExtincao137 false
  match extincao with
  | some d => decide (d ≤ prazo) || decide (hoje ≤ prazo) || excecionalAutorizado
  | none => decide (hoje ≤ prazo) || excecionalAutorizado

/-! ## Art. 138 -/

/-- Source: Lei 45-A/2024 [decreto] art. 138 n.os 1, 2 (vigor 1900-01-01). Budgeted 2026 revenue
from property sales may not exceed the annual mean of the receipts of the 36 months before the
month of preparation (`receitas36` = their sum), unless a sale contract has already been
concluded. -/
def orcamentoValido138 (orcamentado receitas36 : Cents) (contratoCelebrado : Bool) : Bool :=
  contratoCelebrado || decide (3 * orcamentado ≤ receitas36)

/-- With sales of 100 000 € in each of the 36 months, up to 1 200 000 € may be budgeted. -/
example : [1200000 * euro, 1200000 * euro + 1].map
    (orcamentoValido138 · (36 * (100000 * euro)) false) = [true, false] := by
  decide

/-- Source: Lei 45-A/2024 [decreto] art. 138 n.º 3 (vigor 1900-01-01). If the contract is not carried out in the year, the
budgeted revenue (and the linked expense) are reduced by the unrealised amount. -/
def receitaCorrigida138 (orcamentado realizado : Cents) : Cents :=
  orcamentado - max 0 (orcamentado - realizado)

/-- After the n.º 3 correction the budget never exceeds what was realised. -/
theorem corrigida138_le (o r : Cents) : receitaCorrigida138 o r ≤ r := by
  unfold receitaCorrigida138; simp only [Cents] at *; omega

/-! ## Art. 142 -/

/-- Source: Lei 45-A/2024 [decreto] art. 142 (vigor 1900-01-01). Art. 39 Lei 73/2013 deductions may reach 20 % of the
transfers under that law other than the FSM, including the IRS and VAT participations (10⁻⁵ cent). -/
def limiteDeducao142 (transferenciasSemFSM participacaoIRS participacaoIVA : Cents) : Int :=
  scaled (transferenciasSemFSM + participacaoIRS + participacaoIVA) 20000

/-- Source: Lei 73/2013 [corpo] art. 39 (vigor 1900-01-01). Base rule: 20 % of the transfers, including the variable IRS
participation, except the FSM (no VAT participation mentioned). -/
def limiteDeducao39 (transferenciasSemFSM participacaoIRS : Cents) : Int :=
  scaled (transferenciasSemFSM + participacaoIRS) 20000

/-- Art. 142 widens the art. 39 base by the VAT participation: its cap is never smaller. -/
theorem deducao142_ge_39 (t i v : Cents) (hv : 0 ≤ v) : limiteDeducao39 t i ≤ limiteDeducao142 t i v := by
  unfold limiteDeducao39 limiteDeducao142 scaled; simp only [Cents] at *; omega

/-- Source: Lei 82/2023 [decreto] art. 74 (vigor 1900-01-01). OE 2024 counterpart: the same 20 % on the same base. -/
def taxaDeducao2024 : Rate := 20000

/-! ## Art. 143 -/

/-- Source: Lei 45-A/2024 [decreto] art. 143 n.º 1 (vigor 1900-01-01). Payment period of a regularisation agreement: at
most 25 years (300 months). -/
def periodoValido143 (meses : Nat) : Bool := decide (meses ≤ 25 * 12)

/-- Source: Lei 45-A/2024 [decreto] art. 143 n.º 2 (vigor 1900-01-01). References to 31 December 2018 in the DL 5/2019
annex are read as 31 December 2024. -/
def dataReferencia143 (d : Date) : Date :=
  if d = ⟨2018, 12, 31⟩ then ⟨2024, 12, 31⟩ else d

/-- Source: Lei 45-A/2024 [decreto] art. 143 n.os 6, 7 (vigor 1900-01-01). Early amortisation only on an instalment date
and for at least one instalment. -/
def amortizacaoValida143 (emDataPrestacao : Bool) (amortizacao prestacao : Cents) : Bool :=
  emDataPrestacao && decide (prestacao ≤ amortizacao)

/-- Source: Lei 45-A/2024 [decreto] art. 143 n.º 10 (vigor 1900-01-01). Exceeding (or worsening) the art. 52 n.º 1 limit
may be authorised by despacho when the agreement recognises debt not recognised by 31-12-2023 and not counting for the
limit, or debt already recognised by 31-12-2024. `reconhecimento` = date of accounting recognition, if any. -/
def ultrapassagemAutorizavel143 (reconhecimento : Option Date) (relevavaLimite despacho : Bool) : Bool :=
  let novo := match reconhecimento with
    | some d => decide (⟨2023, 12, 31⟩ < d)
    | none => true
  let antigo := match reconhecimento with
    | some d => decide (d ≤ ⟨2024, 12, 31⟩)
    | none => false
  despacho && ((novo && !relevavaLimite) || antigo)

/-- With a despacho, the only debt left out is debt unrecognised at end-2024 that nevertheless counted for the limit. -/
theorem ramo143_10_cobertura (r : Option Date) (rel : Bool) :
    ultrapassagemAutorizavel143 r rel true = false ↔
      rel = true ∧ (r = none ∨ ∃ d, r = some d ∧ 20241231 < d.key) := by
  cases r with
  | none => cases rel <;> simp [ultrapassagemAutorizavel143]
  | some d =>
    have e1 : ((⟨2023, 12, 31⟩ : Date) < d) = (20231231 < d.key) := rfl
    have e2 : (d ≤ (⟨2024, 12, 31⟩ : Date)) = (d.key ≤ 20241231) := rfl
    cases rel <;> simp only [ultrapassagemAutorizavel143, e1, e2] <;> simp
    all_goals omega

/-- Source: Lei 45-A/2024 [decreto] art. 143 n.º 13 (vigor 1900-01-01). Last day to conclude an agreement with the 30 %
interest reduction: 180 days from entry into force. -/
def prazoReducaoJuros143 : Date := Date.addDays entradaEmVigor 180

example : prazoReducaoJuros143 = ⟨2025, 6, 30⟩ := by decide +kernel

/-- Source: Lei 45-A/2024 [decreto] art. 143 n.º 13 (vigor 1900-01-01). Reduction of 30 % of the interest due at
31-12-2024, for agreements concluded within the deadline (10⁻⁵ cent). -/
def reducaoJuros143 (jurosVencidos2024 : Cents) (celebracao : Date) : Int :=
  if celebracao ≤ prazoReducaoJuros143 then scaled jurosVencidos2024 30000 else 0

/-! ## Art. 144 -/

/-- Source: Lei 73/2013 [corpo] art. 52 n.º 3 b) (vigor 2024-01-01). Base: a compliant municipality may increase its debt
by 20 % of the margin available at the start of the year (milli-percent). -/
def margemBase52 : Rate := 20000

/-- Source: Lei 45-A/2024 [decreto] art. 144 n.os 1, 2 (vigor 1900-01-01). During 2025 the share of the margin is 40 %,
and 100 % for national financing of the non-eligible investment of co-financed projects. -/
def margem144 (ano : Nat) (cofinanciadoNaoElegivel : Bool) : Rate :=
  if ano = 2025 then (if cofinanciadoNaoElegivel then 100000 else 40000) else margemBase52

/-- Source: Lei 45-A/2024 [decreto] art. 144 (vigor 1900-01-01). Debt increase allowed in the year (10⁻⁵ cent). -/
def aumentoPermitido144 (ano : Nat) (cofin : Bool) (margemDisponivelInicio : Cents) : Int :=
  scaled margemDisponivelInicio (margem144 ano cofin)

/-- The 2025 rule never allows less than the base rule (for a non-negative margin). -/
theorem margem144_ge_base (c : Bool) (m : Cents) (hm : 0 ≤ m) :
    scaled m margemBase52 ≤ aumentoPermitido144 2025 c m := by
  unfold aumentoPermitido144 margem144 margemBase52 scaled
  simp only [Cents, Rate] at *
  cases c
  · show m * 20000 ≤ m * 40000
    unfold Cents at *
    omega
  · show m * 20000 ≤ m * 100000
    unfold Cents at *
    omega

/-- Source: Lei 82/2023 [decreto] art. 76 (vigor 1900-01-01). OE 2024 counterpart: the same 40 % / 100 %, introduced by
"Excecionalmente" instead of "Durante o ano de 2025". -/
def margem2024 (cofin : Bool) : Rate := if cofin then 100000 else 40000

theorem margem_igual (c : Bool) : margem2024 c = margem144 2025 c := by cases c <;> rfl

/-! ## Art. 147 -/

/-- Source: Lei 45-A/2024 [decreto] art. 147 n.º 1 (vigor 1900-01-01). Total transfer: 14 500 000 €. -/
def totalAnimais147 : Cents := 14500000 * euro

/-- Lines of art. 147 n.º 1 (c) split into its two sub-lines). -/
inductive Linha147 where
  | a | b | ci | cii | d | e | f
  deriving DecidableEq, Repr

/-- Source: Lei 45-A/2024 [decreto] art. 147 n.º 1 a) a f) (vigor 1900-01-01). Amount per line. -/
def verba147 : Linha147 → Cents
  | .a => 7000000 * euro
  | .b => 1000000 * euro
  | .ci => 4000000 * euro
  | .cii => 200000 * euro
  | .d => 100000 * euro
  | .e => 1200000 * euro
  | .f => 1000000 * euro

/-- The lines add up to the total, and c) i) + ii) to the 4 200 000 € of c). -/
theorem animais_soma :
    verba147 .a + verba147 .b + (verba147 .ci + verba147 .cii) + verba147 .d + verba147 .e + verba147 .f
      = totalAnimais147 ∧ verba147 .ci + verba147 .cii = 4200000 * euro := by decide

/-- Source: Lei 45-A/2024 [decreto] art. 147 n.º 4 (vigor 1900-01-01). The new stray-animal census, begun in 2025, is
presented to Parliament in the first half of 2026. -/
def prazoCenso147 : Date := ⟨2026, 6, 30⟩

/-! ## Art. 150 -/

inductive Regiao where
  | acores | madeira
  deriving DecidableEq, Repr

/-- Source: Lei 45-A/2024 [decreto] art. 150 n.º 1 (vigor 1900-01-01). Transfers under art. 48 of the regional finance
law. -/
def transferenciaArt48 : Regiao → Cents
  | .acores => 205985038 * euro
  | .madeira => 199826396 * euro

/-- Source: Lei 45-A/2024 [decreto] art. 150 n.º 2 (vigor 1900-01-01). Transfers under art. 49 of the regional finance
law. -/
def transferenciaArt49 : Regiao → Cents
  | .acores => 113291771 * euro
  | .madeira => 79930558 * euro

/-! ## Art. 151 -/

/-- Categories of regional borrowing. -/
inductive TipoDivida151 where
  /-- n.º 2 a): EU-co-financed projects. -/
  | fundosEuropeus
  /-- n.º 2 b): repayable grants / financial instruments (DL 159/2014, DL 20-A/2023). -/
  | instrumentosFinanceiros
  /-- n.º 2 c): housing under DL 37/2018, investment by 25 April 2025. -/
  | habitacao
  | outra
  deriving DecidableEq, Repr

/-- Source: Lei 45-A/2024 [decreto] art. 151 n.os 1, 2 (vigor 1900-01-01). A new regional loan is allowed if it does not
raise net debt, or if it is in an n.º 2 category (housing: investment by 25 April 2025) and total debt, excluding the
2020/2021 COVID loans, does not exceed 50 % of regional GDP. -/
def emprestimoPermitido151 (aumentaEndividamentoLiquido : Bool) (t : TipoDivida151) (dataInvestimento : Date)
    (dividaTotalSemCovid pib : Cents) : Bool :=
  !aumentaEndividamentoLiquido ||
    (decide (100 * dividaTotalSemCovid ≤ 50 * pib) &&
      match t with
      | .fundosEuropeus | .instrumentosFinanceiros => true
      | .habitacao => decide (dataInvestimento ≤ ⟨2025, 4, 25⟩)
      | .outra => false)

/-- The 50 % ceiling is a cliff: at exactly 50 % of GDP the exceptions apply, one cent above they all vanish. -/
theorem teto151_degrau (d : Date) (p : Cents) :
    emprestimoPermitido151 true .fundosEuropeus d p (2 * p) = true ∧
    emprestimoPermitido151 true .fundosEuropeus d (p + 1) (2 * p) = false := by
  unfold Cents at *
  constructor <;> simp [emprestimoPermitido151]
  · show (100 : Int) * p ≤ 50 * (2 * p)
    omega
  · show (50 : Int) * (2 * p) < 100 * (p + 1)
    omega

/-- Source: Lei 45-A/2024 [decreto] art. 151 n.º 3 (vigor 1900-01-01). Funded debt for consolidation and arrears, up to
150 000 000 € per region, with the finance minister's authorisation. -/
def consolidacaoPermitida151 (acumulado : Cents) (autorizacao : Bool) : Bool :=
  autorizacao && decide (acumulado ≤ 150000000 * euro)

/-! ## Art. 152 -/

/-- Source: Lei 45-A/2024 [decreto] art. 152 n.º 1 (vigor 1900-01-01). Extraordinary 2025 transfer for debt reduction. -/
def transferenciaExtraordinaria152 : Regiao → Cents
  | .acores => 75000000 * euro
  | .madeira => 50000000 * euro

/-- Source: Lei 45-A/2024 [decreto] art. 152 n.º 2 (vigor 1900-01-01). The transfer is consigned to reducing total debt;
any other use is not allowed. -/
def usoPermitido152 (reducaoDividaTotal : Bool) : Bool := reducaoDividaTotal

/-! ## Art. 153 -/

/-- Source: Lei 45-A/2024 [decreto] art. 153 n.º 1 (vigor 1900-01-01). Contribution to the Azores for inter-island
public-service transport: up to 10 052 445 €. -/
def comparticipacaoValida153 (montante : Cents) : Bool := decide (montante ≤ 10052445 * euro)

/-! ## Art. 162 -/

/-- Source: Lei 45-A/2024 [decreto] art. 162 n.os 1, 2 (vigor 1900-01-01). State support: 50 % of the construction,
supervision and equipment value of the 2018 application, updated for inflation (10⁻⁵ cent). -/
def apoioHospital162 (valorCandidatura2018 atualizacaoInflacao : Cents) : Int :=
  scaled (valorCandidatura2018 + atualizacaoInflacao) 50000

/-! ## Art. 170 -/

/-- Source: Lei 45-A/2024 [decreto] art. 170 n.º 2 (vigor 1900-01-01). Reference budget of art. 4 n.º 2 Lei 94/2015:
34 788 878,00 € (DB text "34 788 878 00 €"). -/
def orcamentoReferencia170 : Cents := 34788878 * euro

/-- Source: Lei 45-A/2024 [decreto] art. 170 n.º 4 (vigor 1900-01-01). Funding of AHB groupings: 125 % of the result of
the art. 4 n.º 2 Lei 94/2015 formula (input) (10⁻⁵ cent). -/
def financiamentoAgrupamento170 (valorFormula : Cents) : Int := scaled valorFormula 125000

/-! ## Art. 173 -/

/-- Source: Lei 45-A/2024 [decreto] art. 173 n.º 1 (vigor 1900-01-01). A compulsory deposit at CGD on 1 January 2004 not
yet transferred to IGFEJ is transferred immediately. -/
def transferenciaImediata173 (existiaEm2004 jaTransferido : Bool) : Bool := existiaEm2004 && !jaTransferido

/-- Source: Lei 45-A/2024 [decreto] art. 173 n.º 2 (vigor 1900-01-01). Deadline for CGD after a notification by IGFEJ or a
court: 30 days. -/
def prazoTransferencia173 (notificacao : Date) : Date := Date.addDays notificacao 30

/-- Source: Lei 45-A/2024 [decreto] art. 173 n.º 3 (vigor 1900-01-01). Amounts deposited for judicial proceedings
eliminated after the legal conservation periods are forfeited to IGFEJ. -/
def perdidoFavorIGFEJ173 (processoEliminado prazoConservacaoDecorrido : Bool) : Bool :=
  processoEliminado && prazoConservacaoDecorrido

/-! ## Art. 175 -/

/-- Source: Lei 45-A/2024 [decreto] art. 175 n.º 1 (vigor 1900-01-01). Annual ceiling of reimbursements to municipalities
managing citizen shops: 8 500 000 €. -/
def tetoLojas2025 : Cents := 8500000 * euro

/-- Source: Lei 82/2023 [decreto] art. 123 n.º 1 (vigor 1900-01-01). OE 2024 counterpart: 6 000 000 €. -/
def tetoLojas2024 : Cents := 6000000 * euro

/-- The 2025 ceiling is 2 500 000 € higher. -/
theorem lojas_2025_maior : tetoLojas2025 - tetoLojas2024 = 2500000 * euro := by decide

/-- Source: Lei 45-A/2024 [decreto] art. 175 n.º 3 (vigor 1900-01-01). Protocols whose reimbursed expenses include no
price component for the use of space are not subject to the ESTAMO opinion. -/
def sujeitoParecerESTAMO175 (incluiComponenteEspaco : Bool) : Bool := incluiComponenteEspaco

end Law.Acts.Lei_45_A_2024.P040
