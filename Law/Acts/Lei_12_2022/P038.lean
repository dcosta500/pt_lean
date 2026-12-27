import Law.Common
import Law.Prazos.Auxiliares

/-!
# Lei 12/2022 (Orçamento do Estado para 2022), batch 038: arts. 60 to 101

## Articles formalized
art. 60 (tarefa / avença contracts: binding prior parecer, its two conditions, who issues it, exemptions of n.os 5
and 6, 30-day communication and 2021 ceiling of n.º 7, nullity), 62 (extraordinary price update of cleaning / canteen
contracts: eligibility, "estritamente necessário" cap, 10-day portaria deadline), 63 (extraordinary pension update:
10 € up to 2,5 IAS, regular update incorporated, autonomous withholding on arrears), 64 (suspension of passage to
reserve / pre-retirement: the four admitted cases, 36 years of service and 55 of age), 65 (transfers to the Autonomous
Regions under LFRA arts. 48 and 49), 66 (technical committee deadlines), 67 (regional borrowing ban and its
exceptions: 50 % of regional GDP, 75 000 000 €, 158 700 000 €, 130 000 000 € less reimbursements), 76 (dispensation
from TdC prior review for the Lorenzo / Flores contracts, 30-day remittance), 78 (FEF, FSM, IRS and IVA
participations, parish general grant, DGAL 15-day deadline), 79 (variable IRS participation, monthly twelfths by day
15), 80 (extraordinary FAM loan: eligibility, ceiling = fall in art. 25 transfers, 10 years), 81 (parish presidents:
29 190 499 € plus at most 200 000 €; option by end of first semester), 84 (decentralisation debt refinancing: 20
years, two conditions and the n.º 2 waiver), 85 (available funds: 85 % cap; exclusions of n.os 5 to 7), 86 (10 %
reduction of arrears; retention), 87 (exceeding the debt limit for concession payments / buy-outs: purposes,
conditions, margins, 35 years), 89 (FFD 2022 allocations; school maintenance €/m² and 20 000 € floor), 95 n.º 8
(6 000 000 € Polis allocation), 97 (2023 budgeting of property sales: 36-month average), 98 (debt limit exception for
housing, TdC exemption with 30-day remittance), 101 (20 % deduction ceiling).

Triaged: none.

## Modelling choices and readings
* Money is `Cents`, rates are milli-percent (`Law.Rate`); percentages are kept exact (cross-multiplied); the statute
  never says how to round. Values from outside the text (IAS, regional GDP, the art. 52 n.º 1 Lei 73/2013 limit, IRS
  withholding tables, entry into force of this law) are parameters; judgment facts are `Bool` inputs.
* Art. 63 n.º 3: "o valor da atualização regular anual ... é incorporado" is read as: the regular update counts toward
  the 10 €, so the extraordinary part is `max(0, 10 € − regular)`. N.º 6/7: the withholding rate is a monotone
  parameter table; autonomous withholding never exceeds aggregated withholding (`retencao_autonoma_nao_excede`).
  Compared with Lei 75-B/2020 art. 75 n.º 2 (read in the DB: 1,5 IAS in 2021) the 2022 band is strictly wider
  (`pensoes_2022_alarga_2021`).
* Art. 76 n.º 1: the closing period "entre as referidas datas e 9 de novembro de 2021" is attached to both the
  Lorenzo recovery and the Flores supply actions (from 2019-10-01). Only the Flores reading is grammatically certain.
* Art. 84 n.º 2 waives the PV condition of n.º 1 b) when "a redução do valor atualizado" exceeds the variation of debt
  service. The wording comes from Lei 73/2013 art. 51 n.º 4 (read in the DB, current version), where the waived
  condition is the fall in debt service. Here, when b) fails there is no PV reduction, so the waiver works only if
  debt service falls by more than the PV increase (`n2_exige_servico_divida_descendente`). Coherent, so a note. The
  reference "referidos no n.º 2" in n.º 4 (the PV is in n.º 1 b)) is a harmless slip.
* Art. 85 n.º 2: the one-off revenue is deducted year by year before averaging (same thing as deducting it from the
  average when it is the average of the two one-off amounts).
* Art. 86 n.º 3: "diferencial entre o objetivo estabelecido e o montante de pagamentos em atraso registados, acrescido
  do aumento verificado" is read with the objective as the required reduction: shortfall = required − achieved, where
  an increase counts as negative achievement. A second reading (target level vs registered, plus the increase again)
  counts the increase twice; they differ exactly when arrears grew (`leituras86_diferem_iff`). The PAEL reduction is a
  parameter.
* Art. 87 n.º 6 refers to Lei 73/2013 art. 51 n.º 3; the DB only holds the 2024 version of art. 51, whose n.º 3 sets
  no term, so the ordinary maximum term is a parameter; only the 35-year exceptional ceiling is encoded.
* Art. 87: n.º 2 governs the loan of n.º 1, which n.º 5 extends to agreements; n.º 6 ("Ao empréstimo
  previsto no n.º 1") is read as binding that loan in both cases. The n.º 8 loan (private stake)
  carries neither; its term is left to the general regime of Lei 73/2013 and is not tested. The
  other reading: the n.º 6 term also binds it.
* Arts. 60 n.º 7, 62 n.º 2, 76 n.º 1, 78 n.º 2, 79 n.º 2 (the 15th) and 98 n.º 3: an end on a Sunday
  or a holiday passes to the next working day (Código Civil, art. 279 e), `passaFim`). The 15 days
  of art. 78 n.º 2 are counted as fifteen; the other reading: two weeks (art. 279 d)). For
  art. 60 n.º 7 the other reading: working days, if the communication is taken as an act of the
  contracting procedure (Código do Procedimento Administrativo, art. 87). For the
  remittances to the Tribunal de Contas the other reading also counts the judicial holidays as
  holidays. The 25 April 2024 of arts. 67 n.º 2 c) and 98 n.º 2, a holiday, does not pass: it is
  read as the limit of the investment financed. The other fixed dates fall on working days or on a
  Saturday.
* Art. 89 n.º 4 c): school age is in completed years; a recovered school counts from its recovery.
* Art. 67 n.º 3 sets the conditions of every consolidation debt, whether or not it increases net
  indebtedness: the authorization and the 75 000 000 € ceiling always apply. The other reading:
  n.º 3 is only an exception to n.º 1, and a consolidation without an increase needs no
  authorization.
* Art. 97 n.º 1: the budgeted revenue is annual, so the average is the sum of the 36 months
  divided by three. The other reading: the average is monthly, the sum divided by 36.
* Art. 97 n.º 2 sets no upper bound when a sale contract exists: any amount is then admitted.
* Art. 101 widens Lei 73/2013 art. 39 (read in the DB): the 20 % base also includes the IVA participation
  (`teto101_alarga_art39`). Not a finding (a later budget law may do so).

## Notes (not findings)
* Art. 79 n.º 2: 497 456 189 € is not divisible into twelve whole-cent twelfths (`duodecimo_nao_exato`).
* Art. 79 n.º 1 a) (col. 7) is below the 5 % IRS participation of art. 78 n.º 1 c) (col. 5), as expected.
* Art. 89 n.º 1: the four domains add up exactly to 843 266 046 € (`ffd_soma_exata`).
* Art. 89 n.º 4 c) i) vs iii): a school over 20 years old recovered less than 10 years ago would fall in both unless
  age runs from recovery (the reading taken).
* Art. 85 n.º 7 speaks of "municípios e freguesias" while n.os 5/6 say "autarquias locais": same set.

## Findings
* `escola_dez_anos_sem_escalao`: depends on the reading. The rates of art. 89 n.º 4 c) are for
  «Escolas com menos de 10 anos», «com mais de 10 anos e menos de 20 anos» and «com 20 anos ou
  mais».
  - age counted in completed years: a school that has 10 is in no band for a whole year, and no €/m²
    rate applies to it;
  - age counted to the day: from the day after its tenth anniversary the school has «mais de 10
    anos» and falls in ii). Only the anniversary itself is left without a rate, with no practical
    effect. No defect.
  The 20 000 € minimum of d) applies in both.

## Left out
Art. 60 n.os 3 (LTFP art. 32 authorisation), 5 e) last clause; 62 n.º 3 (competence by value, DL 197/99 art. 18 not
read); 64 n.os 2, 3 (contingent by despacho); 65 n.os 3, 4 (settlements; adjustments by GDP update); 66 n.os 1, 2
(mission, composition); 78 n.os 3, 4, 6 (maps); 81 n.º 4; 85 n.os 1, 3, 4, 8 (what counts as available funds;
procedure); 86 n.º 4; 89 n.os 2, 3, 5 to 11 (transfer procedure); 95 n.os 1 to 7 (succession of the Polis companies);
98 n.º 1.
-/

namespace Law.Acts.Lei_12_2022.P038

open Law
open Law.Prazos (passaFim)

/-- Number of cents in one euro. -/
def euro : Cents := 100

/-! ## Art. 60 -/

/-- Exemptions of n.º 5 a) to f). -/
inductive Isencao60 where
  | issVerificacaoIncapacidades | inmlcfPericias | dgrspSaudeReclusos | iefpFormacao | mneCamoes
  | formacaoContinuaDocentes
  deriving DecidableEq

/-- Kind of contracting body. -/
inductive Orgao60 where
  /-- Central administration under LTFP -/
  | central
  /-- n.º 4: local and regional administration services, higher-education institutions -/
  | localRegionalOuEnsinoSuperior
  /-- n.º 6: autarquias locais and entidades intermunicipais -/
  | autarquiaOuEIM
  deriving DecidableEq

/-- Who issues the binding prior parecer. -/
inductive EmissorParecer where
  | governoAPFinancas
  | orgaosGovernoProprio
  deriving DecidableEq

/-- Source: Lei 12/2022 [corpo] art. 60 n.º 1, n.º 4, n.º 5, n.º 6 (vigor 1900-01-01). Which body must give the
binding prior parecer for a tarefa / avença contract (celebration or renewal) by an LTFP body, or `none` when the
article does not apply (n.º 5 exemptions, n.º 6 autarquias and EIM). -/
def emissorParecer (ambitoLTFP : Bool) (o : Orgao60) (isencao : Option Isencao60) : Option EmissorParecer :=
  if !ambitoLTFP || isencao.isSome then none
  else match o with
    | .central => some .governoAPFinancas
    | .localRegionalOuEnsinoSuperior => some .orgaosGovernoProprio
    | .autarquiaOuEIM => none

/-- Source: Lei 12/2022 [corpo] art. 60 n.º 2 a), b) (vigor 1900-01-01). The parecer depends on non-subordinate work
for which a public-employment bond is inconvenient, and on a declaration of budget cover. -/
def parecerPossivel (naoSubordinado vinculoInconveniente cabimento : Bool) : Bool :=
  naoSubordinado && vinculoInconveniente && cabimento

/-- Source: Lei 12/2022 [corpo] art. 60 n.º 7 (vigor 1900-01-01). For n.º 5 f) contracts: communication to the finance
minister within 30 days of signature (day count from signature), and charges never above global charges paid in 2021. -/
def conforme60n7 (assinatura comunicacao : Date) (encargos encargos2021 : Cents) : Bool :=
  decide (comunicacao ≤ passaFim (assinatura.addDays 30)) && decide (encargos ≤ encargos2021)

/-- Signed on 1 July 2022, the 30th day is a Sunday (31 July). -/
example : [⟨2022, 8, 1⟩, ⟨2022, 8, 2⟩].map (fun d => conforme60n7 ⟨2022, 7, 1⟩ d 0 0) =
    [true, false] := by
  decide +kernel

/-- Source: Lei 12/2022 [corpo] art. 60 n.º 8 (vigor 1900-01-01). Validity of the contract: null when a required
parecer is missing or the n.º 7 rule is broken. -/
def contratoValido (ambitoLTFP : Bool) (o : Orgao60) (isencao : Option Isencao60) (parecerFavoravel : Bool)
    (n7ok : Bool) : Bool :=
  (match emissorParecer ambitoLTFP o isencao with
   | none => true
   | some _ => parecerFavoravel) &&
  (if isencao = some .formacaoContinuaDocentes then n7ok else true)

/-- Autarquias are outside the article whatever the other facts. -/
theorem autarquias_fora (b : Bool) (i : Option Isencao60) : emissorParecer b .autarquiaOuEIM i = none := by
  unfold emissorParecer; cases b <;> cases i <;> rfl

/-! ## Art. 62 -/

/-- Source: Lei 12/2022 [corpo] art. 62 n.º 1 (vigor 1900-01-01). Eligibility for the extraordinary price update:
multi-year cleaning or canteen services contract, concluded before 2021-01-01 or, if later, with the proposal
submitted before 2021-01-01, where the RMMG-indexed labour was proven decisive and DL 109-B/2021 had an impact. -/
def elegivel62 (limpezaOuRefeitorio plurianual : Bool) (celebracao apresentacaoProposta : Date)
    (maoDeObraRMMGDeterminante impactoDL109B : Bool) : Bool :=
  limpezaOuRefeitorio && plurianual &&
    (decide (celebracao < ⟨2021, 1, 1⟩) || decide (apresentacaoProposta < ⟨2021, 1, 1⟩)) &&
    maoDeObraRMMGDeterminante && impactoDL109B

/-- Source: Lei 12/2022 [corpo] art. 62 n.º 1 (vigor 1900-01-01). The update is admitted only up to what is strictly
necessary to restore the value of the services. -/
def atualizacaoAdmitida (elegivel : Bool) (aumento estritamenteNecessario : Cents) : Bool :=
  elegivel && decide (0 ≤ aumento) && decide (aumento ≤ estritamenteNecessario)

/-- Source: Lei 12/2022 [corpo] art. 62 n.º 2 (vigor 1900-01-01). The portaria is due within 10 days of entry into
force of this law (parameter). -/
def prazoPortaria62 (entradaEmVigor : Date) : Date := passaFim (entradaEmVigor.addDays 10)

/-- The 10th day, 10 July 2022, is a Sunday. -/
example : prazoPortaria62 ⟨2022, 6, 30⟩ = ⟨2022, 7, 11⟩ := by decide +kernel

/-! ## Art. 63 -/

/-- Source: Lei 12/2022 [corpo] art. 63 n.º 2, n.º 4 (vigor 1900-01-01). Pensioners covered: covered pension kinds
(SS invalidity / old age / survivors, CGA), global pension amount ≤ 2,5 × IAS. -/
def abrangido63 (pensaoAbrangida : Bool) (montanteGlobal ias : Cents) : Bool :=
  pensaoAbrangida && decide (2 * montanteGlobal ≤ 5 * ias)

/-- Source: Lei 75-B/2020 [decreto] art. 75 n.º 2 (vigor 1900-01-01). The 2021 band: global amount ≤ 1,5 × IAS. -/
def abrangido2021 (pensaoAbrangida : Bool) (montanteGlobal ias : Cents) : Bool :=
  pensaoAbrangida && decide (2 * montanteGlobal ≤ 3 * ias)

/-- Source: Lei 12/2022 [corpo] art. 63 n.º 1, n.º 2, n.º 3 (vigor 1900-01-01). Extraordinary update from 2022-01-01:
10 € per pensioner, the regular January 2022 update included in it. -/
def atualizacaoExtraordinaria (pensaoAbrangida : Bool) (montanteGlobal ias regular : Cents) : Cents :=
  if abrangido63 pensaoAbrangida montanteGlobal ias then max 0 (10 * euro - regular) else 0

/-- Regular plus extraordinary is at least 10 € for every covered pensioner (whatever the regular update). -/
theorem total_pelo_menos_dez (m ias r : Cents) (h : abrangido63 true m ias = true) :
    10 * euro ≤ r + atualizacaoExtraordinaria true m ias r := by
  unfold atualizacaoExtraordinaria; rw [if_pos h]; unfold euro
  ((try simp only [Cents] at *); omega)

/-- Every 2021 beneficiary is covered in 2022; with a positive IAS some 2022 pensioners were not covered in 2021. -/
theorem pensoes_2022_alarga_2021 (ias : Cents) (hias : 0 < ias) :
    (∀ m, abrangido2021 true m ias = true → abrangido63 true m ias = true) ∧
    (∃ m, abrangido63 true m ias = true ∧ abrangido2021 true m ias = false) := by
  refine ⟨fun m h => ?_, ⟨2 * ias, ?_⟩⟩
  · simp [abrangido2021, abrangido63] at *; ((try simp only [Cents] at *); omega)
  · simp [abrangido2021, abrangido63]; ((try simp only [Cents] at *); omega)

/-- Source: Lei 12/2022 [corpo] art. 63 n.º 6, n.º 7 (vigor 1900-01-01). Autonomous withholding on arrears paid in a
month: rate of that month's pension (table `taxa`, parameter), not added to the pension. Result in 10⁻⁵ cent. -/
def retencaoRetroativos (taxa : Cents → Rate) (pensaoMes retroativos : Cents) : Int :=
  scaled retroativos (taxa pensaoMes)

/-- With a non-decreasing withholding table, the autonomous withholding on arrears never exceeds what aggregating
them with the month's pension would give. -/
theorem retencao_autonoma_nao_excede (taxa : Cents → Rate) (mono : ∀ a b, a ≤ b → taxa a ≤ taxa b)
    (p r : Cents) (hr : 0 ≤ r) :
    retencaoRetroativos taxa p r ≤ scaled r (taxa (p + r)) := by
  unfold retencaoRetroativos scaled
  exact Int.mul_le_mul_of_nonneg_left (mono p (p + r) (by ((try simp only [Cents] at *); omega))) hr

/-! ## Art. 64 -/

/-- Facts on a member of the security forces asking to pass to reserve / pre-retirement / availability. -/
structure Agente64 where
  saudeAtestada : Bool
  limiteIdadeOuPermanencia : Bool
  condicoesLegaisReunidas : Bool
  anosServico : Nat
  idade : Nat
  exclusaoPromocaoEstatutaria : Bool
  condicoesReunidasAEntradaEmVigor : Bool

/-- Source: Lei 12/2022 [corpo] art. 64 n.º 1 a), b), c), d) (vigor 1900-01-01). The passage may occur only in the
listed cases: certified health; age / time limits, or the legal conditions met after 36 years of service and 55 of
age; statutory exclusion from promotion; conditions already met at entry into force. -/
def passagemPermitida (a : Agente64) : Bool :=
  a.saudeAtestada || a.limiteIdadeOuPermanencia ||
  (a.condicoesLegaisReunidas && decide (36 ≤ a.anosServico) && decide (55 ≤ a.idade)) ||
  a.exclusaoPromocaoEstatutaria || a.condicoesReunidasAEntradaEmVigor

/-- Meeting the statutory conditions is not enough below 36 years of service, absent the other cases. -/
theorem condicoes_sem_36_anos (a : Agente64) (h : a.anosServico < 36)
    (h1 : a.saudeAtestada = false) (h2 : a.limiteIdadeOuPermanencia = false)
    (h3 : a.exclusaoPromocaoEstatutaria = false) (h4 : a.condicoesReunidasAEntradaEmVigor = false) :
    passagemPermitida a = false := by
  simp [passagemPermitida, h1, h2, h3, h4]; omega

/-! ## Art. 65 -/

inductive Regiao where
  | acores | madeira
  deriving DecidableEq

/-- Source: Lei 12/2022 [corpo] art. 65 n.º 1 a), b) (vigor 1900-01-01). Transfers under LFRA art. 48. -/
def transferenciaArt48 : Regiao → Cents
  | .acores => 181399300 * euro
  | .madeira => 173768704 * euro

/-- Source: Lei 12/2022 [corpo] art. 65 n.º 2 a), b) (vigor 1900-01-01). Transfers under LFRA art. 49. -/
def transferenciaArt49 : Regiao → Cents
  | .acores => 99769615 * euro
  | .madeira => 43442176 * euro

/-- Source: Lei 12/2022 [corpo] art. 65 n.º 3 (vigor 1900-01-01). Total for the region, all settlements due up to the
end of 2022 included. -/
def transferenciaTotal (r : Regiao) : Cents := transferenciaArt48 r + transferenciaArt49 r

/-! ## Art. 66 -/

/-- Source: Lei 12/2022 [corpo] art. 66 n.º 3, n.º 4 (vigor 1900-01-01). The committee is set up by 2022-09-30, gives
a preliminary report by 2022-10-31 and its final report by 2022-12-31. -/
def comissaoCumpre (constituicao relPreliminar relFinal : Date) : Bool :=
  decide (constituicao ≤ ⟨2022, 9, 30⟩) && decide (relPreliminar ≤ ⟨2022, 10, 31⟩) &&
    decide (relFinal ≤ ⟨2022, 12, 31⟩)

/-! ## Art. 67 -/

/-- Kind of new regional borrowing. -/
inductive Divida67 where
  /-- n.º 2 a): EU-funded projects (FEEI or EU budget funds) -/
  | feei
  /-- n.º 2 b): repayable grants / financial instruments of DL 159/2014 art. 7 n.º 1 -/
  | instrumentosFinanceiros
  /-- n.º 2 c): housing under DL 37/2018, investment carried out by 2024-04-25 -/
  | habitacao (conclusaoInvestimento : Date)
  /-- n.º 3: consolidation / arrears regularisation (not factoring, confirming or similar), of the
  amount `valor` -/
  | consolidacao (valor : Cents) (factoringOuSimilar autorizacaoFinancas : Bool)
  /-- n.º 4: Madeira Central Hospital -/
  | hospitalMadeira
  /-- n.º 5: SATA restructuring (Açores), with reimbursements already made by SATA -/
  | sata (reembolsos : Cents)
  | outra
  deriving DecidableEq

/-- Source: Lei 12/2022 [corpo] art. 67 n.º 2 (vigor 1900-01-01). The n.º 2 exceptions require total debt (excluding
the 2020 / 2021 COVID borrowing) not above 50 % of the region's GDP. -/
def margemPIB (dividaTotalSemCovid pib : Cents) : Bool := decide (2 * dividaTotalSemCovid ≤ pib)

/-- Source: Lei 12/2022 [corpo] art. 67 n.º 5 (vigor 1900-01-01). SATA ceiling: 130 000 000 € less reimbursements. -/
def tetoSATA (reembolsos : Cents) : Cents := max 0 (130000000 * euro - reembolsos)

/-- Whether new borrowing with an increase of `montante` in the net debt is admitted for region
`r` in 2022. The consolidation debt of n.º 3 follows its own conditions, with an increase or not.
Source: Lei 12/2022 [corpo] art. 67 n.º 1, n.º 2, n.º 3, n.º 4, n.º 5 (vigor 1900-01-01). -/
def emprestimoAdmitido (r : Regiao) (d : Divida67) (montante dividaTotalSemCovid pib : Cents) : Bool :=
  match d with
  | .consolidacao v f a => !f && a && decide (v ≤ 75000000 * euro)
  | .feei | .instrumentosFinanceiros => decide (montante ≤ 0) || margemPIB dividaTotalSemCovid pib
  | .habitacao t =>
      decide (montante ≤ 0) || (margemPIB dividaTotalSemCovid pib && decide (t ≤ ⟨2024, 4, 25⟩))
  | .hospitalMadeira =>
      decide (montante ≤ 0) || (decide (r = .madeira) && decide (montante ≤ 158700000 * euro))
  | .sata re => decide (montante ≤ 0) || (decide (r = .acores) && decide (montante ≤ tetoSATA re))
  | .outra => decide (montante ≤ 0)

/-- A consolidation without any increase of the net debt still needs the authorization and the
ceiling. -/
example : emprestimoAdmitido .acores (.consolidacao (75000000 * euro) false true) 0 0 0 = true ∧
    emprestimoAdmitido .acores (.consolidacao (75000000 * euro) false false) 0 0 0 = false ∧
    emprestimoAdmitido .acores (.consolidacao (100000000 * euro) false true) 0 0 0 = false := by
  decide

/-- The SATA ceiling shrinks as SATA reimburses the Region, and vanishes at 130 000 000 €. -/
theorem tetoSATA_antitono (a b : Cents) (h : a ≤ b) : tetoSATA b ≤ tetoSATA a := by
  unfold tetoSATA; ((try simp only [Cents] at *); omega)

/-! ## Art. 76 -/

/-- Source: Lei 12/2022 [corpo] art. 76 n.º 1, n.º 2 (vigor 1900-01-01). Dispensation from TdC prior review (any
price): works, goods or services contracts for hurricane Lorenzo recovery or Flores supply between 2019-10-01 and
2021-11-09, and the Açores ship charter by urgent direct award. -/
def dispensaFiscalizacao76 (lorenzoOuFlores fretamentoNavioUrgente : Bool) (data : Date) : Bool :=
  fretamentoNavioUrgente ||
    (lorenzoOuFlores && decide (⟨2019, 10, 1⟩ ≤ data) && decide (data ≤ ⟨2021, 11, 9⟩))

/-- Source: Lei 12/2022 [corpo] art. 76 n.º 1 (vigor 1900-01-01). The exempted contract must still be sent to the TdC
within 30 days (day count from the contract). -/
def remessaTempestiva76 (contrato envio : Date) : Bool :=
  decide (envio ≤ passaFim (contrato.addDays 30))

/-- Contract of 1 July 2022: the 30th day is a Sunday (31 July). -/
example : [⟨2022, 8, 1⟩, ⟨2022, 8, 2⟩].map (remessaTempestiva76 ⟨2022, 7, 1⟩) = [true, false] := by
  decide +kernel

/-! ## Arts. 78 and 79 -/

/-- Source: Lei 12/2022 [corpo] art. 78 n.º 1 a) (vigor 1900-01-01). FEF general grant. -/
def fef : Cents := 2195151209 * euro
/-- Source: Lei 12/2022 [corpo] art. 78 n.º 1 b) (vigor 1900-01-01). FSM specific grant. -/
def fsm : Cents := 204246028 * euro
/-- Source: Lei 12/2022 [corpo] art. 78 n.º 1 c) (vigor 1900-01-01). 5 % IRS participation. -/
def participacaoIRS5 : Cents := 593551742 * euro
/-- Source: Lei 12/2022 [corpo] art. 78 n.º 1 d) (vigor 1900-01-01). 7,5 % IVA participation. -/
def participacaoIVA : Cents := 42158621 * euro
/-- Source: Lei 12/2022 [corpo] art. 78 n.º 5 (vigor 1900-01-01). General grant for the parishes. -/
def subvencaoFreguesias : Cents := 276892717 * euro

/-- Source: Lei 12/2022 [corpo] art. 78 n.º 2 (vigor 1900-01-01). DGAL communicates the elements to each municipality
within 15 days of entry into force. -/
def prazoDGAL78 (entradaEmVigor : Date) : Date := passaFim (entradaEmVigor.addDays 15)

/-- The 15th day, 10 July 2022, is a Sunday. -/
example : prazoDGAL78 ⟨2022, 6, 25⟩ = ⟨2022, 7, 11⟩ := by decide +kernel

/-- Source: Lei 12/2022 [corpo] art. 79 n.º 1 a) (vigor 1900-01-01). Variable IRS participation transferred. -/
def participacaoVariavelIRS : Cents := 497456189 * euro

/-- Source: Lei 12/2022 [corpo] art. 79 n.º 2 (vigor 1900-01-01). Each monthly twelfth is due by day 15 of its
month. -/
def duodecimoTempestivo (mes : Nat) (pagamento : Date) : Bool :=
  decide (pagamento ≤ passaFim ⟨2022, mes, 15⟩)

/-- 15 May 2022 is a Sunday. -/
example : [⟨2022, 5, 16⟩, ⟨2022, 5, 17⟩].map (duodecimoTempestivo 5) = [true, false] := by
  decide +kernel

/-- The variable IRS amount is below the 5 % participation (col. 7 vs col. 5). -/
theorem variavel_abaixo_cinco : participacaoVariavelIRS < participacaoIRS5 := by decide

/-- The amount cannot be split into twelve equal whole-cent twelfths. -/
theorem duodecimo_nao_exato : participacaoVariavelIRS % 12 ≠ 0 := by decide

/-! ## Art. 80 -/

/-- Source: Lei 12/2022 [corpo] art. 80 n.º 1, n.º 2 (vigor 1900-01-01). Extraordinary FAM loan in 2022 for current
expenditure: the municipality met the Lei 73/2013 art. 52 n.º 1 limit on 2021-12-31, its art. 25 transfers fell from
2021, the loan does not exceed the fall, maturity at most 10 years, government despacho. -/
def emprestimoFAM (cumpriaLimite2021 despacho : Bool) (transf2021 transf2022 montante : Cents) (anos : Nat) : Bool :=
  cumpriaLimite2021 && despacho && decide (transf2022 < transf2021) &&
    decide (montante ≤ transf2021 - transf2022) && decide (anos ≤ 10)

/-- No fall in transfers, no loan. -/
theorem fam_sem_reducao (c d : Bool) (t1 t2 m : Cents) (n : Nat) (h : t1 ≤ t2) :
    emprestimoFAM c d t1 t2 m n = false := by
  unfold emprestimoFAM; simp; intros; ((try simp only [Cents] at *); omega)

/-! ## Art. 81 -/

/-- Source: Lei 12/2022 [corpo] art. 81 n.º 1, n.º 2 (vigor 1900-01-01). Amount for parish presidents in permanence:
29 190 499 € plus the amount not transferred in 2020 and 2021, at most 200 000 €. -/
def montantePresidentesJunta (naoTransferido2020_2021 : Cents) : Cents :=
  29190499 * euro + max 0 (min naoTransferido2020_2021 (200000 * euro))

/-- Source: Lei 12/2022 [corpo] art. 81 n.º 3 (vigor 1900-01-01). The option is requested by the end of the first
semester of 2022 (corrections allowed during the year). -/
def opcaoTempestiva (pedido : Date) : Bool := decide (pedido ≤ ⟨2022, 6, 30⟩)

/-! ## Art. 84 -/

/-- Source: Lei 12/2022 [corpo] art. 84 n.º 1, n.º 2 (vigor 1900-01-01). New loan to pay decentralisation debt: term
at most 20 years from start of effects; does not raise total debt; when it repays existing loans / leases, the
present value of its charges is below that of the debt repaid, unless the PV reduction exceeds the variation of debt
service. -/
def emprestimo84 (anos : Nat) (variacaoDividaTotal : Int) (pagaVigentes : Bool) (vaNovo vaAntigo : Cents)
    (variacaoServicoDivida : Int) : Bool :=
  decide (anos ≤ 20) && decide (variacaoDividaTotal ≤ 0) &&
    (!pagaVigentes || decide (vaNovo < vaAntigo) || decide (variacaoServicoDivida < vaAntigo - vaNovo))

/-- Under the n.º 2 waiver (PV condition failing), debt service must actually fall, by more than the PV increase. -/
theorem n2_exige_servico_divida_descendente (n : Nat) (dv : Int) (vn va : Cents) (s : Int)
    (hfalha : va ≤ vn) (h : emprestimo84 n dv true vn va s = true) : s < 0 ∧ s < va - vn := by
  simp [emprestimo84] at h; ((try simp only [Cents] at *); omega)

/-! ## Art. 85 -/

/-- Source: Lei 12/2022 [corpo] art. 85 n.º 2 (vigor 1900-01-01). For entities with arrears on 2021-12-31, forecast own
revenue for the next six months is at most 85 % of the average revenue collected in the homologous periods of the last
two years, net of one-off revenue. -/
def previsaoAdmitida (comAtrasos : Bool) (previsao r1 pontual1 r2 pontual2 : Cents) : Bool :=
  !comAtrasos || decide (2 * 100 * previsao ≤ 85 * ((r1 - pontual1) + (r2 - pontual2)))

/-- Source: Lei 12/2022 [corpo] art. 85 n.º 5, n.º 6, n.º 7 (vigor 1900-01-01). An autarquia is outside Lei 8/2012 and
DL 127/2012 in 2022 if it complied with the debt limits on 2021-12-31 and either was excluded in 2021 or met its
reporting duties; never if its >90-day arrears rose between September 2020 and 2021-12-31. -/
def excluidaLCPA (excluida2021 cumpreLimites cumpreReporte : Bool) (atrasos90Set2020 atrasos90Dez2021 : Cents) :
    Bool :=
  cumpreLimites && (excluida2021 || cumpreReporte) && decide (atrasos90Dez2021 ≤ atrasos90Set2020)

/-! ## Art. 86 -/

/-- Source: Lei 12/2022 [corpo] art. 86 n.º 1, n.º 2 (vigor 1900-01-01). Required reduction by end of 2022: the PAEL
reduction plus 10 % of the >90-day arrears of September 2021, except for municipalities in a municipal adjustment
programme. Result in milli-percent units of cents (×100000). -/
def reducaoExigida (programaAjustamento : Bool) (reducaoPAEL atrasosSet2021 : Cents) : Int :=
  if programaAjustamento then 0 else 100000 * reducaoPAEL + scaled atrasosSet2021 10000

/-- Source: Lei 12/2022 [corpo] art. 86 n.º 3 (vigor 1900-01-01). Amount retained (×100000): required reduction minus
the reduction achieved (an increase counts negatively), capped by the Lei 73/2013 art. 39 limit (20 % of transfers,
read in the DB). -/
def retencao86 (programaAjustamento : Bool) (reducaoPAEL atrasosSet2021 atrasosFim2022 transferencias : Cents) : Int :=
  let falta := reducaoExigida programaAjustamento reducaoPAEL atrasosSet2021 -
    100000 * (atrasosSet2021 - atrasosFim2022)
  min (max 0 falta) (scaled transferencias 20000)

/-- Second reading of n.º 3: (registered − target level) plus the increase over September 2021 (×100000). -/
def falta86Dupla (atrasosSet2021 atrasosFim2022 : Cents) : Int :=
  100000 * atrasosFim2022 - (100000 * atrasosSet2021 - scaled atrasosSet2021 10000) +
    100000 * max 0 (atrasosFim2022 - atrasosSet2021)

/-- The two readings of n.º 3 (no PAEL reduction, before the cap) agree exactly when arrears did not grow. -/
theorem leituras86_diferem_iff (b f : Cents) :
    (reducaoExigida false 0 b - 100000 * (b - f) = falta86Dupla b f) ↔ f ≤ b := by
  simp only [reducaoExigida, falta86Dupla, scaled, if_neg Bool.false_ne_true]
  constructor
  · intro h; ((try simp only [Cents] at *); omega)
  · intro h; have : max 0 (f - b) = 0 := by ((try simp only [Cents] at *); omega)
    rw [this]; omega

/-! ## Art. 87 -/

/-- Purpose of a loan exceeding the art. 52 n.º 1 Lei 73/2013 limit. -/
inductive Finalidade87 where
  /-- n.º 1 a): final judicial / arbitral decision on a water, wastewater or waste concession -/
  | decisaoJudicial
  /-- n.º 1 b): indemnity on buy-out of a concession, with finance-minister parecer -/
  | resgate (parecerFinancas : Bool)
  /-- n.º 5: homologated agreement, legal situation before 2021-12-31 reflected in the 2021 accounts -/
  | acordo (constituidaAntes2022 refletidaConta2021 : Bool)
  /-- n.º 8: purchase of a private stake in a municipal public-service company, qualified as financial operation -/
  | participacaoSocial (qualificadaOperacaoFinanceira : Bool)
  | outra
  deriving DecidableEq

/-- Source: Lei 12/2022 [corpo] art. 87 n.º 1, n.º 5, n.º 8 (vigor 1900-01-01). Purposes that allow exceeding the limit. -/
def finalidadeAdmitida : Finalidade87 → Bool
  | .decisaoJudicial => true
  | .resgate p => p
  | .acordo c r => c && r
  | .participacaoSocial q => q
  | .outra => false

/-- Source: Lei 12/2022 [corpo] art. 87 n.º 2 a), b), n.º 6, n.º 8 (vigor 1900-01-01). Conditions on
the loan of n.º 1 and n.º 5: PV of charges ≤ the payments due; margin at contracting ≥ margin at the
start of 2022; term up to the ordinary maximum (parameter), or 35 years in exceptional reasoned
cases. The n.º 8 loan carries none of them. -/
def emprestimo87 (f : Finalidade87) (vaEncargos pagamentos margemAtual margemInicio2022 : Cents)
    (anos prazoOrdinario : Nat) (excecionalFundamentado : Bool) : Bool :=
  finalidadeAdmitida f &&
    (match f with
     | .participacaoSocial _ => true
     | _ => decide (vaEncargos ≤ pagamentos) && decide (margemInicio2022 ≤ margemAtual) &&
       (decide (anos ≤ prazoOrdinario) || (excecionalFundamentado && decide (anos ≤ 35))))

/-- A 40-year loan passes to buy the private stake, not to comply with a court decision. -/
example : [Finalidade87.participacaoSocial true, .decisaoJudicial].map
    (fun f => emprestimo87 f 0 0 0 0 40 20 true) = [true, false] := by
  decide

/-- Source: Lei 12/2022 [corpo] art. 87 n.º 3, n.º 4 (vigor 1900-01-01). At the end of 2022, excluding the loan, the
margin must not be below that at the start; failure counts as exceeding the art. 52 n.º 1 limit for financial
responsibility. -/
def equiparadoUltrapassagem (margemFim2022SemEmprestimo margemInicio2022 : Cents) : Bool :=
  decide (margemFim2022SemEmprestimo < margemInicio2022)

/-- No term above 35 years is admitted for a loan of n.º 1 or n.º 5. -/
theorem prazo87_n1_max (f : Finalidade87) (a b c d : Cents) (n p : Nat) (e : Bool) (hp : p ≤ 35)
    (hf : ∀ q, f ≠ .participacaoSocial q) (h : emprestimo87 f a b c d n p e = true) : n ≤ 35 := by
  cases f with
  | participacaoSocial q => exact absurd rfl (hf q)
  | _ =>
    simp [emprestimo87] at h
    omega

/-! ## Art. 89 -/

/-- Source: Lei 12/2022 [corpo] art. 89 n.º 1 a), b), c), d) (vigor 1900-01-01). FFD ceilings by domain. -/
def ffdSaude : Cents := 70461473 * euro
def ffdEducacao : Cents := 729564220 * euro
def ffdCultura : Cents := 890942 * euro
def ffdAcaoSocial : Cents := 42349411 * euro

/-- Source: Lei 12/2022 [corpo] art. 89 n.º 1 (vigor 1900-01-01). FFD total ceiling for 2022-04-01 to 2022-12-31. -/
def ffdTotal : Cents := 843266046 * euro

/-- The four domain ceilings add up exactly to the total. -/
theorem ffd_soma_exata : ffdSaude + ffdEducacao + ffdCultura + ffdAcaoSocial = ffdTotal := by decide

/-- Source: Lei 12/2022 [corpo] art. 89 n.º 4 c) i), ii), iii) (vigor 1900-01-01). Maintenance rate in cents per m² by
school age (completed years since building or recovery): < 10 → 2,80; > 10 and < 20 → 4,20; ≥ 20 → 5,60. -/
def taxaManutencao (idade : Nat) : Option Cents :=
  if idade < 10 then some 280
  else if 10 < idade ∧ idade < 20 then some 420
  else if 20 ≤ idade then some 560
  else none

/-- Source: Lei 12/2022 [corpo] art. 89 n.º 4 c), d) (vigor 1900-01-01). Maintenance amount for a municipality (schools
as (age, m²)), at least 20 000 €. Schools with no applicable band contribute nothing. -/
def valorManutencao (escolas : List (Nat × Nat)) : Cents :=
  let v := (escolas.map (fun e => ((taxaManutencao e.1).getD 0) * (e.2 : Int))).foldl (· + ·) 0
  max v (20000 * euro)

/-- Finding that depends on the reading: in completed years, a school of exactly 10 falls in no
band. If age is counted to the day, the gap is only the tenth anniversary: no defect. -/
theorem escola_dez_anos_sem_escalao : taxaManutencao 10 = none ∧
    ∀ n, n ≠ 10 → (taxaManutencao n).isSome := by
  refine ⟨by decide, fun n h => ?_⟩
  unfold taxaManutencao
  by_cases h1 : n < 10
  · simp [h1]
  · by_cases h2 : 10 < n ∧ n < 20
    · simp [h1, h2]
    · have : 20 ≤ n := by omega
      simp [h1, h2, this]

/-- The floor dominates: every municipality gets at least 20 000 €. -/
theorem manutencao_minimo (es : List (Nat × Nat)) : 20000 * euro ≤ valorManutencao es := by
  unfold valorManutencao; exact Int.le_max_right _ _

/-! ## Art. 95 -/

/-- Source: Lei 12/2022 [corpo] art. 95 n.º 8 (vigor 1900-01-01). Allocation by the environment minister of funds from
the State's paid-up capital balance of the Polis companies: with finance-minister authorisation, up to 6 000 000 €. -/
def alocacaoPolis (autorizacaoFinancas : Bool) (montante saldoCapital : Cents) : Bool :=
  autorizacaoFinancas && decide (montante ≤ saldoCapital) && decide (montante ≤ 6000000 * euro)

/-! ## Art. 97 -/

/-- Source: Lei 12/2022 [corpo] art. 97 n.º 1, n.º 2 (vigor 1900-01-01). In the 2023 forecast
documents, budgeted property-sale revenue is at most the annual average of the 36 months before
the month of drafting, unless a sale contract is already signed. -/
def receitaImoveisAdmitida (orcamentada : Cents) (ultimos36 : List Cents) (contratoCelebrado : Bool) : Bool :=
  contratoCelebrado || decide (3 * orcamentada ≤ ultimos36.foldl (· + ·) 0)

/-- With sales of 100 000 € in each of the 36 months, up to 1 200 000 € may be budgeted. -/
example : [1200000 * euro, 1200000 * euro + 1].map
    (receitaImoveisAdmitida · (List.replicate 36 (100000 * euro)) false) = [true, false] := by
  decide

/-- Source: Lei 12/2022 [corpo] art. 97 n.º 3 (vigor 1900-01-01). If the contract fails in the year, budgeted revenue
(and the related expenditure) is reduced by the unrealised amount of the sale. -/
def receitaCorrigida (orcamentada naoRealizado : Cents) : Cents := orcamentada - naoRealizado

/-! ## Art. 98 -/

/-- Source: Lei 12/2022 [corpo] art. 98 n.º 2 (vigor 1900-01-01). The art. 52 n.º 1 limit may be exceeded for loans
used only for rental programmes and DL 37/2018 housing investment carried out by 2024-04-25, or PRR-funded affordable
public housing. -/
def excecaoHabitacao (arrendamentoOuDL37 : Bool) (conclusao : Date) (prrHabitacaoAcessivel : Bool) : Bool :=
  (arrendamentoOuDL37 && decide (conclusao ≤ ⟨2024, 4, 25⟩)) || prrHabitacaoAcessivel

/-- Source: Lei 12/2022 [corpo] art. 98 n.º 3 (vigor 1900-01-01). PRR loan contracts with IHRU are exempt from prior
review and sent to the TdC within 30 days of the start of execution. -/
def remessaTempestiva98 (inicioExecucao envio : Date) : Bool :=
  decide (envio ≤ passaFim (inicioExecucao.addDays 30))

/-- Execution from 1 July 2022: the 30th day is a Sunday (31 July). -/
example : [⟨2022, 8, 1⟩, ⟨2022, 8, 2⟩].map (remessaTempestiva98 ⟨2022, 7, 1⟩) = [true, false] := by
  decide +kernel

/-! ## Art. 101 -/

/-- Source: Lei 73/2013 [corpo] art. 39 (vigor 1900-01-01). Deduction ceiling: 20 % of the transfers of that law,
variable IRS included, FSM excluded (×100000). -/
def tetoArt39 (transferenciasSemFSM participacaoVariavelIRS : Cents) : Int :=
  scaled (transferenciasSemFSM + participacaoVariavelIRS) 20000

/-- Source: Lei 12/2022 [corpo] art. 101 (vigor 1900-01-01). Deductions under Lei 73/2013 art. 39 bear on the transfers
except FSM, up to 20 % of their global amount including the variable IRS and the IVA participation (×100000). -/
def tetoArt101 (transferenciasSemFSM participacaoVariavelIRS participacaoIVA : Cents) : Int :=
  scaled (transferenciasSemFSM + participacaoVariavelIRS + participacaoIVA) 20000

/-- Art. 101 raises the ceiling exactly by 20 % of the IVA participation. -/
theorem teto101_alarga_art39 (t i v : Cents) (hv : 0 ≤ v) : tetoArt39 t i ≤ tetoArt101 t i v := by
  unfold tetoArt39 tetoArt101 scaled; ((try simp only [Cents] at *); omega)

end Law.Acts.Lei_12_2022.P038
