import Law.Common

/-!
# Lei 82/2023 (Orçamento do Estado para 2024), batch 035: arts. 217 to 319

## Articles formalized
art. 217 (simplified residence-permit procedure until 2024-06-30: concession checks, document validity at submission,
proof of purpose for other motives, renewal checks with cumulative sentences, fee exemption for minors), 218 (municipal
pre-emption in tax-enforcement sales: rank, 30 working days, silence = refusal, renotification below 85 % of the base
value), 219 (housing emergency fund: 25 % of Stamp Duty item 1.1, created in Q1 2024), 234 (housing provided by the
employer, 2024 to 2026: IRS/contribution exemption up to the PAA rent limit, double depreciation, 10 % shareholder
exclusion), 236 (profit-sharing exemption capped at one monthly fixed pay and 5 RMMG if pay grew ≥ 5 %, englobamento
for the rate; NHR transitional regime: eligibility a) to d), the 10 October / 31 December cut-offs, late registration,
art. 12.º-A limit only for residents from 2024), 238 (IRC art. 45.º-A only for assets first recognised from 2024;
capitalisation-incentive deduction raised 50/30/20 % in 2024/2025/2026, capped), 239 (20 % uplift of the excess
electricity and gas costs over 2021, net of support, periods 2023 and 2024, ≥ 50 % energy-sector exclusion, no
cumulation, outside the art. 92.º limit), 240 (40 % uplift of agricultural inputs, carry-forward up to the 10th
following period, de minimis), 241 (FEFSS: 2 p.p. of the IRC rates, 2024 transfer), 242 (Camões: 20 000 000 €,
identification by 2024-01-31), 254 (soft-drink tax fully consigned, tobacco tax above 1 466 000 000 €, 3 % AT
retention), 255 (ISP / CO2-addition percentages by product, place, year, CELE and renewable exclusions, 50/50 revenue
split), 268 (referral of pending tax cases to arbitration: window, eligible cases, only reduction of the claim, appeal
above 10 000 000 €), 280 (exemption of gains on heavy goods vehicles reinvested in Euro 6 vehicles, five-year holding),
284 (inventory-valuation waiver, SAF-T from 2025, PDF invoices until 2024-12-31), 285 (art. 251.º retroactive to DL
91/2023, extensions to 2024-12-31, art. 231.º Lei 24-D/2022 uplift outside the art. 92.º limit).

Triaged: art. 316 (superseded: legislative authorisation lasting the 2024 economic year), art. 319 (superseded:
extension of EBF articles until 2024-12-31).

## Modelling choices and readings
* Money is `Cents`, rates are milli-percent (`Law.Rate`, 1 % = 1000). Percentages of money are exact (`Law.scaled`,
  units of 10⁻⁵ cent); the statute never says how to round.
* "período de tributação com início em ou após 1 de janeiro de Y" is read, as art. 240 n.º 2 makes explicit ("primeiro
  período de tributação que se inicie em ou após"), as the single period starting in year Y (`periodoIniciadoEm`).
  Art. 284 n.º 1 a) read literally ("em ou após 1 de janeiro de 2023", with no end) would waive inventory valuation
  for every later period and make b) redundant (`n284_literal_b_redundante`); not a finding, the standard reading
  resolves it.
* Facts from other acts are parameters: RMMG, the PAA rent limit (DL 68/2019), the depreciation-table rate (DR 25/2009),
  the cap of n.º 4 of EBF art. 43.º-D, the old NHR period of CIRS art. 16.º n.º 9, the on-time registration test of
  CIRS art. 16.º n.º 10 (old wording), the entry into force of DL 91/2023, the ISP / CO2 rates of IEC arts. 92.º, 92.º-A.
* Judgments and administrative facts ("bases de dados relevantes", within arbitral competence, de minimis compliance,
  certificates) are `Bool` inputs.
* Art. 217 n.º 2 a) iii) bars a conviction for a crime *punishable* with more than one year (abstract maximum, even if
  suspended); n.º 4 a) bars renewal only when the *imposed* sentences exceed one year in total, counting suspended
  sentences only for the listed crimes. `n217_concessao_vs_renovacao` and `n217_cumulo` give the cases.
* Art. 218 n.º 3: a response after the 30 working days is treated like no response (non-acceptance). Working days are
  counted by the caller. N.º 1 "imediatamente acima" of the soil owner's preference: other preferences ranked above
  are an input.
* Art. 236 n.º 3 c) v) "visto ... ou autorização de residência válidos até 31 de dezembro de 2023": main reading = still
  valid on 2023-12-31; the alternative (valid at some time up to that date) differs for a title that expired earlier in
  2023 (`n236_visto_leituras_diferem`). Not a finding (ordinary ambiguity).
* Art. 239 n.º 2: the support received under DL 30-B/2022 is deducted from the excess over 2021 (floored at 0). N.º 4
  (start of activity "no período de tributação anterior à aplicação do regime") is left to the caller, who supplies the
  baseline already made proportional.
* Art. 255 n.º 1 "ou de gás de cidade no continente": main reading = "no continente" qualifies all three uses. Under the
  narrow reading (only city gas) n.º 1 (100 %) and n.º 2 (75 % in 2024) would both cover fuel oil burnt for electricity
  in the regions (`n255_n1_n2_leitura_estrita`); with the main reading they never overlap
  (`n255_n1_n2_disjuntos_leitura_ampla`). N.º 3 (2025 → 100 % in the regions) only makes sense under the main reading.

## Notes (not findings)
* Art. 255 n.os 4 and 5, both "Em 2024": propane NC 2711 12 11 used for electricity by a main-activity producer outside
  the regions in an installation under a rationalisation agreement is covered by n.º 4 (CO2 at 50 %) and n.º 5 (CO2 at
  65 %) (`n255_n4_n5_sobreposicao`). The article gives no priority; whether the IEC code resolves it was not checked,
  so this is not claimed as a finding.
* Art. 239 n.º 3 puts that uplift outside the art. 92.º CIRC limit, whereas art. 240 n.º 2 treats its uplift as subject
  to it (with carry-forward); a deliberate difference.
* Art. 255 n.º 9 splits all continental revenue 50/50 while n.º 11 consigns the n.º 5 revenue to the Fundo Ambiental;
  both shares go through the Fundo, harmless.
* Art. 254 does not say whether the 3 % AT retention is taken before the 1 466 000 000 € threshold is applied; both are
  given separately.

## Findings
None.

## Left out
Art. 217 n.os 5 to 7 (interoperability, document waiver, Chave Móvel Digital); art. 218 n.º 2 (content of the letter);
art. 219 n.os 2, 3; art. 241 n.os 3, 4; art. 255 n.os 10, 12; art. 268 n.os 4, 7; art. 280 n.º 3; art. 284 n.º 4;
art. 285 n.os 3, 6 (revoked).
-/

namespace Law.Acts.Lei_82_2023.P035

open Law

/-- Number of cents in one euro. -/
def euro : Cents := 100

/-- 100 % in milli-percent. -/
def cem : Rate := 100000

/-- The taxation period "com início em ou após 1 de janeiro de `y`": the period whose start falls in year `y`. -/
def periodoIniciadoEm (inicio : Date) (y : Nat) : Bool :=
  decide ((⟨y, 1, 1⟩ : Date) ≤ inicio) && decide (inicio < (⟨y + 1, 1, 1⟩ : Date))

/-! ## Art. 217 -/

/-- Source: Lei 82/2023 [decreto] art. 217 n.º 1 (vigor 1900-01-01). Last day of the simplified procedure. -/
def fimSimplificado : Date := ⟨2024, 6, 30⟩

/-- Source: Lei 82/2023 [decreto] art. 217 n.º 1 (vigor 1900-01-01). The simplified procedure applies on date `d`. -/
def simplificadoAplicavel (d : Date) : Bool := decide (d ≤ fimSimplificado)

/-- Facts checked for a concession with visa waiver (n.º 2). -/
structure Concessao217 where
  emPeriodoInterdicao : Bool
  /-- flagged in SIS, AIMA or UCFE for non-admission -/
  indicadoNaoAdmissao : Bool
  /-- abstract maximum penalty, in months, of each crime of conviction -/
  penasAbstratasMeses : List Nat
  /-- expiry dates of the documents and submission date -/
  validadeDocumentos : List Date
  dataApresentacao : Date
  inscritoAT : Bool
  /-- social security applicable to the applicant, and regular -/
  segSocialAplicavel : Bool
  segSocialRegular : Bool

/-- Source: Lei 82/2023 [decreto] art. 217 n.º 2 b) (vigor 1900-01-01). A document proves its facts whatever its
expiry, provided it was valid on the submission date. -/
def documentoFazProva (validoAte apresentacao : Date) : Bool := decide (apresentacao ≤ validoAte)

/-- Source: Lei 82/2023 [decreto] art. 217 n.º 2 a), b), c) (vigor 1900-01-01). All checks of the simplified
concession procedure pass. -/
def concessaoInstruida (c : Concessao217) : Bool :=
  !c.emPeriodoInterdicao && !c.indicadoNaoAdmissao &&
  c.penasAbstratasMeses.all (· ≤ 12) &&
  c.validadeDocumentos.all (fun v => documentoFazProva v c.dataApresentacao) &&
  c.inscritoAT && (!c.segSocialAplicavel || c.segSocialRegular)

/-- Motive of a pending concession request. -/
inductive Motivo217 where
  | dispensaVisto   -- arts. 88.º n.º 2 / 89.º n.º 2 Lei 23/2007 (n.º 2)
  | art90A          -- art. 90.º-A Lei 23/2007
  | outro
  deriving DecidableEq

/-- Source: Lei 82/2023 [decreto] art. 217 n.º 3 (vigor 1900-01-01). Pending requests for other motives (not art.
90.º-A) must carry proof of the purpose of residence. -/
def exigeComprovativoFinalidade : Motivo217 → Bool
  | .outro => true
  | _ => false

/-- A conviction, for the renewal check of n.º 4 a). -/
structure Condenacao where
  meses : Nat
  suspensa : Bool
  /-- intentional crime under Lei 23/2007 or connected, terrorism, violent, especially violent or organised crime -/
  crimeQualificado : Bool

/-- Source: Lei 82/2023 [decreto] art. 217 n.º 4 a) (vigor 1900-01-01). A sentence counts unless suspended, and a
suspended one counts only for the listed crimes. -/
def contaRenovacao (c : Condenacao) : Bool := !c.suspensa || c.crimeQualificado

/-- Source: Lei 82/2023 [decreto] art. 217 n.º 4 a) (vigor 1900-01-01). Months of prison counted, alone or cumulatively. -/
def mesesContados : List Condenacao → Nat
  | [] => 0
  | c :: cs => (if contaRenovacao c then c.meses else 0) + mesesContados cs

/-- Source: Lei 82/2023 [decreto] art. 217 n.º 4 a), b) (vigor 1900-01-01). Renewal checks pass: counted sentences do
not exceed one year, and tax and social-security obligations are met. -/
def renovacaoInstruida (cs : List Condenacao) (fiscalOk segSocialOk : Bool) : Bool :=
  decide (mesesContados cs ≤ 12) && fiscalOk && segSocialOk

/-- Source: Lei 82/2023 [decreto] art. 217 n.º 8 (vigor 1900-01-01). Fee exemption: titles within this article for
minors, except family regrouping of ARI holders. -/
def isentoTaxa217 (noAmbito menor reagrupamentoARI : Bool) : Bool :=
  noAmbito && menor && !reagrupamentoARI

/-- A crime punishable up to 3 years with a 6-month suspended sentence (not a listed crime) blocks a concession
(n.º 2 a) iii)) but not a renewal (n.º 4 a)). -/
theorem n217_concessao_vs_renovacao :
    concessaoInstruida ⟨false, false, [36], [], ⟨2024, 1, 10⟩, true, false, false⟩ = false ∧
    renovacaoInstruida [⟨6, true, false⟩] true true = true := by decide

/-- Two 8-month sentences, each under one year, block renewal cumulatively. -/
theorem n217_cumulo :
    renovacaoInstruida [⟨8, false, false⟩, ⟨8, false, false⟩] true true = false := by decide

/-! ## Art. 218 -/

/-- Holders of a pre-emption right in the sale. -/
inductive Preferente where
  | superior          -- any preference ranked above the municipality
  | municipio
  | proprietarioSolo  -- CC art. 1535.º
  deriving DecidableEq, Repr

/-- Source: Lei 82/2023 [decreto] art. 218 n.º 1 (vigor 1900-01-01). The municipality ranks immediately above the
soil owner: who takes the property among those exercising. -/
def preferenteVencedor (superiorExerce municipioExerce soloExerce : Bool) : Option Preferente :=
  if superiorExerce then some .superior
  else if municipioExerce then some .municipio
  else if soloExerce then some .proprietarioSolo
  else none

/-- Source: Lei 82/2023 [decreto] art. 218 n.º 3 (vigor 1900-01-01). Working days to answer. -/
def prazoRespostaMunicipio : Nat := 30

/-- Source: Lei 82/2023 [decreto] art. 218 n.º 3 (vigor 1900-01-01). The municipality accepted: an acceptance given
within 30 working days; silence (`none`) is non-acceptance. -/
def municipioAceitou (resposta : Option (Nat × Bool)) : Bool :=
  match resposta with
  | some (dias, aceita) => aceita && decide (dias ≤ prazoRespostaMunicipio)
  | none => false

/-- Source: Lei 82/2023 [decreto] art. 218 n.º 4 (vigor 1900-01-01). A sale or dação below 85 % of the base value
requires a new registered notification to exercise the right definitively. -/
def exigeRenotificacao (valorVenda valorBase : Cents) : Bool :=
  decide (valorVenda * cem < 85000 * valorBase)

/-- Cliff: exactly 85 % of the base needs no renotification, one cent less does. -/
theorem n218_limiar (k : Cents) :
    exigeRenotificacao (85 * k) (100 * k) = false ∧ exigeRenotificacao (85 * k - 1) (100 * k) = true := by
  unfold exigeRenotificacao cem; simp only [Cents] at *
  constructor
  · simp only [decide_eq_false_iff_not]; omega
  · simp only [decide_eq_true_eq]; omega

/-! ## Art. 219 -/

/-- Source: Lei 82/2023 [decreto] art. 219 n.º 1 (vigor 1900-01-01). Deadline to create the fund: end of Q1 2024. -/
def prazoCriacaoFundo : Date := ⟨2024, 3, 31⟩

/-- Source: Lei 82/2023 [decreto] art. 219 n.º 1 (vigor 1900-01-01). Share of Stamp Duty item 1.1 revenue consigned
to the fund: 25 %. -/
def quotaFundoHabitacao : Rate := 25000

/-- Source: Lei 82/2023 [decreto] art. 219 n.º 1 (vigor 1900-01-01). Revenue consigned (10⁻⁵ cent). -/
def receitaFundoHabitacao (receitaVerba11 : Cents) : Int := scaled receitaVerba11 quotaFundoHabitacao

/-! ## Art. 234 -/

/-- Source: Lei 82/2023 [decreto] art. 234 n.º 1 (vigor 1900-01-01). Years covered: 2024 to 2026. -/
def anoAbrangido234 (ano : Nat) : Bool := 2024 ≤ ano && ano ≤ 2026

/-- Source: Lei 82/2023 [decreto] art. 234 n.º 4 (vigor 1900-01-01). Holders of ≥ 10 % of capital or votes are excluded. -/
def excluidoParticipacao (participacao : Rate) : Bool := decide (participacao ≥ 10000)

/-- Source: Lei 82/2023 [decreto] art. 234 n.os 1, 2, 4 (vigor 1900-01-01). Exempt part of the in-kind income from
employer-provided permanent housing in Portugal: up to the PAA rent limit (parameter). -/
def isento234 (ano : Nat) (participacao : Rate) (valorEspecie limitePAA : Cents) : Cents :=
  if anoAbrangido234 ano && !excluidoParticipacao participacao then max 0 (min valorEspecie limitePAA) else 0

/-- Source: Lei 82/2023 [decreto] art. 234 n.º 3 (vigor 1900-01-01). Depreciation rate for the employer's housing
property: optionally twice the DR 25/2009 table rate when the regime applies. -/
def quotaDepreciacao234 (quotaTabela : Rate) (beneficiaRegime opta : Bool) : Rate :=
  if beneficiaRegime && opta then 2 * quotaTabela else quotaTabela

/-- Cliff at 10 %: 9,999 % keeps the whole exemption, 10 % loses all of it. -/
theorem n234_cliff_participacao (v l : Cents) :
    isento234 2024 9999 v l = max 0 (min v l) ∧ isento234 2024 10000 v l = 0 := by
  simp [isento234, anoAbrangido234, excluidoParticipacao]

/-! ## Art. 236 -/

/-- Source: Lei 82/2023 [decreto] art. 236 n.º 1 (vigor 1900-01-01). Minimum nominal growth of fixed pay in 2024: 5 %. -/
def valorizacaoMinima : Rate := 5000

/-- Source: Lei 82/2023 [decreto] art. 236 n.º 1 (vigor 1900-01-01). Exempt profit share: up to one monthly fixed pay
and at most 5 RMMG, if the payer raised fixed pay by ≥ 5 %. -/
def isento236 (participacao remFixaMensal rmmg : Cents) (valorizacao : Rate) : Cents :=
  if valorizacao ≥ valorizacaoMinima then max 0 (min participacao (min remFixaMensal (5 * rmmg))) else 0

/-- Source: Lei 82/2023 [decreto] art. 236 n.º 2 (vigor 1900-01-01). Income used to find the rate on the other
income: the exempt amount is added (englobamento for the rate only). -/
def rendimentoParaTaxa (isento restantes : Cents) : Cents := isento + restantes

theorem n236_teto (p r m : Cents) (v : Rate) :
    isento236 p r m v ≤ max 0 (5 * m) ∧ isento236 p r m v ≤ max 0 r := by
  unfold isento236; simp only [Cents] at *; split <;> omega

/-- Elements of art. 236 n.º 3 c), with their dates. -/
inductive Elemento236 where
  /-- i) work contract / secondment, date, functions to be exercised in Portugal -/
  | trabalho (data : Date) (funcoesEmPortugal : Bool)
  /-- ii) lease or other contract granting use of property -/
  | arrendamento (data : Date)
  /-- iii) reservation or promissory contract for a real right over property -/
  | reservaImovel (data : Date)
  /-- iv) enrolment of dependants, completed on -/
  | matriculaDependentes (data : Date)
  /-- v) visa or residence permit: issue and expiry dates -/
  | titulo (emissao validade : Date)
  /-- vi) visa / permit procedure started on -/
  | procedimento (data : Date)

/-- Source: Lei 82/2023 [decreto] art. 236 n.º 3 c) i), vi) (vigor 1900-01-01). Cut-off 31 December 2023. -/
def corte31Dez : Date := ⟨2023, 12, 31⟩
/-- Source: Lei 82/2023 [decreto] art. 236 n.º 3 c) ii), iii), iv) (vigor 1900-01-01). Cut-off 10 October 2023. -/
def corte10Out : Date := ⟨2023, 10, 10⟩

/-- Source: Lei 82/2023 [decreto] art. 236 n.º 3 c) i) to vi) (vigor 1900-01-01). The element qualifies (v): still
valid on 2023-12-31). -/
def elementoValido : Elemento236 → Bool
  | .trabalho d pt => decide (d ≤ corte31Dez) && pt
  | .arrendamento d => decide (d ≤ corte10Out)
  | .reservaImovel d => decide (d ≤ corte10Out)
  | .matriculaDependentes d => decide (d ≤ corte10Out)
  | .titulo e v => decide (e ≤ corte31Dez) && decide (corte31Dez ≤ v)
  | .procedimento d => decide (d ≤ corte31Dez)

/-- Alternative reading of c) v): the title was valid at some time up to 2023-12-31. -/
def elementoValidoAlt : Elemento236 → Bool
  | .titulo e _ => decide (e ≤ corte31Dez)
  | x => elementoValido x

/-- Situation of a taxpayer under art. 236 n.º 3. -/
structure SituacaoNHR where
  /-- a) registered as NHR at the entry into force, period not exhausted -/
  inscritoNHR : Bool
  periodoEsgotado : Bool
  /-- b) meets CIRS art. 16.º residence conditions on 2023-12-31 -/
  residente31Dez2023 : Bool
  /-- c) date of becoming tax resident, if any, and declared elements -/
  dataResidencia : Option Date
  elementos : List Elemento236
  /-- d) member of the household of a taxpayer under a) to c) -/
  agregadoDeElegivel : Bool

/-- Source: Lei 82/2023 [decreto] art. 236 n.º 3 c) (vigor 1900-01-01). Deadline to become resident under c). -/
def limiteResidenciaC : Date := ⟨2024, 12, 31⟩

/-- Source: Lei 82/2023 [decreto] art. 236 n.º 3 a) to d) (vigor 1900-01-01). The old NHR rules keep applying. -/
def nhrTransitorio (s : SituacaoNHR) : Bool :=
  (s.inscritoNHR && !s.periodoEsgotado) || s.residente31Dez2023 ||
  (match s.dataResidencia with
   | some d => decide (d ≤ limiteResidenciaC) && s.elementos.any elementoValido
   | none => false) ||
  s.agregadoDeElegivel

/-- Source: Lei 82/2023 [decreto] art. 236 n.os 4, 5 (vigor 1900-01-01). Number of years taxed under the safeguarded
regime: from the residence year if registered on time (n.º 4), else from the registration year (n.º 5), always
ending `duracao` years (old CIRS art. 16.º n.º 9, parameter) after the residence year. -/
def anosRegime (anoResidencia duracao anoInscricao : Nat) (noPrazo : Bool) : Nat :=
  let inicio := if noPrazo then anoResidencia else max anoResidencia anoInscricao
  (anoResidencia + duracao) - inicio

/-- Source: Lei 82/2023 [decreto] art. 236 n.º 6 (vigor 1900-01-01). The CIRS art. 12.º-A n.º 1 limit applies only
to those becoming resident in 2024 or later. -/
def limite12AAplica (anoResidencia : Nat) : Bool := decide (2024 ≤ anoResidencia)

/-- Same date, 15 November 2023: a work contract qualifies, a lease does not. -/
theorem n236_cortes_diferentes :
    elementoValido (.trabalho ⟨2023, 11, 15⟩ true) = true ∧
    elementoValido (.arrendamento ⟨2023, 11, 15⟩) = false := by decide

/-- A residence permit that expired in June 2023 qualifies only under the alternative reading of c) v). -/
theorem n236_visto_leituras_diferem :
    elementoValido (.titulo ⟨2022, 6, 1⟩ ⟨2023, 6, 1⟩) = false ∧
    elementoValidoAlt (.titulo ⟨2022, 6, 1⟩ ⟨2023, 6, 1⟩) = true := by decide

/-- Late registration never adds years: the end is fixed, only the start moves. -/
theorem n236_inscricao_tardia (r p i : Nat) : anosRegime r p i false ≤ anosRegime r p i true := by
  unfold anosRegime; simp; omega

/-! ## Art. 238 -/

/-- Source: Lei 82/2023 [decreto] art. 238 n.º 1 (vigor 1900-01-01). CIRC art. 45.º-A (new wording) applies only to
assets first recognised in periods starting on or after 2024-01-01. -/
def art45AAplica (inicioPeriodoReconhecimento : Date) : Bool :=
  decide ((⟨2024, 1, 1⟩ : Date) ≤ inicioPeriodoReconhecimento)

/-- Source: Lei 82/2023 [decreto] art. 238 n.º 2 (vigor 1900-01-01). Uplift of the EBF art. 43.º-D deduction by year. -/
def majoracao238 : Nat → Rate
  | 2024 => 50000
  | 2025 => 30000
  | 2026 => 20000
  | _ => 0

/-- Source: Lei 82/2023 [decreto] art. 238 n.º 2 (vigor 1900-01-01). Uplifted deduction, capped by the limit of n.º 4
of EBF art. 43.º-D (parameter), exact (10⁻⁵ cent). -/
def deducao238 (ano : Nat) (base limite : Cents) : Int :=
  min (base * (cem + majoracao238 ano)) (limite * cem)

/-- When the plain deduction already reaches the cap, the uplift has no effect. -/
theorem n238_majoracao_inutil_no_teto (ano : Nat) (b l : Cents) (hl : 0 ≤ l) (hb : l ≤ b)
    (hm : 0 ≤ majoracao238 ano) : deducao238 ano b l = l * cem := by
  have h0 : (0 : Int) ≤ b * majoracao238 ano := Int.mul_nonneg (Int.le_trans hl hb) hm
  unfold deducao238 cem
  rw [Int.mul_add]
  simp only [Cents, Rate] at *
  omega

/-! ## Art. 239 -/

/-- Source: Lei 82/2023 [decreto] art. 239 n.º 1 (vigor 1900-01-01). Uplift: 20 %. -/
def majoracao239 : Rate := 20000

/-- Source: Lei 82/2023 [decreto] art. 239 n.º 1 (vigor 1900-01-01). Periods starting in 2023 and in 2024. -/
def periodoAbrangido239 (inicio : Date) : Bool := periodoIniciadoEm inicio 2023 || periodoIniciadoEm inicio 2024

/-- Source: Lei 82/2023 [decreto] art. 239 n.º 2 (vigor 1900-01-01). Eligible electricity / gas costs: excess over
the 2021 period, net of DL 30-B/2022 support. -/
def elegivel239 (gastos gastos2021 apoios : Cents) : Cents := max 0 (max 0 (gastos - gastos2021) - apoios)

/-- Source: Lei 82/2023 [decreto] art. 239 n.º 5 (vigor 1900-01-01). Excluded when ≥ 50 % of turnover is in energy
or petroleum products. -/
def excluido239 (quotaVNEnergia : Rate) : Bool := decide (quotaVNEnergia ≥ 50000)

/-- Source: Lei 82/2023 [decreto] art. 239 n.os 1, 2, 5, 6 (vigor 1900-01-01). Uplift deducted (10⁻⁵ cent); `elegivelSujeito`:
IRC resident with main commercial / industrial / agricultural activity, non-resident with PE, or IRS cat. B with
organised accounts. -/
def majoracao239Valor (inicio : Date) (elegivelSujeito opta cumulaOutroApoio : Bool) (quotaVNEnergia : Rate)
    (gastos gastos2021 apoios : Cents) : Int :=
  if elegivelSujeito && opta && periodoAbrangido239 inicio && !excluido239 quotaVNEnergia && !cumulaOutroApoio
  then scaled (elegivel239 gastos gastos2021 apoios) majoracao239 else 0

/-- Source: Lei 82/2023 [decreto] art. 239 n.º 3 (vigor 1900-01-01). The uplift does not count toward the CIRC art.
92.º n.º 1 limit. -/
def conta239ParaLimite92 : Bool := false

/-! ## Art. 240 -/

/-- Agricultural inputs of art. 240 n.º 1 a) to d). -/
structure Insumos240 where
  adubos : Cents
  alimentacaoAnimal : Cents
  aguaRega : Cents
  garrafasVidro : Cents

/-- Source: Lei 82/2023 [decreto] art. 240 n.º 1 (vigor 1900-01-01). Uplift: 40 %. -/
def majoracao240 : Rate := 40000

/-- Source: Lei 82/2023 [decreto] art. 240 n.os 1, 3 (vigor 1900-01-01). Uplift (10⁻⁵ cent) for the period starting in
2024, inputs used in agricultural production, subject to de minimis. -/
def majoracao240Valor (inicio : Date) (elegivelSujeito opta usoAgricola deMinimisOk : Bool) (g : Insumos240) : Int :=
  if elegivelSujeito && opta && periodoIniciadoEm inicio 2024 && usoAgricola && deMinimisOk
  then scaled (g.adubos + g.alimentacaoAnimal + g.aguaRega + g.garrafasVidro) majoracao240 else 0

/-- Source: Lei 82/2023 [decreto] art. 240 n.º 2 (vigor 1900-01-01). The part over the art. 92.º limit may be used up
to the 10th following period (`k` = periods after the first). -/
def reporte240Admissivel (k : Nat) : Bool := decide (k ≤ 10)

/-! ## Art. 241 -/

/-- Source: Lei 82/2023 [decreto] art. 241 n.º 1 (vigor 1900-01-01). Points of the IRC rates consigned to the FEFSS. -/
def pontosFEFSS : Rate := 2000

/-- Source: Lei 82/2023 [decreto] art. 241 n.º 2 a), b) (vigor 1900-01-01). 2024 transfer (10⁻⁵ cent): the 2023 IRC
amount net of the 2023 transfer, plus 50 % of the consigned revenue per mapa 5. -/
def transferenciaFEFSS (apurado2023 transferido2023 consignada2024 : Cents) : Int :=
  (apurado2023 - transferido2023) * cem + scaled consignada2024 50000

/-! ## Art. 242 -/

/-- Source: Lei 82/2023 [decreto] art. 242 n.º 1 (vigor 1900-01-01). Transfer of IRC revenue to Camões, I. P. -/
def transferenciaCamoes : Cents := 20000000 * euro

/-- Source: Lei 82/2023 [decreto] art. 242 n.º 2 (vigor 1900-01-01). Ministries identify cooperation spending by
2024-01-31. -/
def identificacaoTempestiva (d : Date) : Bool := decide (d ≤ (⟨2024, 1, 31⟩ : Date))

/-! ## Art. 254 -/

/-- Source: Lei 82/2023 [decreto] art. 254 n.º 3 (vigor 1900-01-01). Tobacco-tax threshold. -/
def limiarTabaco : Cents := 1466000000 * euro

/-- Source: Lei 82/2023 [decreto] art. 254 n.º 3 (vigor 1900-01-01). Tobacco revenue consigned to health: the part
above the threshold. -/
def consignadoTabaco (receita : Cents) : Cents := max 0 (receita - limiarTabaco)

/-- Source: Lei 82/2023 [decreto] art. 254 n.º 2 (vigor 1900-01-01). Soft-drink tax revenue consigned in full. -/
def consignadoBebidas (receita : Cents) : Cents := receita

/-- Source: Lei 82/2023 [decreto] art. 254 n.º 5 (vigor 1900-01-01). AT retention: 3 % of the tax product (10⁻⁵ cent). -/
def retencaoAT (produto : Cents) : Int := scaled produto 3000

theorem n254_tabaco_zero_iff (r : Cents) : consignadoTabaco r = 0 ↔ r ≤ limiarTabaco := by
  unfold consignadoTabaco; simp only [Cents] at *; omega

/-! ## Art. 255 -/

/-- Product groups of art. 255 (NC codes). -/
inductive Codigo255 where
  | c2707_99_99
  | c2710_19_43a48
  | c2710_20_11a19
  | c2710_19_62ou66      -- fuel oil 2710 19 62 / 66
  | c2710_19_63_64_65_67
  | c2710_20_32e38
  | c2711_12_11           -- propane
  | c2711_outro
  | c2701 | c2702 | c2704 | c2713
  | outro
  deriving DecidableEq

inductive Uso255 where
  | eletricidade | cogeracao | gasCidade | outro
  deriving DecidableEq

structure Consumo255 where
  codigo : Codigo255
  uso : Uso255
  regiaoAutonoma : Bool
  atividadePrincipal : Bool
  acordoRacionalizacao : Bool
  enxofreAte05 : Bool
  cele : Bool
  renovavel : Bool

def codN1 : Codigo255 → Bool
  | .c2710_19_62ou66 | .c2710_19_63_64_65_67 | .c2710_20_32e38 => true
  | _ => false

def codN2 (c : Codigo255) : Bool :=
  codN1 c || c == .c2707_99_99 || c == .c2710_19_43a48 || c == .c2710_20_11a19

def codN4 (c : Codigo255) : Bool := c == .c2711_12_11 || c == .c2711_outro

def usoEnergetico (u : Uso255) : Bool := u != .outro

/-- Source: Lei 82/2023 [decreto] art. 255 n.os 1, 8 (vigor 1900-01-01). Scope of n.º 1 (100 % ISP and CO2); with
`leituraAmpla` "no continente" qualifies all uses, otherwise only city gas. -/
def aplicaN1 (leituraAmpla : Bool) (x : Consumo255) : Bool :=
  !x.renovavel && codN1 x.codigo && usoEnergetico x.uso &&
  (if leituraAmpla then !x.regiaoAutonoma else (x.uso != .gasCidade || !x.regiaoAutonoma))

/-- Source: Lei 82/2023 [decreto] art. 255 n.os 2, 3, 8 (vigor 1900-01-01). Scope of n.os 2 / 3 (regions, main-activity
producers) in 2024 and 2025. -/
def aplicaN2 (ano : Nat) (x : Consumo255) : Bool :=
  (ano == 2024 || ano == 2025) && !x.renovavel && codN2 x.codigo && usoEnergetico x.uso &&
  x.regiaoAutonoma && x.atividadePrincipal

/-- Source: Lei 82/2023 [decreto] art. 255 n.os 4, 8 (vigor 1900-01-01). Scope of n.º 4 (NC 2711, main-activity
producers outside the regions), 2024 only. -/
def aplicaN4 (ano : Nat) (x : Consumo255) : Bool :=
  ano == 2024 && !x.renovavel && codN4 x.codigo && usoEnergetico x.uso && x.atividadePrincipal && !x.regiaoAutonoma

/-- Source: Lei 82/2023 [decreto] art. 255 n.os 5, 6, 8 (vigor 1900-01-01). Scope of n.os 5 / 6 (installations under a
rationalisation agreement, listed codes, fuel oil ≤ 0,5 % S), 2024 and 2025. -/
def aplicaN5 (ano : Nat) (x : Consumo255) : Bool :=
  (ano == 2024 || ano == 2025) && !x.renovavel && x.acordoRacionalizacao &&
  (x.codigo == .c2701 || x.codigo == .c2702 || x.codigo == .c2704 || x.codigo == .c2713 ||
   x.codigo == .c2711_12_11 || (x.codigo == .c2710_19_62ou66 && x.enxofreAte05))

/-- Percentages (milli-percent) of the full ISP and CO2-addition rates. -/
structure Pct255 where
  isp : Option Rate
  co2 : Rate
  deriving DecidableEq, Repr

/-- Source: Lei 82/2023 [decreto] art. 255 n.º 7 (vigor 1900-01-01). CO2 addition not applicable in CELE installations. -/
def co2Efetivo (cele : Bool) (p : Rate) : Rate := if cele then 0 else p

/-- Source: Lei 82/2023 [decreto] art. 255 n.º 1 (vigor 1900-01-01). -/
def pctN1 (x : Consumo255) : Pct255 := ⟨some cem, co2Efetivo x.cele cem⟩
/-- Source: Lei 82/2023 [decreto] art. 255 n.os 2, 3 (vigor 1900-01-01). 75 % in 2024, 100 % from 1 January 2025. -/
def pctN2 (ano : Nat) (x : Consumo255) : Pct255 :=
  let p : Rate := if ano == 2024 then 75000 else cem
  ⟨some p, co2Efetivo x.cele p⟩
/-- Source: Lei 82/2023 [decreto] art. 255 n.º 4 (vigor 1900-01-01). 50 % of ISP and CO2 in 2024. -/
def pctN4 (x : Consumo255) : Pct255 := ⟨some 50000, co2Efetivo x.cele 50000⟩
/-- Source: Lei 82/2023 [decreto] art. 255 n.os 5, 6 (vigor 1900-01-01). CO2 only: 65 % in 2024, 100 % in 2025. -/
def pctN5 (ano : Nat) (x : Consumo255) : Pct255 :=
  ⟨none, co2Efetivo x.cele (if ano == 2024 then 65000 else cem)⟩

/-- Source: Lei 82/2023 [decreto] art. 255 n.º 9 (vigor 1900-01-01). Continental revenue to the Fundo Ambiental:
50 % for the SEN / tariff deficit, 50 % for its other purposes (10⁻⁵ cent each). -/
def repartirReceita255 (receitaContinente : Cents) : Int × Int :=
  (scaled receitaContinente 50000, scaled receitaContinente 50000)

/-- Fuel oil burnt for electricity by a main-activity producer in the Azores, 2024. -/
def exFuelAcores : Consumo255 := ⟨.c2710_19_63_64_65_67, .eletricidade, true, true, false, false, false, false⟩

/-- Under the narrow reading of "no continente", n.º 1 (100 %) and n.º 2 (75 %) both cover the same consumption. -/
theorem n255_n1_n2_leitura_estrita :
    aplicaN1 false exFuelAcores = true ∧ aplicaN2 2024 exFuelAcores = true ∧
    pctN1 exFuelAcores ≠ pctN2 2024 exFuelAcores := by decide

/-- Under the main reading n.º 1 and n.os 2 / 3 never overlap. -/
theorem n255_n1_n2_disjuntos_leitura_ampla (ano : Nat) (x : Consumo255) :
    ¬ (aplicaN1 true x = true ∧ aplicaN2 ano x = true) := by
  intro ⟨h1, h2⟩
  simp [aplicaN1, aplicaN2] at h1 h2
  cases hr : x.regiaoAutonoma <;> simp_all

/-- Propane for electricity, main-activity producer on the mainland, under a rationalisation agreement, 2024. -/
def exPropano : Consumo255 := ⟨.c2711_12_11, .eletricidade, false, true, true, false, false, false⟩

/-- N.º 4 (CO2 at 50 %) and n.º 5 (CO2 at 65 %) both cover it in 2024. -/
theorem n255_n4_n5_sobreposicao :
    aplicaN4 2024 exPropano = true ∧ aplicaN5 2024 exPropano = true ∧
    (pctN4 exPropano).co2 = 50000 ∧ (pctN5 2024 exPropano).co2 = 65000 := by decide

/-! ## Art. 268 -/

/-- A request to move a pending judicial challenge to arbitration. -/
structure Remessa268 where
  dataPedido : Date
  pendentePrimeiraInstancia : Bool
  entradaTribunal : Date
  dentroCompetencia : Bool
  mesmaCausaPedir : Bool
  pedidoJudicial : Cents
  pedidoArbitral : Cents
  certidaoExtincao : Bool

/-- Source: Lei 82/2023 [decreto] art. 268 n.os 1, 2, 3 (vigor 1900-01-01). Admissible referral: by 2024-12-31, case
pending in first instance and filed by 2021-12-31, any value, within arbitral competence, same cause of action, claim
equal or reduced, with the certificate of the extinction request. -/
def remessaAdmissivel (r : Remessa268) : Bool :=
  decide (r.dataPedido ≤ (⟨2024, 12, 31⟩ : Date)) && r.pendentePrimeiraInstancia &&
  decide (r.entradaTribunal ≤ (⟨2021, 12, 31⟩ : Date)) && r.dentroCompetencia && r.mesmaCausaPedir &&
  decide (r.pedidoArbitral ≤ r.pedidoJudicial) && r.certidaoExtincao

/-- Source: Lei 82/2023 [decreto] art. 268 n.º 5 (vigor 1900-01-01). Appeal under CPPT arts. 280.º ff. from the arbitral
decision when its value exceeds 10 000 000 €. -/
def recursoCPPT (valor : Cents) : Bool := decide (valor > 10000000 * euro)

/-- Source: Lei 82/2023 [decreto] art. 268 n.º 6 (vigor 1900-01-01). On an incompetence decision the case returns to
the tax court of origin. -/
def regressaTribunalOrigem (decisaoIncompetencia : Bool) : Bool := decisaoIncompetencia

/-! ## Art. 280 -/

inductive CatIUC where
  | A | B | C | D | E | F | G
  deriving DecidableEq

structure Veiculo280 where
  pesoBrutoKg : Nat
  categoria : CatIUC
  primeiraMatricula : Date
  euro6CouE : Bool

structure Operacao280 where
  vendido : Veiculo280
  aquisicaoVendido : Date
  novos : List Veiculo280
  valorRealizacao : Cents
  /-- reinvested in the same period or by the end of the next -/
  reinvestido : Cents
  maisValias : Cents
  menosValias : Cents
  inicioPeriodo : Date

/-- Source: Lei 82/2023 [decreto] art. 280 n.º 1 (vigor 1900-01-01). Cut-off for acquisition and first registration
of the vehicle sold. -/
def corteAntigo : Date := ⟨2021, 7, 1⟩

/-- Source: Lei 82/2023 [decreto] art. 280 n.os 1, 4 (vigor 1900-01-01). Conditions of the exemption. -/
def condicoes280 (o : Operacao280) : Bool :=
  let v := o.vendido
  periodoIniciadoEm o.inicioPeriodo 2024 &&
  decide (35000 ≤ v.pesoBrutoKg) && decide (o.aquisicaoVendido < corteAntigo) &&
  decide (v.primeiraMatricula < corteAntigo) && (v.categoria == .C || v.categoria == .D) &&
  decide (o.valorRealizacao ≤ o.reinvestido) && !o.novos.isEmpty &&
  o.novos.all (fun n => n.categoria == v.categoria && decide (35000 ≤ n.pesoBrutoKg) && n.euro6CouE &&
    decide ((⟨2024, 1, 1⟩ : Date) < n.primeiraMatricula))

/-- Source: Lei 82/2023 [decreto] art. 280 n.º 1 (vigor 1900-01-01). Exempt positive balance of gains over losses. -/
def isento280 (o : Operacao280) : Cents :=
  if condicoes280 o then max 0 (o.maisValias - o.menosValias) else 0

/-- Source: Lei 82/2023 [decreto] art. 280 n.º 2 (vigor 1900-01-01). The vehicles stay as fixed assets for 5 years. -/
def manutencaoCumprida (anosNoAtivo : Nat) : Bool := decide (5 ≤ anosNoAtivo)

/-- All or nothing: reinvesting less than the whole realisation value loses the whole exemption. -/
theorem n280_reinvestimento_parcial (o : Operacao280) (h : o.reinvestido < o.valorRealizacao) :
    isento280 o = 0 := by
  have : condicoes280 o = false := by
    simp only [condicoes280]
    have : decide (o.valorRealizacao ≤ o.reinvestido) = false := by
      simp only [decide_eq_false_iff_not]; simp only [Cents] at *; omega
    simp [this]
  simp [isento280, this]

/-! ## Art. 284 -/

/-- Source: Lei 82/2023 [decreto] art. 284 n.º 1 a), b) (vigor 1900-01-01). Waiver of inventory valuation in the DL
198/2012 art. 3.º-A communication. -/
def dispensaValorizacao (inicioPeriodo : Date) (inventarioPermanente : Bool) : Bool :=
  periodoIniciadoEm inicioPeriodo 2023 || (periodoIniciadoEm inicioPeriodo 2024 && !inventarioPermanente)

/-- Literal reading of n.º 1 a): every period starting on or after 2023-01-01. -/
def dispensaValorizacaoLiteral (inicioPeriodo : Date) (inventarioPermanente : Bool) : Bool :=
  decide ((⟨2023, 1, 1⟩ : Date) ≤ inicioPeriodo) ||
  (decide ((⟨2024, 1, 1⟩ : Date) ≤ inicioPeriodo) && !inventarioPermanente)

/-- Under the literal reading, b) adds nothing. -/
theorem n284_literal_b_redundante (d : Date) (p : Bool) :
    dispensaValorizacaoLiteral d p = decide ((⟨2023, 1, 1⟩ : Date) ≤ d) := by
  unfold dispensaValorizacaoLiteral
  by_cases h : (⟨2023, 1, 1⟩ : Date) ≤ d
  · simp [h]
  · have : ¬ (⟨2024, 1, 1⟩ : Date) ≤ d := by
      intro h'; apply h; change Date.key _ ≤ Date.key _ at h' ⊢; simp only [Date.key] at *; omega
    simp [h, this]

/-- Source: Lei 82/2023 [decreto] art. 284 n.º 2 (vigor 1900-01-01). SAF-T (PT) accounting file: periods 2025 onward. -/
def saftContabilidade (anoPeriodo : Nat) : Bool := decide (2025 ≤ anoPeriodo)

/-- Source: Lei 82/2023 [decreto] art. 284 n.º 3 (vigor 1900-01-01). PDF invoices count as electronic until 2024-12-31. -/
def pdfFaturaEletronica (d : Date) : Bool := decide (d ≤ (⟨2024, 12, 31⟩ : Date))

/-! ## Art. 285 -/

/-- Source: Lei 82/2023 [decreto] art. 285 n.º 1 (vigor 2025-01-01). Art. 251.º applies to facts since the entry into
force of DL 91/2023 (parameter). -/
def art251Aplica (dataFacto vigorDL91 : Date) : Bool := decide (vigorDL91 ≤ dataFacto)

/-- Source: Lei 82/2023 [decreto] art. 285 n.os 2, 4 (vigor 2025-01-01). Art. 4.º Lei 10-A/2022 and art. 242.º Lei
24-D/2022 remain in force until 2024-12-31. -/
def prorrogadoAte2024 (d : Date) : Bool := decide (d ≤ (⟨2024, 12, 31⟩ : Date))

/-- Source: Lei 82/2023 [decreto] art. 285 n.º 5 (vigor 2025-01-01). The art. 231.º Lei 24-D/2022 uplift, for periods
starting on or after 2022-01-01, does not count toward the CIRC art. 92.º n.º 1 limit. -/
def majoracao231ContaLimite92 (inicioPeriodo : Date) : Bool :=
  !decide ((⟨2022, 1, 1⟩ : Date) ≤ inicioPeriodo)

end Law.Acts.Lei_82_2023.P035
