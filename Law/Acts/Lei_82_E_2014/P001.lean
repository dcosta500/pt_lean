import Law.Common
import Law.LGT.Deadlines
import Law.IRS.Rates

/-!
# Lei 82-E/2014 (IRS reform + CIRS), batch 001

## Validity
Lei 7-A/2016 art. 215 n.º 1 j) revoked [decreto] art. 12, from 2016-03-31 (art. 218), with no
saving clause. The DB still prints it as in force. For that article this module formalizes the
text before the revocation.

## Articles formalized
[decreto]: 11, 12, 15. [anexo] = CIRS: 8, 12, 12-A, 13, 18, 20, 24, 27, 28, 30, 33, 38,
39, 40-A, 41, 45.

## Conventions
* Money in integer cents. Where a percentage or a proportion is involved the value is kept exact and the
  docstring states its unit (no rounding rule is given by these articles).
* Facts left to judgment are `Bool` fields whose names say what has to be established.
* IAS and RMMG are parameters (`ias`, `rmmg`, in cents); so are the tables left to portarias.
* Periods in months/years use `Law.LGT.Deadlines.addMonths/addYears` (Código Civil art. 279 c)).

## Readings
* [decreto] 12 n.º 2: "aumentados em 12,5 %, nos anos de 2016 e 2017" - one increase or one per year
  (`limitesQF_leituras`). The quotient articles it names have since been rewritten (the present arts. 68-A and
  69 no longer have the paragraphs it cites), so the rule is spent; it is encoded as enacted.
* 12 n.º 5 b): the cap of 2 375 EUR is applied separately to grants and to referees' compensations ("com este
  mesmo limite"); the shared-cap reading differs (`federacao_leituras`).
* 12 n.º 7: the cap of 6 IAS is attached to the second group (payments by the associações humanitárias); the
  reading that caps both groups differs (`bombeiros_leituras`).
* 12 n.º 10: the proof of attendance ("devem ... submeter") is read as a condition of the exclusion of n.º 9.
* 12-A n.º 1: the five years are counted from the year of becoming resident. The cap is on the income that enters the 50 % (`excluido12A`), not on the excluded half
  (`excluido12A_leituras`). The cap is the upper limit of the first bracket of art. 68.º-A, 250 000 EUR; the table
  is an image in the DB, but n.º 2 of that article states the limit.
* 13 n.º 5: "maiores" means aged 18 or more (Código Civil art. 130), so the "menor emancipado" is in neither
  a) nor b) (`menor_emancipado_fora`); CC art. 133 treats him "como se fosse maior" for legal capacity.
* 13 n.º 5 b), d): "rendimentos superiores ao valor da retribuição mínima mensal garantida" is taken literally:
  the year's income is compared with one monthly amount. The words support this: art. 72.º-A n.º 1 CIRS writes "o valor
  anual da retribuição mínima mensal garantida" when the yearly amount is meant. A practice that uses the yearly amount
  gives the other result (`limite_estudante_leitura_anual`).
* 33 n.º 5: "25 % das respetivas despesas" is applied expense by expense; the aggregate cap is at least as
  generous (`habitacao_leituras`).
* 41 n.º 8: "até à sua concorrência" caps the rent paid at the gross income of the housing leases.
* 45 n.º 3: "constante da matriz até aos dois anos anteriores à doação" is read as the value standing two
  years before the gift; for a property entered later that leaves no value (`n3_sem_valor`).

## Findings
* `capital_em_divida_vs_vida` (art. 27 n.ºs 1 and 3): n.º 1 bars payment of "qualquer capital em dívida", n.º 3
  sanctions payment of "qualquer capital em vida". Both paragraphs said "em vida" in DL 267/1991 art. 1 and DL 198/2001 art. 27;
  Lei 64-B/2011 art. 108 and Lei 73-A/2025 art. 71 write "em dívida" in n.º 1. Art. 92 n.º 3 c) CIRS starts the
  limitation period on payment of "qualquer capital em vida, antes de decorridos cinco anos" under insurance deducted
  in the terms of art. 27 n.º 1, so "em vida" is what n.º 1 must mean. The mismatch is a drafting slip; its effect (an insurance that
  guarantees capital during life within five years passes the test of n.º 1) exists only on the literal reading, and
  even then n.º 3 still requires a new return once such capital is paid.
* `limite_estudante_inalcancavel` (art. 12 n.º 9 with art. 13 n.º 5 b), d)): the student exclusion runs to 5 IAS
  but requires a dependant, and an adult able-bodied dependant may not earn more than one RMMG in the year.
  Whenever RMMG < 5 IAS the cap is never reached by that group, and one cent above the RMMG loses the whole
  exclusion (RMMG 920 EUR and IAS 537,13 EUR, the illustrative values of `Law.SegSocial.Desemprego`, are such a
  case). Depends on comparing the year's income with one monthly amount, as the words say, and on excluded income
  counting as "rendimentos" (art. 13 has no rule on it). If the RMMG is taken over the whole year and that is at
  least 5 IAS, the cap is reachable (`limite_estudante_leitura_anual`).

## Left out
[decreto] 15 n.ºs 1, 3, 4 (purpose, a duty of the Government to "ponderar", cross-references); 12 n.º 4 last
part and art. 13 n.º 11 (internal means of access); 18 n.º 3 (extension by reference to the CIRC); 33 n.º 2
(optional portaria); 39 n.º 1 (reference to the LGT). Penalties for breach are not in these articles.
-/

namespace Law.Acts.Lei_82_E_2014.P001
open Law
open Law.LGT.Deadlines (addMonths addYears)

/-- `omega` after unfolding the abbreviations `Cents` and `Rate`, which it does not see through. -/
local macro "omega_c" : tactic => `(tactic| ((try dsimp only [Cents, Rate] at *); omega))

/-! ## [decreto] art. 11: gains used to repay the home loan (2015-2020) -/

structure Alienacao11 where
  /-- the property is one to which art. 10.º n.º 5 CIRS applies (own and permanent home) -/
  imovelDoArt10n5 : Bool
  anoAlienacao : Nat
  /-- date of the loan contract -/
  dataEmprestimo : Date
  /-- the loan was taken to acquire the property now sold -/
  emprestimoParaOImovelAlienado : Bool
  /-- at the date of sale the taxpayer owns another dwelling -/
  outroImovelHabitacional : Bool
  valorRealizacao : Cents
  /-- part of the sale value used to repay that loan -/
  aplicado : Cents
  ganho : Cents

/-- Source: Lei 82-E/2014 [decreto] art. 11 n.º 1, n.º 3, n.º 4 (vigor 1900-01-01). When the special regime applies:
home sold in 2015-2020, loan for that home contracted by 2014-12-31, no other dwelling owned at the sale. -/
def regime11 (a : Alienacao11) : Bool :=
  a.imovelDoArt10n5 && a.emprestimoParaOImovelAlienado && !a.outroImovelHabitacional &&
  decide (2015 ≤ a.anoAlienacao ∧ a.anoAlienacao ≤ 2020) && decide (a.dataEmprestimo ≤ ⟨2014, 12, 31⟩)

/-- Source: Lei 82-E/2014 [decreto] art. 11 n.º 1, n.º 2 (vigor 1900-01-01). Excluded gain times the sale value: the
whole gain if all the sale value repays the loan, otherwise the proportional part `ganho * aplicado / valorRealizacao`. -/
def ganhoExcluido11 (a : Alienacao11) : Int :=
  if regime11 a then a.ganho * min a.aplicado a.valorRealizacao else 0

/-- The exclusion never exceeds the gain. -/
theorem ganho11_le (a : Alienacao11) (hg : 0 ≤ a.ganho) (hv : 0 ≤ a.valorRealizacao) :
    ganhoExcluido11 a ≤ a.ganho * a.valorRealizacao := by
  unfold ganhoExcluido11
  split
  · exact Int.mul_le_mul_of_nonneg_left (Int.min_le_right _ _) hg
  · exact Int.mul_nonneg hg hv

/-! ## [decreto] art. 12: divisors of the family quotient -/

inductive AlineaQF | a | b

/-- Source: Lei 82-E/2014 [decreto] art. 12 n.º 1 (vigor 1900-01-01). Divisor per dependant or ascendant, in hundredths,
that the quotient should have in 2016 and 2017: a) 0,4 and 0,5; b) 0,2 and 0,25. Other years: not covered. -/
def divisorQF (al : AlineaQF) (ano : Nat) : Option Nat :=
  match al, ano with
  | .a, 2016 => some 40
  | .a, 2017 => some 50
  | .b, 2016 => some 20
  | .b, 2017 => some 25
  | _, _ => none

/-- Source: Lei 82-E/2014 [decreto] art. 12 n.º 2 (vigor 1900-01-01). Limit of the quotient's effect after an increase of
12,5 % in 2016 and again in 2017. Unit: 10⁻⁶ of the unit of `lim`; `lim` is the limit in force before 2016. -/
def limiteQFCumulativo (lim : Cents) (ano : Nat) : Option Int :=
  if ano = 2016 then some (lim * 1125 * 1000) else if ano = 2017 then some (lim * 1125 * 1125) else none

/-- Source: Lei 82-E/2014 [decreto] art. 12 n.º 2 (vigor 1900-01-01). The other reading: a single increase of 12,5 %,
applicable in both years. Same unit. -/
def limiteQFUnico (lim : Cents) (ano : Nat) : Option Int :=
  if ano = 2016 ∨ ano = 2017 then some (lim * 1125 * 1000) else none

/-- The two readings agree for 2016 and differ for 2017 for every positive limit. -/
theorem limitesQF_leituras (lim : Cents) (h : 0 < lim) :
    limiteQFCumulativo lim 2016 = limiteQFUnico lim 2016 ∧
    limiteQFCumulativo lim 2017 ≠ limiteQFUnico lim 2017 := by
  constructor
  · simp [limiteQFCumulativo, limiteQFUnico]
  · simp [limiteQFCumulativo, limiteQFUnico]; omega_c

/-! ## Arts. 28 and 30 CIRS, [decreto] art. 15: simplified regime and accounting -/

/-- 200 000 EUR, the amount in art. 28 n.º 2 and art. 30 n.º 2. -/
def L28 : Cents := 20000000

/-- Source: Lei 82-E/2014 [anexo] art. 28 n.º 2 (vigor 2017-01-01). Entry: the simplified regime covers those whose
gross category B income in the immediately preceding period did not exceed 200 000 EUR. -/
def abrangido (anterior : Cents) : Bool := decide (anterior ≤ L28)

/-- Source: Lei 82-E/2014 [anexo] art. 28 n.º 6 (vigor 2017-01-01). Exit: the regime ceases only if the amount is exceeded
in two consecutive periods, or in a single one by more than 25 %; accounting then applies from the following period.
The arguments are the two periods that precede the one being classified. -/
def cessa (penultimo ultimo : Cents) : Bool :=
  decide ((L28 < penultimo ∧ L28 < ultimo) ∨ 125 * L28 < 100 * ultimo)

inductive Regime | simplificado | contabilidade
  deriving DecidableEq, Repr

/-- Source: Lei 82-E/2014 [anexo] art. 28 n.º 1, n.º 2, n.º 3, n.º 6 (vigor 2017-01-01). Regime of a period after the first:
accounting if opted for; a taxpayer already in the simplified regime stays until `cessa`; otherwise `abrangido` decides.
(Income imputed under art. 20.º is outside n.º 1.) -/
def regime28 (opcaoContabilidade eraSimplificado : Bool) (penultimo ultimo : Cents) : Regime :=
  if opcaoContabilidade then .contabilidade
  else if eraSimplificado then (if cessa penultimo ultimo then .contabilidade else .simplificado)
  else (if abrangido ultimo then .simplificado else .contabilidade)

/-- Source: Lei 82-E/2014 [anexo] art. 28 n.º 10 (vigor 2017-01-01). First period of activity: the annual income
estimated in the declaration of start of activity takes the place of the previous period's. -/
def regimeInicio (opcaoContabilidade : Bool) (estimadoAnual : Cents) : Regime :=
  if opcaoContabilidade then .contabilidade
  else if abrangido estimadoAnual then .simplificado else .contabilidade

/-- Source: Lei 82-E/2014 [anexo] art. 28 n.º 7 (vigor 2017-01-01). When the tax authority corrects the base values under
art. 39.º, the exit test of n.º 6 runs on the corrected values. -/
def cessaAposCorrecao (penDecl ultDecl : Cents) (penCorr ultCorr : Option Cents) : Bool :=
  cessa (penCorr.getD penDecl) (ultCorr.getD ultDecl)

/-- Where the option for accounting is made. -/
inductive MeioOpcao
  | inicioAtividade
  | declaracaoAlteracoes (data : Date)

/-- Source: Lei 82-E/2014 [anexo] art. 28 n.º 4 (vigor 2017-01-01). The option is timely in the declaration of start of
activity, or in a declaration of changes filed by the end of March of the year in which the method is to change (`ano`); the
paragraph sets no earliest date. -/
def opcaoTempestiva (ano : Nat) : MeioOpcao → Bool
  | .inicioAtividade => true
  | .declaracaoAlteracoes d => decide (d ≤ ⟨ano, 3, 31⟩)

/-- Source: Lei 82-E/2014 [anexo] art. 28 n.º 5 (vigor 2017-01-01). The option stays valid until a declaration of changes
is delivered; that declaration takes effect from its own year if delivered by the end of March. `alteracao` is the
declaration reversing the option, if any; the result is whether the option still governs year `ano` (for the year of
a late declaration it does; the paragraph does not say from when a late one works, read here as the next year). -/
def opcaoVigora (alteracao : Option Date) (ano : Nat) : Bool :=
  match alteracao with
  | none => true
  | some d => if d ≤ ⟨d.y, 3, 31⟩ then decide (ano < d.y) else decide (ano ≤ d.y)

/-- Source: Lei 82-E/2014 [anexo] art. 28 n.º 8 (vigor 2017-01-01). Yearly option for the rules of category A: all the
income comes from services to a single entity, and they are not services by a partner to a company under fiscal
transparency (CIRC art. 6.º n.º 1 b)). -/
def podeOptarCatA (servicosAUnicaEntidade socioDeSociedadeTransparente : Bool) : Bool :=
  servicosAUnicaEntidade && !socioDeSociedadeTransparente

inductive ModalidadeAL | moradia | apartamento | outra

/-- Source: Lei 82-E/2014 [anexo] art. 28 n.º 14 (vigor 2017-01-01). Yearly option for the rules of category F: local
accommodation in the form of "moradia" or "apartamento" only. -/
def podeOptarCatF : ModalidadeAL → Bool
  | .moradia | .apartamento => true
  | .outra => false

/-- Entry and exit use different thresholds: the regime depends on the taxpayer's history exactly when the last income is
above 200 000 EUR, not above 250 000 EUR, and the one before was not above 200 000 EUR. -/
theorem regime28_histerese (pen ult : Cents) :
    regime28 false true pen ult ≠ regime28 false false pen ult ↔
      (L28 < ult ∧ ult ≤ 25000000 ∧ pen ≤ L28) := by
  have hL : L28 = 20000000 := rfl
  by_cases h1 : (L28 < pen ∧ L28 < ult) ∨ 125 * L28 < 100 * ult <;> by_cases h2 : ult ≤ L28 <;>
    simp [regime28, cessa, abrangido, h1, h2] <;> omega_c

/-- Two consecutive periods that do not end the regime, the first of them not above 250 000 EUR, total at most
450 000 EUR, and the bound is reached: a taxpayer alternating 200 000 and 250 000 never leaves it. -/
theorem cessa_soma :
    (∀ pen ult : Cents, cessa pen ult = false → pen ≤ 25000000 → pen + ult ≤ 45000000) ∧
    cessa 20000000 25000000 = false ∧ cessa 25000000 20000000 = false := by
  refine ⟨fun pen ult h hp => ?_, by decide, by decide⟩
  have hL : L28 = 20000000 := rfl
  simp [cessa] at h
  omega_c

/-- Source: Lei 82-E/2014 [decreto] art. 15 n.º 2 (vigor 1900-01-01). Transitional option: taxpayers in the simplified
regime of category B may opt for organised accounting until the end of March 2015. -/
def opcaoTransitoria (enquadradoNoSimplificado : Bool) (d : Date) : Bool :=
  enquadradoNoSimplificado && decide (d ≤ ⟨2015, 3, 31⟩)

/-- The transitional deadline is the ordinary one of art. 28 n.º 4 b) for a change of method in 2015: on timing the
transitional rule adds nothing. -/
theorem opcaoTransitoria_eq_art28 (d : Date) :
    opcaoTransitoria true d = opcaoTempestiva 2015 (.declaracaoAlteracoes d) := by
  simp [opcaoTransitoria, opcaoTempestiva]

inductive RegrasAto | coeficientesSimplificado | regrasContabilidade
  deriving DecidableEq

/-- Source: Lei 82-E/2014 [anexo] art. 30 n.º 2 (vigor 1900-01-01). Isolated acts: coefficients of the simplified regime if
the gross income of the year is at most 200 000 EUR; above it, the rules for taxpayers with organised accounting. -/
def regrasAtoIsolado (rendimentoAnual : Cents) : RegrasAto :=
  if rendimentoAnual ≤ L28 then .coeficientesSimplificado else .regrasContabilidade

/-- Source: Lei 82-E/2014 [anexo] art. 30 n.º 1 (vigor 1900-01-01). Whether organised accounting must be kept for isolated
acts: never, even where n.º 2 b) applies the accounting rules. -/
def deveTerContabilidadeAtoIsolado (_rendimentoAnual : Cents) : Bool := false

/-! ## Art. 8: category F -/

/-- Amounts treated as rent (n.º 2). -/
inductive Renda
  /-- a) use of the property or part of it, and related services -/
  | cedenciaUso (v : Cents)
  /-- b) hire of machinery and furniture installed in the let property -/
  | maquinismosMobiliario (v : Cents)
  /-- c) sublease: rent received from the subtenant, rent paid to the landlord -/
  | sublocacao (recebida pagaAoSenhorio : Cents)
  /-- d) use of real property for special purposes, e.g. advertising -/
  | finsEspeciais (v : Cents)
  /-- e) use of common parts in horizontal property -/
  | partesComuns (v : Cents)
  /-- f) onerous creation of temporary real rights of enjoyment, even for life -/
  | direitoRealTemporario (v : Cents)
  /-- g) compensation for lost income of this category -/
  | indemnizacao (v : Cents)
  /-- h) contracts of "direito real de habitação duradoura" -/
  | habitacaoDuradoura (v : Cents)

/-- Source: Lei 82-E/2014 [anexo] art. 8 n.º 2 (vigor 2020-04-01). Amount treated as rent in each case; for a sublease only
the difference between rent received and rent paid. -/
def Renda.valor : Renda → Cents
  | .cedenciaUso v | .maquinismosMobiliario v | .finsEspeciais v | .partesComuns v
  | .direitoRealTemporario v | .indemnizacao v | .habitacaoDuradoura v => v
  | .sublocacao r p => r - p

/-- Source: Lei 82-E/2014 [anexo] art. 8 n.º 1 (vigor 2020-04-01). Category F income: the rents paid or made available to
the holder, unless the holder opts for category B. Each item carries whether it was paid or made available. -/
def rendimentoF (optouCategoriaB : Bool) (rs : List (Renda × Bool)) : Cents :=
  if optouCategoriaB then 0 else ((rs.filter (·.2)).map (·.1.valor)).sum

/-- What a property is made of, for n.º 3. -/
inductive Elemento
  | soloDelimitado
  | construcaoSemAutonomiaEconomica
  | edificioIncorporado
  | logradouroDoEdificio

def Elemento.rustico : Elemento → Bool
  | .soloDelimitado | .construcaoSemAutonomiaEconomica => true
  | _ => false

inductive Predio | rustico | urbano | misto
  deriving DecidableEq

/-- Source: Lei 82-E/2014 [anexo] art. 8 n.º 3 (vigor 2020-04-01). Rústico: delimited soil and constructions on it without
economic autonomy; urbano: building incorporated in the soil and the land serving it; misto: both parts. -/
def classifica (es : List Elemento) : Option Predio :=
  match es.any Elemento.rustico, es.any (!·.rustico) with
  | true, false => some .rustico
  | false, true => some .urbano
  | true, true => some .misto
  | false, false => none

/-- Source: Lei 82-E/2014 [anexo] art. 8 n.º 4 (vigor 2020-04-01). A movable asset counts as a construction once it has been
on the same site for a period of more than 12 months. -/
def bemMovelEConstrucao (assenteDesde hoje : Date) : Bool := decide (addMonths assenteDesde 12 < hoje)

/-- Payments under a contract of "direito real de habitação duradoura". -/
inductive PrestacaoDHD
  /-- monthly payment: date received, date made available -/
  | mensal (recebida disponibilizada : Option Date)
  /-- initial deposit: date the annual amount becomes income of the owner, date the owner deducts it for breach by the
  resident -/
  | caucao (constituiRendimento deduzidaPorIncumprimento : Option Date)

def maisCedo : Option Date → Option Date → Option Date
  | some a, some b => some (if a ≤ b then a else b)
  | some a, none => some a
  | none, b => b

/-- Source: Lei 82-E/2014 [anexo] art. 8 n.º 5 (vigor 2020-04-01). Date from which the income is taxable: a) monthly part, on
receipt or availability; b) deposit, when the annual amount becomes income or is deducted by the owner for breach.
`none`: not yet taxable. -/
def sujeicaoDHD : PrestacaoDHD → Option Date
  | .mensal r d => maisCedo r d
  | .caucao r d => maisCedo r d

/-! ## Art. 12: negative delimitation -/

inductive Prestacao12
  /-- compensation for bodily injury, illness or death, including pensions for military service, under art. 127.º of the
  Estatuto da Aposentação, and "pensões de preço de sangue" -/
  | indemnizacaoLesaoDoencaMorte
  /-- passing to the surviving spouse or partner of a disabled serviceman's pension (DL 240/98 art. 8.º) -/
  | transmissaoPensaoDeficienteMilitar
  | outra
  deriving DecidableEq

inductive Titulo12
  /-- a) State, regions, municipalities and their services, institutes and funds -/
  | estado
  /-- b) insurance contract, court decision or court-approved settlement -/
  | seguroDecisaoOuAcordoHomologado
  /-- e) mutual associations -/
  | associacaoMutualista
  | outro
  deriving DecidableEq

/-- Source: Lei 82-E/2014 [anexo] art. 12 n.º 1 (vigor 2026-01-01). Not subject to IRS: those benefits when paid by or under
one of a), b), e), except benefits of the regime of accidents at work in the public administration (DL 503/99). -/
def naoIncide_n1 (p : Prestacao12) (t : Titulo12) (doDL503_99 : Bool) : Bool :=
  decide (p ≠ .outra) && decide (t ≠ .outro) && !doDL503_99

/-- Source: Lei 82-E/2014 [anexo] art. 12 n.º 2 (vigor 2026-01-01). Literary, artistic or scientific prizes: outside IRS if no
copyright is assigned, they are awarded in a competition with a public notice defining the conditions, and entry is not
subject to restrictions unrelated to the nature of the prize. -/
def naoIncide_n2 (literarioArtisticoOuCientifico cedeDireitosAutor concursoComAnuncioPublico
    restricoesAlheiasANatureza : Bool) : Bool :=
  literarioArtisticoOuCientifico && !cedeDireitosAutor && concursoComAnuncioPublico && !restricoesAlheiasANatureza

/-- Source: Lei 82-E/2014 [anexo] art. 12 n.º 3 (vigor 2026-01-01). Income of entertainers and sportspeople is outside IRS
when it is taxed in IRC under CIRC art. 4.º n.º 3 d). -/
def naoIncide_n3 (profissionalEspetaculosOuDesportista tributadoEmIRC : Bool) : Bool :=
  profissionalEspetaculosOuDesportista && tributadoEmIRC

inductive Pagador12n4
  | centroRegionalSegurancaSocial
  | santaCasaMisericordiaLisboa
  | ipss (emArticulacaoComAqueles : Bool)
  | outro

/-- Source: Lei 82-E/2014 [anexo] art. 12 n.º 4 (vigor 2026-01-01). Amount outside IRS in foster care and support to the
elderly, disabled, children and young people: maintenance allowances in full, and extraordinary health and education
expenses up to what is necessary to cover them. The matching expenses are not costs in category B. -/
def naoIncide_n4 (p : Pagador12n4) (ambitoAcolhimentoOuApoio : Bool)
    (subsidioManutencao pagoParaDespesas despesasExtraordinarias : Cents) : Cents :=
  let ok := ambitoAcolhimentoOuApoio && match p with
    | .centroRegionalSegurancaSocial | .santaCasaMisericordiaLisboa => true
    | .ipss art => art
    | .outro => false
  if ok then subsidioManutencao + min pagoParaDespesas despesasExtraordinarias else 0

/-- Who awards a grant to a high-performance athlete or coach (n.º 5 a)). -/
inductive Atribuinte5a
  /-- Comité Olímpico or Paralímpico de Portugal, with whether it is under the "contrato-programa" of preparation for the
  Olympic, Paralympic or Deaflympic Games -/
  | comite (noContratoProgramaPreparacao : Bool)
  /-- the sport's federation, with whether it holds the "estatuto de utilidade pública desportiva" -/
  | federacao (utilidadePublicaDesportiva : Bool)
  | outro

/-- Source: Lei 82-E/2014 [anexo] art. 12 n.º 5 a) (vigor 2026-01-01). Grants to high-performance athletes and their coaches
(DL 273/2009): outside IRS without limit when awarded by one of the two committees under the preparation programme, or by
the federation holding the status. -/
def naoIncide_n5a (praticanteAltoRendimentoOuTreinador : Bool) (a : Atribuinte5a) : Bool :=
  praticanteAltoRendimentoOuTreinador && match a with
    | .comite programa => programa
    | .federacao upd => upd
    | .outro => false

/-- Source: Lei 82-E/2014 [anexo] art. 12 n.º 5 c) (vigor 2026-01-01). Prizes recognising sporting success are outside IRS without
limit when awarded under DL 272/2009 and Portaria 103/2014. -/
def naoIncide_n5c (premioPorExitoDesportivo nosTermosDL272_2009 : Bool) : Bool :=
  premioPorExitoDesportivo && nosTermosDL272_2009

/-- 2 375 EUR a year. -/
def limFederacao : Cents := 237500

/-- Source: Lei 82-E/2014 [anexo] art. 12 n.º 5 b) (vigor 2026-01-01). Amount outside IRS in the year: sports training grants
recognised by ministerial order, up to 2 375 EUR, and compensations for refereeing, "com este mesmo limite"; both paid by
a federation with the "estatuto de utilidade pública desportiva" to a non-professional (`federacaoUPD`, `naoProfissional`). -/
def naoIncide_n5b (federacaoUPD naoProfissional reconhecidaPorDespacho : Bool)
    (bolsa compensacaoArbitragem : Cents) : Cents :=
  if federacaoUPD && naoProfissional then
    (if reconhecidaPorDespacho then min bolsa limFederacao else 0) + min compensacaoArbitragem limFederacao
  else 0

/-- Source: Lei 82-E/2014 [anexo] art. 12 n.º 5 b) (vigor 2026-01-01). Other reading: one cap shared by the two. -/
def naoIncide_n5b_unico (federacaoUPD naoProfissional reconhecidaPorDespacho : Bool)
    (bolsa compensacaoArbitragem : Cents) : Cents :=
  if federacaoUPD && naoProfissional then
    min ((if reconhecidaPorDespacho then bolsa else 0) + compensacaoArbitragem) limFederacao
  else 0

/-- The readings differ exactly when both amounts are positive and together exceed 2 375 EUR. -/
theorem federacao_leituras (b c : Cents) (hb : 0 ≤ b) (hc : 0 ≤ c) :
    naoIncide_n5b true true true b c ≠ naoIncide_n5b_unico true true true b c ↔ (0 < b ∧ 0 < c ∧ limFederacao < b + c) := by
  simp only [naoIncide_n5b, naoIncide_n5b_unico, limFederacao, Bool.and_self, if_true]
  omega_c

/-- Source: Lei 82-E/2014 [anexo] art. 12 n.º 6 (vigor 2026-01-01). Gains from gifts or inheritances subject to stamp duty, or
expressly within a rule of negative delimitation of that tax, are outside IRS. -/
def naoIncide_n6 (transmissaoGratuitaSujeitaASelo delimitacaoNegativaDoSelo : Bool) : Bool :=
  transmissaoGratuitaSujeitaASelo || delimitacaoNegativaDoSelo

/-- Source: Lei 82-E/2014 [anexo] art. 12 n.º 7 (vigor 2026-01-01). Volunteer firefighters, per person and year: amounts made
available by ANPC, municipalities and intermunicipal communities for the forest fire and Serra da Estrela operations
are outside IRS in full; amounts from the associações humanitárias up to 6 times the IAS. -/
def naoIncide_n7 (ias dispositivos associacoes : Cents) : Cents := dispositivos + min associacoes (6 * ias)

/-- Source: Lei 82-E/2014 [anexo] art. 12 n.º 7 (vigor 2026-01-01). Other reading: the cap of 6 IAS covers both groups. -/
def naoIncide_n7_global (ias dispositivos associacoes : Cents) : Cents := min (dispositivos + associacoes) (6 * ias)

theorem bombeiros_leituras (ias d a : Cents) (hd : 0 ≤ d) :
    naoIncide_n7 ias d a ≠ naoIncide_n7_global ias d a ↔ (0 < d ∧ 6 * ias < d + a) := by
  simp only [naoIncide_n7, naoIncide_n7_global]
  omega_c

/-- Source: Lei 82-E/2014 [anexo] art. 12 n.º 8 (vigor 2026-01-01). Value received on the liquidation, revocation or extinction
of a fiduciary structure is outside IRS for beneficiaries who are not the persons who set it up. -/
def naoIncide_n8 (resultaDeExtincaoDeEstruturaFiduciaria beneficiario constituinte : Bool) : Bool :=
  resultaDeExtincaoDeEstruturaFiduciaria && beneficiario && !constituinte

/-- Source: Lei 82-E/2014 [anexo] art. 12 n.º 10 (vigor 2026-01-01). Proof of school attendance for tax year `ano` is timely if
submitted on the Portal das Finanças by the last day of February of the following year. -/
def provaFrequenciaTempestiva (ano : Nat) (submetida : Option Date) : Bool :=
  match submetida with
  | none => false
  | some d => decide (d ≤ ⟨ano + 1, 2, Date.daysInMonth (ano + 1) 2⟩)

/-- Source: Lei 82-E/2014 [anexo] art. 12 n.º 9, n.º 10 (vigor 2026-01-01). Student's excluded income: category A income from an
employment contract plus category B income from service contracts (isolated acts included), up to a global 5 IAS a year,
if the student is a dependant under art. 13.º, attends a recognised school, and the proof was submitted in time. -/
def excluidoEstudante (ias : Cents) (dependente frequentaEnsinoReconhecido : Bool) (ano : Nat)
    (prova : Option Date) (contratoTrabalho prestacaoServicos : Cents) : Cents :=
  if dependente && frequentaEnsinoReconhecido && provaFrequenciaTempestiva ano prova
  then min (contratoTrabalho + prestacaoServicos) (5 * ias) else 0

/-- A unit producing energy from renewable sources: self-consumption (surplus sold) or small production. -/
structure UnidadeEnergia where
  /-- self-consumption unit selling its surplus (a), or small production unit (b) -/
  autoconsumoOuPequenaProducao : Bool
  fonteRenovavel : Bool
  /-- installed power, watts -/
  potenciaW : Nat
  rendimentoAnual : Cents

/-- Source: Lei 82-E/2014 [anexo] art. 12 n.º 11 (vigor 2026-01-01). Excluded: the year's income from selling surplus
self-consumption energy or the energy of small production units, renewable and up to 1 MW installed, with a limit of
1 000 EUR for all of it. -/
def excluidoEnergia (us : List UnidadeEnergia) : Cents :=
  min ((us.filter fun u => u.autoconsumoOuPequenaProducao && u.fonteRenovavel &&
    decide (u.potenciaW ≤ 1000000)).map (·.rendimentoAnual)).sum 100000

/-! ## Art. 12-A: former residents -/

/-- Source: Lei 82-E/2014 [anexo] art. 12-A n.º 1, n.º 2 (vigor 2024-01-01). Who qualifies, with `r` the year of becoming
resident and `res y` "was considered resident in year y": resident from `r` up to 2026; not in any of the five previous
years; resident in some period before those; tax situation in order; never applied as "residente não habitual". -/
structure Qualifica12A (res : Nat → Prop) (r : Nat) (situacaoRegularizada pediuRNH : Bool) : Prop where
  tornaSeResidente : res r
  ate2026 : r ≤ 2026
  naoResidente5 : ∀ y, y < r → r ≤ y + 5 → ¬ res y
  residenteAntes : ∃ y, y + 5 < r ∧ res y
  regularizada : situacaoRegularizada = true
  semRNH : pediuRNH = false

/-- Source: Lei 82-E/2014 [anexo] art. 12-A n.º 1 (vigor 2024-01-01). The benefit lasts 5 years, counted from the year of
becoming resident (the article does not say when they start). -/
def periodo12A (r ano : Nat) : Bool := decide (r ≤ ano ∧ ano < r + 5)

/-- Upper limit of the first bracket of art. 68.º-A n.º 1: 250 000 EUR. -/
def limite12A : Cents := 25000000

/-- Source: Lei 82-E/2014 [anexo] art. 12-A n.º 1 (vigor 2024-01-01). Excluded from tax, in halves of a cent: 50 % of the
employment, business and professional income, counting that income up to the limit. -/
def excluido12A (rendimentoAB : Cents) : Int := min rendimentoAB limite12A

/-- Source: Lei 82-E/2014 [anexo] art. 12-A n.º 1 (vigor 2024-01-01). Other reading: the limit applies to the excluded half.
Same unit. -/
def excluido12A_altern (rendimentoAB : Cents) : Int := min rendimentoAB (2 * limite12A)

/-- `limite12A` is the upper limit of the first taxed bracket of the schedule in `Law.IRS.Rates`. -/
theorem limite12A_rates : (limite12A, 2500) ∈ Law.IRS.art68A.brackets := by decide

/-- The readings differ exactly above 250 000 EUR; the difference is at most 125 000 EUR of excluded income. -/
theorem excluido12A_leituras (x : Cents) :
    (excluido12A x ≠ excluido12A_altern x ↔ limite12A < x) ∧
    excluido12A_altern x - excluido12A x ≤ 2 * 12500000 := by
  simp only [excluido12A, excluido12A_altern, limite12A]
  omega_c

/-- A person can qualify on two returns, but the second is at least six years after the first, so the two five-year
periods never overlap. -/
theorem periodos12A_disjuntos {res : Nat → Prop} {r₁ r₂ : Nat} {a b a' b' : Bool}
    (h₁ : Qualifica12A res r₁ a b) (h₂ : Qualifica12A res r₂ a' b') (h : r₁ < r₂) (ano : Nat) :
    ¬ (periodo12A r₁ ano = true ∧ periodo12A r₂ ano = true) := by
  have : ¬ r₂ ≤ r₁ + 5 := fun hc => h₂.naoResidente5 r₁ h hc h₁.tornaSeResidente
  simp [periodo12A]
  omega_c

/-! ## Art. 13: taxpayer, household, dependants -/

/-- Source: Lei 82-E/2014 [anexo] art. 13 n.º 1 (vigor 2022-06-28). Individuals subject to IRS: residents, and non-residents
who obtain income in Portuguese territory. -/
def sujeitoIRS (residente obtemRendimentosCa : Bool) : Bool := residente || obtemRendimentosCa

/-- Source: Lei 82-E/2014 [anexo] art. 13 n.º 2, n.º 3 (vigor 2022-06-28). Income on which tax is assessed for a couple:
separately on each one unless they opt for joint taxation, then on the sum of the household's income. Dependants'
income is kept apart because n.º 2 reserves the rules on it (art. 59.º n.º 1). -/
def basesTributacao (opcaoConjunta : Bool) (conjuge1 conjuge2 dependentes : Cents) : List Cents :=
  if opcaoConjunta then [conjuge1 + conjuge2 + dependentes] else [conjuge1, conjuge2]

/-- Situation of the person or persons who head a household. -/
inductive Direcao
  /-- a) spouses not judicially separated, or unmarried partners -/
  | conjugesOuUnidosDeFacto
  /-- b) each spouse or former spouse after judicial separation, or after the marriage is declared null, annulled or
  dissolved -/
  | separadoOuExConjuge
  /-- c) unmarried father or mother -/
  | progenitorSolteiro
  /-- d) unmarried adopter -/
  | adotanteSolteiro
  | outra
  deriving DecidableEq

/-- Source: Lei 82-E/2014 [anexo] art. 13 n.º 4 (vigor 2022-06-28). Number of heads of the household in each case of a) to d)
(the household adds their dependants); `none`: the situation is not one of those listed. -/
def titularesAgregado : Direcao → Option Nat
  | .conjugesOuUnidosDeFacto => some 2
  | .separadoOuExConjuge | .progenitorSolteiro | .adotanteSolteiro => some 1
  | .outra => none

inductive Vinculo
  | filhoAdotadoOuEnteado
  /-- under guardianship now -/
  | sujeitoATutela
  /-- adult who was under the guardianship of a head of the household until coming of age -/
  | tuteladoAteMaioridade
  /-- "afilhado civil", with whether he was under such guardianship until coming of age -/
  | afilhadoCivil (tuteladoAteMaioridade : Bool)
  deriving DecidableEq

/-- Facts on the last day of the tax year (n.º 8). -/
structure Pessoa where
  vinculo : Vinculo
  idade : Nat
  emancipado : Bool
  /-- unfit for work and for providing for himself -/
  inapto : Bool
  rendimentoAnual : Cents
  /-- identified by tax number in the return -/
  nifNaDeclaracao : Bool

/-- "Maior": 18 or more (Código Civil art. 130). -/
def Pessoa.maior (p : Pessoa) : Bool := decide (18 ≤ p.idade)

def Pessoa.foiTutelado (p : Pessoa) : Bool :=
  match p.vinculo with
  | .tuteladoAteMaioridade | .afilhadoCivil true => true
  | _ => false

/-- Source: Lei 82-E/2014 [anexo] art. 13 n.º 5 a) (vigor 2022-06-28). Children, adoptees and stepchildren who are minors and
not emancipated, and minors under guardianship. -/
def dependente_a (p : Pessoa) : Bool :=
  !p.maior && ((decide (p.vinculo = .filhoAdotadoOuEnteado) && !p.emancipado) || decide (p.vinculo = .sujeitoATutela))

/-- Source: Lei 82-E/2014 [anexo] art. 13 n.º 5 b) (vigor 2022-06-28). Adult children, adoptees, stepchildren and persons who
were under guardianship until coming of age: not over 25, and income of the year not above the RMMG. -/
def dependente_b (rmmg : Cents) (p : Pessoa) : Bool :=
  p.maior && (decide (p.vinculo = .filhoAdotadoOuEnteado) || p.foiTutelado) &&
  decide (p.idade ≤ 25) && decide (p.rendimentoAnual ≤ rmmg)

/-- Source: Lei 82-E/2014 [anexo] art. 13 n.º 5 c) (vigor 2022-06-28). Adult children, adoptees, stepchildren and persons under
guardianship who are unfit for work and for providing for themselves: no age or income test. -/
def dependente_c (p : Pessoa) : Bool :=
  p.maior && (decide (p.vinculo = .filhoAdotadoOuEnteado) || decide (p.vinculo = .sujeitoATutela)) && p.inapto

/-- Source: Lei 82-E/2014 [anexo] art. 13 n.º 5 d) (vigor 2022-06-28). "Afilhados civis" who were under guardianship until
coming of age: not over 25, income of the year not above the RMMG. -/
def dependente_d (rmmg : Cents) (p : Pessoa) : Bool :=
  p.maior && decide (p.vinculo = .afilhadoCivil true) && decide (p.idade ≤ 25) && decide (p.rendimentoAnual ≤ rmmg)

/-- Source: Lei 82-E/2014 [anexo] art. 13 n.º 5, n.º 8 (vigor 2022-06-28). Dependant: identified by tax number in the return
and within one of a) to d) on the last day of the year. -/
def dependente (rmmg : Cents) (p : Pessoa) : Bool :=
  p.nifNaDeclaracao && (dependente_a p || dependente_b rmmg p || dependente_c p || dependente_d rmmg p)

/-- Paragraph d) adds nobody: whoever meets it already meets the second group of b). -/
theorem d_contida_em_b (rmmg : Cents) (p : Pessoa) (h : dependente_d rmmg p = true) :
    dependente_b rmmg p = true := by
  simp [dependente_d] at h
  simp [dependente_b, Pessoa.foiTutelado, h]

/-- An emancipated son or daughter under 18 is in none of the cases, whatever the income. -/
theorem menor_emancipado_fora (rmmg : Cents) (p : Pessoa) (hv : p.vinculo = .filhoAdotadoOuEnteado)
    (he : p.emancipado = true) (hm : p.idade < 18) : dependente rmmg p = false := by
  have : p.maior = false := by simp [Pessoa.maior]; omega_c
  simp [dependente, dependente_a, dependente_b, dependente_c, dependente_d, this, hv, he]

/-- Source: Lei 82-E/2014 [anexo] art. 13 n.º 6 (vigor 2022-06-28). Being a dependant does not stop a person from being taxed
autonomously, except the minors of n.º 5 a) when the administration of their income does not belong wholly to them. -/
def podeTributacaoAutonoma (p : Pessoa) (administraTotalmenteOsRendimentos : Bool) : Bool :=
  !(dependente_a p && !administraTotalmenteOsRendimentos)

/-- Source: Lei 82-E/2014 [anexo] art. 13 n.º 7 (vigor 2022-06-28). A person may not be in more than one household, nor be an
autonomous taxpayer while in one. (Arts. 22.º n.º 8, 59.º n.º 1 and 78.º n.ºs 9 and 10 are reserved: they split income
and deductions, not membership.) -/
def enquadramentoValido (agregadosQueIntegra : Nat) (sujeitoPassivoAutonomo : Bool) : Bool :=
  decide (agregadosQueIntegra ≤ 1) && !(decide (agregadosQueIntegra = 1) && sujeitoPassivoAutonomo)

inductive Progenitor | um | outro
  deriving DecidableEq

/-- Source: Lei 82-E/2014 [anexo] art. 13 n.º 9 (vigor 2022-06-28). Household of a dependant whose parental responsibilities are
exercised in common by taxpayers of different households: a) that of the residence set in the regulation of those
responsibilities; b) if none was set (or the habitual residence cannot be established), that of the taxpayer with whom
the dependant shares the tax domicile on the last day of the year. -/
def agregadoDoDependente (residenciaRegulada domicilioFiscalComum : Option Progenitor) : Option Progenitor :=
  match residenciaRegulada with
  | some p => some p
  | none => domicilioFiscalComum

/-- Source: Lei 82-E/2014 [anexo] art. 13 n.º 10 (vigor 2022-06-28). Such dependants may be included in the returns of both
taxpayers, for allocation of income and deductions, whichever household they belong to. -/
def podeConstarDaDeclaracao (responsabilidadesEmComumSemAgregadoComum : Bool) (agregado : Option Progenitor)
    (p : Progenitor) : Bool :=
  responsabilidadesEmComumSemAgregadoComum || decide (agregado = some p)

/-- Evidence offered against the presumption of n.º 12 (n.º 13). -/
inductive ProvaHPP
  | nenhuma
  /-- a) the own and permanent home is another property, identified by a number -/
  | noutroImovel (id : Nat)
  /-- b) has no own and permanent home -/
  | naoDispoe

/-- Source: Lei 82-E/2014 [anexo] art. 13 n.º 12, n.º 13, n.º 14, n.º 15 (vigor 2022-06-28). Own and permanent home: presumed to be the tax
domicile; the taxpayer may prove at any time, by any lawful means, that it is elsewhere or that he has none; the proof
falls if the tax authority shows it to be untrue. -/
def habitacaoPermanente (domicilioFiscal : Nat) (prova : ProvaHPP) (atDemonstraFalsidade : Bool) : Option Nat :=
  if atDemonstraFalsidade then some domicilioFiscal
  else match prova with
    | .nenhuma => some domicilioFiscal
    | .noutroImovel i => some i
    | .naoDispoe => none

/-! ### The student exclusion meets the income test for dependants -/

/-- An adult, able-bodied dependant has income of at most one RMMG in the year; so if RMMG < 5 IAS the excluded amount of
art. 12 n.º 9 is always strictly below its cap of 5 IAS. `a`, `b` are part of the student's income. -/
theorem limite_estudante_inalcancavel (ias rmmg : Cents) (hr : rmmg < 5 * ias) (p : Pessoa)
    (hm : 18 ≤ p.idade) (hi : p.inapto = false) (freq : Bool) (ano : Nat) (prova : Option Date) (a b : Cents)
    (hab : a + b ≤ p.rendimentoAnual) (hias : 0 < ias) :
    excluidoEstudante ias (dependente rmmg p) freq ano prova a b < 5 * ias := by
  unfold excluidoEstudante
  split
  · rename_i h
    have hma : p.maior = true := by simp [Pessoa.maior, hm]
    simp [dependente, dependente_a, dependente_b, dependente_c, dependente_d, hma, hi] at h
    have : p.rendimentoAnual ≤ rmmg := by
      rcases h.1.1.2 with h | h <;> exact h.2
    omega_c
  · omega_c

/-- What the previous theorem depends on: if "retribuição mínima mensal garantida" is read as a yearly amount `lim` of at least
5 IAS (the monthly wage over the year), the cap is reached by a 20-year-old student earning 5 IAS. -/
theorem limite_estudante_leitura_anual (ias lim : Cents) (h : 5 * ias ≤ lim) :
    excluidoEstudante ias (dependente lim ⟨.filhoAdotadoOuEnteado, 20, false, false, 5 * ias, true⟩) true 2026
      (some ⟨2027, 2, 28⟩) (5 * ias) 0 = 5 * ias := by
  have ht : provaFrequenciaTempestiva 2026 (some ⟨2027, 2, 28⟩) = true := by decide
  simp [excluidoEstudante, dependente, dependente_b, Pessoa.maior, ht, h]

/-- The cliff: with the proof in time, a 20-year-old student earning exactly the RMMG has it all excluded (RMMG ≤ 5 IAS);
one cent more and nothing is. -/
theorem estudante_degrau (ias rmmg : Cents) (hr : rmmg ≤ 5 * ias) :
    let p : Cents → Pessoa := fun x => ⟨.filhoAdotadoOuEnteado, 20, false, false, x, true⟩
    let exc : Cents → Cents := fun x =>
      excluidoEstudante ias (dependente rmmg (p x)) true 2026 (some ⟨2027, 2, 28⟩) x 0
    exc rmmg = rmmg ∧ exc (rmmg + 1) = 0 := by
  have ht : provaFrequenciaTempestiva 2026 (some ⟨2027, 2, 28⟩) = true := by decide
  have h1 : ¬ (rmmg + 1 ≤ rmmg) := by omega_c
  simp [excluidoEstudante, dependente, dependente_a, dependente_b, dependente_c, dependente_d, Pessoa.maior,
    Pessoa.foiTutelado, ht, h1]
  omega_c

/-! ## Art. 18: income obtained in Portuguese territory -/

/-- Links of the paying entity with Portuguese territory. -/
structure Entidade where
  residencia : Bool
  sede : Bool
  direcaoEfetiva : Bool
  /-- permanent establishment there to which the payment must be attributed -/
  estabelecimentoEstavelImputavel : Bool

/-- "residência, sede, direção efetiva ou estabelecimento estável a que deva imputar-se o pagamento" -/
def Entidade.ligada (e : Entidade) : Bool :=
  e.residencia || e.sede || e.direcaoEfetiva || e.estabelecimentoEstavelImputavel

/-- Composition of the value of a stake on one day before the transfer. -/
structure Composicao where
  /-- days before the transfer -/
  diasAntes : Nat
  valorTotal : Cents
  /-- part resulting, directly or indirectly, from real property in Portuguese territory -/
  imoveisPT : Cents
  /-- part of `imoveisPT` used in a farming, industrial or commercial activity other than buying and selling real property -/
  imoveisPTAfetos : Cents

/-- At some moment in the previous 365 days, more than 50 % of the value came from `f`. -/
def mais50em365 (f : Composicao → Cents) (h : List Composicao) : Bool :=
  h.any fun c => decide (1 ≤ c.diasAntes ∧ c.diasAntes ≤ 365) && decide (c.valorTotal < 2 * f c)

inductive Rendimento18
  /-- a) employment -/
  | trabalhoDependente (exercidoEmPT : Bool) (devedor : Entidade)
  /-- b) members of statutory bodies -/
  | orgaosEstatutarios (devedor : Entidade)
  /-- c) work on board ships and aircraft -/
  | bordo (entidadePatronal : Entidade)
  /-- d) intellectual or industrial property, know-how, use of equipment, technical assistance -/
  | propriedadeIntelectualEquipamentoAssistencia (constituiRendimentoPredial : Bool) (devedor : Entidade)
  /-- e) business attributable to a permanent establishment -/
  | empresarial (imputavelAEstabelecimentoEmPT : Bool)
  /-- f) other professional activities and services -/
  | servicos (realizadosOuUtilizadosEmPT transportesTelecomOuFinanceiras : Bool) (devedor : Entidade)
  /-- g) other income from capital -/
  | capitais (devedor : Entidade)
  /-- h) real property, including gains -/
  | imoveis (situadosEmPT : Bool)
  /-- i) gains on shares, partition value treated as a gain, and other securities -/
  | valoresMobiliarios (emitente : Entidade) (pagamentoImputavelAEstabelecimentoEmPT : Bool)
  /-- j) goods of art. 10.º n.º 1 c) -/
  | bensArt10c (registoOuFormalidadeEmPT : Bool)
  /-- l) pensions -/
  | pensao (devedor : Entidade)
  /-- m) isolated acts -/
  | atoIsolado (praticadoEmPT : Bool)
  /-- n) patrimonial increments not covered by the previous paragraphs, including derivatives -/
  | incrementoResidual (bensDireitosOuSituacoesEmPT derivado : Bool) (devedor : Entidade)
  /-- o) entertainers and sportspeople, even if the income is attributed to someone else -/
  | espetaculosDesporto (exercidoEmPT : Bool)
  /-- p) stakes in entities not covered by i) -/
  | partesCapitalImobiliarias (hist : List Composicao)
  /-- q) rights over a fiduciary structure -/
  | direitosEstruturaFiduciaria (hist : List Composicao)

/-- Source: Lei 82-E/2014 [anexo] art. 18 n.º 1 (vigor 2022-06-28). When income of each kind is obtained in Portuguese
territory. Permanent establishment does not count in c); in i) the issuer's seat or effective management counts, or the
attribution of the payment to an establishment there; p) and q) need more than 50 % of the value from Portuguese real
property at any moment of the previous 365 days, and only p) leaves out property used in another business. -/
def obtidoEmPT : Rendimento18 → Bool
  | .trabalhoDependente ex e => ex || e.ligada
  | .orgaosEstatutarios e => e.ligada
  | .bordo e => e.residencia || e.sede || e.direcaoEfetiva
  | .propriedadeIntelectualEquipamentoAssistencia predial e => !predial && e.ligada
  | .empresarial imp => imp
  | .servicos ru ttf e => ru && !ttf && e.ligada
  | .capitais e => e.ligada
  | .imoveis s => s
  | .valoresMobiliarios e imp => e.sede || e.direcaoEfetiva || imp
  | .bensArt10c r => r
  | .pensao e => e.ligada
  | .atoIsolado p => p
  | .incrementoResidual s der e => s || (der && e.ligada)
  | .espetaculosDesporto ex => ex
  | .partesCapitalImobiliarias h => mais50em365 (fun c => c.imoveisPT - c.imoveisPTAfetos) h
  | .direitosEstruturaFiduciaria h => mais50em365 (·.imoveisPT) h

/-- Source: Lei 82-E/2014 [anexo] art. 18 n.º 2 (vigor 2022-06-28). Permanent establishment: any fixed installation or permanent
representation through which one of the activities of art. 3.º is carried on. -/
def estabelecimentoEstavel (instalacaoFixa representacaoPermanente exerceAtividadeArt3 : Bool) : Bool :=
  (instalacaoFixa || representacaoPermanente) && exerceAtividadeArt3

/-- With the same assets, a stake caught by p) is always caught by q) when held through a fiduciary structure. -/
theorem p_implica_q (h : List Composicao) (hn : ∀ c ∈ h, 0 ≤ c.imoveisPTAfetos)
    (hp : obtidoEmPT (.partesCapitalImobiliarias h) = true) :
    obtidoEmPT (.direitosEstruturaFiduciaria h) = true := by
  simp only [obtidoEmPT, mais50em365, List.any_eq_true, Bool.and_eq_true, decide_eq_true_eq] at *
  obtain ⟨c, hc, hd, hv⟩ := hp
  exact ⟨c, hc, hd, by have := hn c hc; omega_c⟩

/-- The converse fails: value wholly from a hotel operated in Portugal is caught through a fiduciary structure (q) and not
through a company (p), because only p) has the exception for property used in a business. -/
theorem q_nao_implica_p :
    obtidoEmPT (.direitosEstruturaFiduciaria [⟨1, 100, 100, 100⟩]) = true ∧
    obtidoEmPT (.partesCapitalImobiliarias [⟨1, 100, 100, 100⟩]) = false := by decide

/-! ## Art. 20: special imputation -/

/-- Source: Lei 82-E/2014 [anexo] art. 20 n.º 1, n.º 2 (vigor 2024-06-29). Income of an individual partner of an entity of CIRC
art. 6.º: the imputed amount, or the advances on profits paid or made available in the year when higher. It enters
category B as net income. -/
def imputacaoTransparencia (imputado adiantamentos : Cents) : Cents := max imputado adiantamentos

/-- Source: Lei 82-E/2014 [anexo] art. 20 n.º 5 (vigor 2024-06-29). What later imputations must be adjusted for so that nothing is
taxed twice: the part of the year's taxed amount that exceeds the imputation, i.e. profit taxed in advance. -/
def excessoAAjustar (imputado adiantamentos : Cents) : Cents := imputacaoTransparencia imputado adiantamentos - imputado

/-- Source: Lei 82-E/2014 [anexo] art. 20 n.º 3 (vigor 2024-06-29). Whether profits of a non-resident entity are income of the
taxpayer: he is resident, the entity is subject to a clearly more favourable regime, and he holds, directly or
indirectly (also through an agent, fiduciary or intermediary), at least 25 % of the capital, of the votes, or of the
rights to income or assets. Percentages in milli-percent; CIRC art. 66.º sets the remaining terms (`condicoesArt66`). -/
def imputaEntidadeNaoResidente (residente regimeMaisFavoravel condicoesArt66 : Bool)
    (capital votos direitosRendimentosOuPatrimonio : Rate) : Bool :=
  residente && regimeMaisFavoravel && condicoesArt66 &&
  (decide (25000 ≤ capital) || decide (25000 ≤ votos) || decide (25000 ≤ direitosRendimentosOuPatrimonio))

inductive Categoria | B | E | G
  deriving DecidableEq

/-- Source: Lei 82-E/2014 [anexo] art. 20 n.º 4 (vigor 2024-06-29). Those profits enter as net income in category B if the stake is
assigned to a business or professional activity, in category E otherwise. -/
def categoriaImputacao (afetoAAtividade : Bool) : Categoria := if afetoAAtividade then .B else .E

/-- Source: Lei 82-E/2014 [anexo] art. 20 n.º 6 (vigor 2024-06-29). Mandatory social protection contributions deductible from the
income of n.º 2: those proven to be borne by the taxpayer who practises through a company under fiscal transparency, if
not deducted on another ground. -/
def contribuicoesDedutiveis (exerceViaSociedadeTransparente comprovadas deduzidasAOutroTitulo : Bool)
    (contribuicoes : Cents) : Cents :=
  if exerceViaSociedadeTransparente && comprovadas && !deduzidasAOutroTitulo then contribuicoes else 0

/-! ## Art. 24: income in kind -/

/-- Values available for the successive rules of n.º 1; `none` when that source gives none. -/
structure Equivalencia where
  precoTabeladoOficial : Option Cents
  cotacaoOficialCompra : Option Cents
  /-- the income is in goods ("géneros") -/
  generos : Bool
  bolsaMercadoriasLisboa : Option Cents
  /-- average price of the year, or of the last one fixed, in the municipal price list -/
  precoMedioEstivaCamararia : Option Cents
  precosHomologosINE : Option Cents
  valorMercadoConcorrencia : Cents

/-- Source: Lei 82-E/2014 [anexo] art. 24 n.º 1 (vigor 2023-01-01). Money value of income in kind (crypto-assets included): the
first available of a) official price, b) official purchase quotation, c) for goods, Lisbon exchange quotation and, failing
that, the average municipal price, d) INE prices of similar goods or services, e) market value. -/
def equivalenciaPecuniaria (e : Equivalencia) : Cents :=
  (e.precoTabeladoOficial
    <|> e.cotacaoOficialCompra
    <|> (if e.generos then e.bolsaMercadoriasLisboa <|> e.precoMedioEstivaCamararia else none)
    <|> e.precosHomologosINE).getD e.valorMercadoConcorrencia

/-- Source: Lei 82-E/2014 [anexo] art. 24 n.º 2 (vigor 2023-01-01). Value of the use of a dwelling, in thirds of a cent: a) the
rent borne in place of the beneficiary; b) without rent, the "renda condicionada" up to one third of the beneficiary's
total pay; c) in every case not above the housing allowance fixed by law for the situation, if there is one. -/
def valorUsoHabitacao3 (rendaSuportada : Option Cents) (rendaCondicionada remuneracoes : Cents)
    (subsidioResidencia : Option Cents) : Int :=
  let v := match rendaSuportada with
    | some r => 3 * r
    | none => min (3 * rendaCondicionada) remuneracoes
  match subsidioResidencia with
  | some s => min v (3 * s)
  | none => v

/-- Source: Lei 82-E/2014 [anexo] art. 24 n.º 2 (vigor 2023-01-01). Income in kind from the dwelling, in thirds of a cent: value of
the use less what the beneficiary pays for it. -/
def rendimentoHabitacao3 (rendaSuportada : Option Cents) (rendaCondicionada remuneracoes : Cents)
    (subsidioResidencia : Option Cents) (pago : Cents) : Int :=
  valorUsoHabitacao3 rendaSuportada rendaCondicionada remuneracoes subsidioResidencia - 3 * pago

/-- Source: Lei 82-E/2014 [anexo] art. 24 n.º 3 a) (vigor 2023-01-01). Reference rate, in tenths of a milli-percent: 1) the one
published yearly by portaria; 2) failing that, 70 % of the minimum bid rate of the ECB main refinancing operations (or
the rate fixed by law as equivalent) on the first working day of the year. -/
def taxaReferencia10 (portaria : Option Rate) (taxaBCE : Rate) : Int :=
  match portaria with
  | some t => 10 * t
  | none => 7 * taxaBCE

/-- Source: Lei 82-E/2014 [anexo] art. 24 n.º 3 a) (vigor 2023-01-01). Income of the year from an employer's loan free of interest
or at a reduced rate, in 10⁻⁶ cent: capital at the reference rate less capital at the rate borne by the employee. -/
def rendimentoEmprestimo (capital : Cents) (portaria : Option Rate) (taxaBCE taxaBeneficiario : Rate) : Int :=
  capital * taxaReferencia10 portaria taxaBCE - capital * (10 * taxaBeneficiario)

/-- Source: Lei 82-E/2014 [anexo] art. 24 n.º 3 b) (vigor 2023-01-01). Loan by another entity: the income is the part of the
interest borne by the employer. -/
def rendimentoEmprestimoTerceiro (_jurosTotais jurosSuportadosPelaEntidadePatronal : Cents) : Cents :=
  jurosSuportadosPelaEntidadePatronal

/-- Positive difference. -/
def difPos (a b : Cents) : Cents := max 0 (a - b)

/-- Conditions of n.º 4 e), all imposed by the employer. -/
structure PlanoRestricao where
  naoAquisicaoNemRegistoAFavorDoTrabalhador : Bool
  impossibilidadeDeDisporOuOnerar : Bool
  /-- a restriction period that excludes from the plan those whose relationship ends, at least on the employer's
  initiative with just cause -/
  periodoRestricaoComExclusao : Bool

/-- Source: Lei 82-E/2014 [anexo] art. 24 n.º 4 e) (vigor 2023-01-01). Plans deferred to the end of the restriction period: the
three conditions are cumulative (other rights, such as dividends, may already have been acquired). -/
def diferidoAteInvestidura (p : PlanoRestricao) : Bool :=
  p.naoAquisicaoNemRegistoAFavorDoTrabalhador && p.impossibilidadeDeDisporOuOnerar && p.periodoRestricaoComExclusao

/-- Facts giving rise to a gain under n.º 4; each constructor is also the moment the gain is obtained. -/
inductive Facto24
  /-- a) exercise of the option or equivalent right -/
  | exercicioOpcao (valorBem precoExercicio pagoPelaOpcao : Cents)
  /-- b) subscription: general price (`none` if there are no other subscribers), market value, price paid by the employee,
  price paid for the right -/
  | subscricao (precoGeral : Option Cents) (valorMercado precoTrabalhador pagoPeloDireito : Cents)
  /-- c) disposal, cash settlement or waiver of options or rights -/
  | alienacaoOuRenuncia (recebido pago : Cents)
  /-- d) repurchase by the employer: price received, market value, and, if the price had been fixed beforehand, the value
  already taken into account under a), b) or e) -/
  | recompra (recebido valorMercado : Cents) (fixadoPreviamente : Option Cents)
  /-- e) end of the restriction period, full vesting of the rights -/
  | fimRestricao (valorMercadoNoFim pago : Cents)

/-- Source: Lei 82-E/2014 [anexo] art. 24 n.º 4 (vigor 2023-01-01). Gain from option, subscription and share plans: a positive
difference in each of the five cases. -/
def ganho24 : Facto24 → Cents
  | .exercicioOpcao v k p => difPos v (k + p)
  | .subscricao g vm k p => difPos (g.getD vm) (k + p)
  | .alienacaoOuRenuncia r p => difPos r p
  | .recompra r vm fix => difPos r (fix.getD vm)
  | .fimRestricao vm p => difPos vm p

/-- Exercise followed by repurchase at a price fixed beforehand taxes the whole profit once: the value taken into account
at exercise is the base of the second gain. (With a loss at either stage the total taxed is larger than the profit.) -/
theorem exercicio_recompra (v k p s vm : Cents) :
    s - (k + p) ≤ ganho24 (.exercicioOpcao v k p) + ganho24 (.recompra s vm (some v)) ∧
    (k + p ≤ v → v ≤ s →
      ganho24 (.exercicioOpcao v k p) + ganho24 (.recompra s vm (some v)) = s - (k + p)) := by
  simp only [ganho24, difPos, Option.getD_some]
  omega_c

/-- Source: Lei 82-E/2014 [anexo] art. 24 n.º 7 (vigor 2023-01-01). Market value of a vehicle, in 10⁻⁵ cent: acquisition value less
that value times the accumulated depreciation coefficient of the portaria's table (milli-percent). -/
def valorMercadoViatura (aquisicao : Cents) (coefDesvalorizacao : Rate) : Int :=
  aquisicao * 100000 - aquisicao * coefDesvalorizacao

/-- Source: Lei 82-E/2014 [anexo] art. 24 n.º 5 (vigor 2023-01-01). Annual income from the use of a car granted by the employer:
0,75 % of its market value on 1 January of the year, times the months of use. Unit: 10⁻⁵ of the unit of the value. -/
def usoViatura (valorMercado1Jan : Int) (mesesUtilizacao : Nat) : Int := valorMercado1Jan * 750 * mesesUtilizacao

/-- Source: Lei 82-E/2014 [anexo] art. 24 n.º 6 (vigor 2023-01-01). Income when the employee or board member acquires the car: the
positive difference between market value and the sum of the annual incomes already taxed for its use and the price paid.
All amounts in one unit. -/
def aquisicaoViatura (valorMercado : Int) (rendimentosUsoTributados : List Int) (precoPago : Int) : Int :=
  max 0 (valorMercado - (rendimentosUsoTributados.sum + precoPago))

/-- A full year of use is 9 % of the market value, the maximum for a year. -/
theorem usoViatura_max (v : Int) (hv : 0 ≤ v) (m : Nat) (hm : m ≤ 12) : usoViatura v m ≤ 9000 * v := by
  have h : v * 750 * (m : Int) ≤ v * 750 * 12 := Int.mul_le_mul_of_nonneg_left (by omega_c) (by omega_c)
  simp only [usoViatura]
  omega_c

/-! ## Art. 27: physically demanding professions -/

inductive Profissao | praticanteDesportivo | mineiro | pescador | outra

/-- Source: Lei 82-E/2014 [anexo] art. 27 n.º 2 (vigor 2026-01-01). "Profissões de desgaste rápido": sportspeople as defined in the
relevant regulation, miners, fishermen. -/
def desgasteRapido : Profissao → Bool
  | .outra => false
  | _ => true

inductive Risco
  | morte | invalidez | lesaoDesportiva
  /-- old-age retirement or retirement supplement, with the age from which the benefit is guaranteed -/
  | reformaOuComplementoPorVelhice (idadeGarantida : Nat)
  | outro

/-- "após os 55 anos de idade" is read as from the 55th birthday. -/
def Risco.admitido : Risco → Bool
  | .morte | .invalidez | .lesaoDesportiva => true
  | .reformaOuComplementoPorVelhice i => decide (55 ≤ i)
  | .outro => false

inductive Seguro27
  | doenca
  | acidentesPessoais
  | vida (riscos : List Risco)

/-- Life insurance may cover only the listed risks. -/
def Seguro27.admitido : Seguro27 → Bool
  | .doenca | .acidentesPessoais => true
  | .vida rs => !rs.isEmpty && rs.all Risco.admitido

/-- Capital paid or payable under the policy in its first five years. -/
structure Capital5Anos where
  /-- the policy guarantees, or there was, payment of "capital em dívida" -/
  emDivida : Bool
  /-- the policy guarantees payment of "capital em vida" -/
  garanteEmVida : Bool
  /-- "capital em vida" was in fact paid -/
  pagoEmVida : Bool

/-- Source: Lei 82-E/2014 [anexo] art. 27 n.º 1, n.º 4 (vigor 2026-01-01). Conditions of the premium: listed profession, admitted
insurance (contributions to mutual associations likewise), and no guarantee or payment of "capital em dívida", as n.º 1
is worded, in the first five years. -/
def premioDedutivel (p : Profissao) (s : Seguro27) (k : Capital5Anos) : Bool :=
  desgasteRapido p && s.admitido && !k.emDivida

/-- Source: Lei 82-E/2014 [anexo] art. 27 n.º 1 (vigor 2026-01-01). Deduction: the amounts spent, up to the income and up to 5 times
the IAS. -/
def deducao27 (ias rendimento despendido : Cents) (p : Profissao) (s : Seguro27) (k : Capital5Anos) : Cents :=
  if premioDedutivel p s k then min despendido (min (max 0 rendimento) (5 * ias)) else 0

/-- Source: Lei 82-E/2014 [anexo] art. 27 n.º 3 (vigor 2026-01-01). If any "capital em vida" is paid in the first five years, art. 60.º
n.º 2 applies: the return is due in the 30 days following the event. Last day, if any. -/
def prazoDeclaracao27 (pagamentoEmVida : Option Date) : Option Date := pagamentoEmVida.map (·.addDays 30)

/-- **Finding.** The condition of n.º 1 does not look at "capital em vida", the event that n.º 3 sanctions: a policy that
guarantees and pays capital during life in the first five years passes n.º 1 as worded. -/
theorem capital_em_divida_vs_vida (p : Profissao) (s : Seguro27) (hp : desgasteRapido p = true)
    (hs : s.admitido = true) : premioDedutivel p s ⟨false, true, true⟩ = true := by
  simp [premioDedutivel, hp, hs]

/-! ## Art. 33: expenses not deductible in category B -/

/-- Source: Lei 82-E/2014 [anexo] art. 33 n.º 1 (vigor 2017-01-01). Payments to the holder of category B income himself (pay, travel
allowances, use of own car in the activity, meal allowances, other remuneration) are not deductible. Deductible part. -/
def dedutivelPagoAoProprio (_remuneracao _ajudasCusto _viaturaPropria _refeicao _outras : Cents) : Cents := 0

/-- Home expenses for which n.º 5 sets a limit (cents). -/
structure DespesasCasa where
  amortizacoesOuRendas : Cents
  energia : Cents
  agua : Cents
  telefoneFixo : Cents

def DespesasCasa.total (d : DespesasCasa) : Cents := d.amortizacoesOuRendas + d.energia + d.agua + d.telefoneFixo

/-- Deductible expense in hundredths of a cent: the amount connected with the activity, up to 25 % of the proven expense. -/
def ate25 (conexa comprovada : Cents) : Int := min (100 * conexa) (25 * comprovada)

/-- Source: Lei 82-E/2014 [anexo] art. 33 n.º 5 (vigor 2017-01-01). Part of the home used for the activity: expenses connected with
it in depreciation or rent, energy, water and fixed telephone are deductible up to 25 % of the respective proven
expenses (each expense against its own). Hundredths of a cent. -/
def encargosCasa (conexas comprovadas : DespesasCasa) : Int :=
  ate25 conexas.amortizacoesOuRendas comprovadas.amortizacoesOuRendas + ate25 conexas.energia comprovadas.energia +
  ate25 conexas.agua comprovadas.agua + ate25 conexas.telefoneFixo comprovadas.telefoneFixo

/-- Source: Lei 82-E/2014 [anexo] art. 33 n.º 5 (vigor 2017-01-01). Other reading: one limit of 25 % on the sum of the expenses. -/
def encargosCasaGlobal (conexas comprovadas : DespesasCasa) : Int := ate25 conexas.total comprovadas.total

theorem habitacao_leituras (c d : DespesasCasa) : encargosCasa c d ≤ encargosCasaGlobal c d := by
  simp only [encargosCasa, encargosCasaGlobal, ate25, DespesasCasa.total]
  omega_c

/-- Source: Lei 82-E/2014 [anexo] art. 33 n.º 6 (vigor 2017-01-01). Activity carried on together with other professionals: share of an
expense, as numerator and denominator, by the respective use or, without data for that, in proportion to gross income.
Each pair is (own, total of all). -/
def rateio (encargo : Cents) (utilizacao : Option (Int × Int)) (rendimentoBruto : Int × Int) : Int × Int :=
  let (proprio, total) := utilizacao.getD rendimentoBruto
  (encargo * proprio, total)

/-- Source: Lei 82-E/2014 [anexo] art. 33 n.º 9 (vigor 2017-01-01). Payments to persons resident outside Portugal under a regime of LGT
art. 63.º-D n.º 1 or 5, or made to accounts in institutions resident there, are deductible only if the taxpayer proves
both that the operations were real and that they are not abnormal or exaggerated. -/
def dedutivelRegimeFavoravel (beneficiarioEmRegimeFavoravel contaEmInstituicaoAiResidente : Bool)
    (provaOperacaoReal provaNaoAnormalNemExagerado : Bool) : Bool :=
  !(beneficiarioEmRegimeFavoravel || contaEmInstituicaoAiResidente) ||
  (provaOperacaoReal && provaNaoAnormalNemExagerado)

/-! ## Art. 38: transfer of a sole trader's business to a company -/

inductive LocalSociedade
  /-- seat and effective management in Portuguese territory -/
  | portugal (sede direcaoEfetiva : Bool)
  /-- resident in another EU member state -/
  | outroEstadoUE
  /-- resident in the EEA, with whether tax information is exchanged -/
  | eee (intercambioInformacoes : Bool)
  | outro

structure Entrada38 where
  totalidadeDoPatrimonioAfeto : Bool
  sociedade : LocalSociedade
  /-- foreign company: the assets are assigned to its permanent establishment in Portugal and count towards the profit
  attributable to it -/
  afetoAEstabelecimentoEmPT : Bool
  /-- share of the capital held by the transferor afterwards (milli-percent) -/
  participacao : Rate
  atividadeSubstancialmenteIdentica : Bool
  /-- c) assets and liabilities taken at the values recorded in the individual's books -/
  valoresContabilisticosMantidos : Bool
  /-- d) shares received valued at the net value of the assets and liabilities transferred -/
  partesPeloValorLiquido : Bool
  /-- e) the company's undertaking to respect CIRC art. 86.º, attached to the individual's return -/
  declaracaoArt86Junta : Bool
  /-- n.º 2: the assets include some whose gains were deferred under art. 10.º n.º 3 b) -/
  bensComGanhosDiferidos : Bool

/-- Source: Lei 82-E/2014 [anexo] art. 38 n.º 1 a) (vigor 2016-08-02). Condition on the company. -/
def sociedadeElegivel (e : Entrada38) : Bool :=
  match e.sociedade with
  | .portugal s d => s && d
  | .outroEstadoUE => e.afetoAEstabelecimentoEmPT
  | .eee i => i && e.afetoAEstabelecimentoEmPT
  | .outro => false

/-- Source: Lei 82-E/2014 [anexo] art. 38 n.º 1, n.º 2 (vigor 2016-08-02). No taxable result from paying up capital with the whole business
when all of a) to e) hold (transferor with at least 50 % and substantially the same activity) and no asset carries a
deferred gain. -/
def neutralidade38 (e : Entrada38) : Bool :=
  e.totalidadeDoPatrimonioAfeto && sociedadeElegivel e && decide (50000 ≤ e.participacao) &&
  e.atividadeSubstancialmenteIdentica && e.valoresContabilisticosMantidos && e.partesPeloValorLiquido &&
  e.declaracaoArt86Junta && !e.bensComGanhosDiferidos

/-- Source: Lei 82-E/2014 [anexo] art. 38 n.º 1 d) (vigor 2016-08-02). Tax value of the shares received, for their later transfer. -/
def valorPartesRecebidas (ativo passivo : Cents) : Cents := ativo - passivo

/-- Source: Lei 82-E/2014 [anexo] art. 38 n.º 3 (vigor 2016-08-02). Gains on the onerous transfer of those shares: net income of category B
before five years have passed since the contribution (they end at 24:00 of the fifth anniversary, Código Civil art.
279.º c)); afterwards the rule no longer applies and they are ordinary
capital gains (category G, art. 10.º n.º 1 b)). -/
def categoriaGanhoPartes (entrada alienacao : Date) : Categoria :=
  if alienacao ≤ addYears entrada 5 then .B else .G

/-! ## Art. 39: indirect methods -/

/-- Source: Lei 82-E/2014 [anexo] art. 39 n.º 3 (vigor 1900-01-01). Period that may be set to regularise or show the accounts: at least 5
and at most 30 days. -/
def prazoRegularizacaoValido (dias : Nat) : Bool := decide (5 ≤ dias ∧ dias ≤ 30)

/-- Source: Lei 82-E/2014 [anexo] art. 39 n.º 2 (vigor 1900-01-01). Late accounts or books, or failure to show them at once, lead to
indirect methods on day `hoje` only once the period set (from `inicio`, its first day not counted) has passed and the
obligation is still not met. Days are day numbers (`Date.toDays`). The penalty for the breach is independent (n.º 3). -/
def metodosIndiretosPorAtraso (inicio dias hoje : Nat) (cumpridaEm : Option Nat) : Bool :=
  prazoRegularizacaoValido dias && decide (inicio + dias < hoje) &&
  match cumpridaEm with
  | none => true
  | some d => decide (hoje < d)

/-- No indirect assessment on this ground before the sixth day after the period starts. -/
theorem indiretos_minimo (i n h : Nat) (c : Option Nat) (hm : metodosIndiretosPorAtraso i n h c = true) :
    i + 6 ≤ h := by
  simp [metodosIndiretosPorAtraso, prazoRegularizacaoValido] at hm
  omega_c

/-! ## Art. 40-A: economic double taxation -/

inductive Lucro40A
  /-- n.º 1 and 2: profits of a legal person; the second flag is the seat or effective management in Portugal -/
  | lucros (sujeitaENaoIsentaIRC sedeOuDirecaoEfetivaPT beneficiarioResidente : Bool)
  /-- n.º 3: income of the associate in an "associação à quota" or "em participação" -/
  | associacao (sujeitaENaoIsentaIRC sedeOuDirecaoEfetivaPT beneficiarioResidente efetivamenteTributados : Bool)
  /-- n.º 3: value attributed on redemption of shares without capital reduction -/
  | amortizacaoSemReducao (sujeitaENaoIsentaIRC sedeOuDirecaoEfetivaPT beneficiarioResidente : Bool)
  /-- n.º 4 and 5: entity resident in another EU state -/
  | entidadeUE (cumpreArt2Diretiva2011_96 provaAutenticadaPelasAutoridades : Bool)
  /-- n.º 4 and 5: entity resident in an EEA state -/
  | entidadeEEE (cooperacaoAdministrativaEquivalente cumpreArt2Diretiva2011_96
      provaAutenticadaPelasAutoridades : Bool)

/-- Source: Lei 82-E/2014 [anexo] art. 40-A n.º 1, n.º 2, n.º 3, n.º 4, n.º 5 (vigor 1900-01-01). When profits count for only half. The
entity is subject to and not exempt from IRC, has its seat or effective management in Portugal, and the beneficiary
resides there; or it is an EU or cooperating EEA entity meeting art. 2.º of Directive 2011/96/EU, proven by a
declaration authenticated by its tax authorities. -/
def elegivel40A : Lucro40A → Bool
  | .lucros i s r => i && s && r
  | .associacao i s r t => i && s && r && t
  | .amortizacaoSemReducao i s r => i && s && r
  | .entidadeUE c p => c && p
  | .entidadeEEE a c p => a && c && p

/-- Source: Lei 82-E/2014 [anexo] art. 40-A n.º 1 (vigor 1900-01-01). Amount aggregated with the other income when the taxpayer opts for
aggregation, in 10⁻⁵ cent: 50 % of the value if eligible, the whole value otherwise. Without the option: nothing. -/
def englobado40A (opcaoEnglobamento : Bool) (l : Lucro40A) (valor : Cents) : Int :=
  if opcaoEnglobamento then scaled valor (if elegivel40A l then 50000 else 100000) else 0

/-- Half of the highest marginal rate, solidarity surcharge included (arts. 68.º and 68.º-A as encoded in `Law.IRS.Rates`),
is below the 28 % flat rate of art. 71.º n.º 1: on an eligible dividend alone, at the margin, aggregation always costs
less. (The option brings in the whole category, art. 22.º n.º 5, so the overall result may differ.) -/
theorem metade_taxa_maxima_abaixo_28 : Law.IRS.art68.top + Law.IRS.art68A.top < 2 * 28000 := by decide

/-! ## Art. 41: deductions from rental income -/

inductive Gasto41
  /-- any other expense, rent insurance included -/
  | geral
  /-- n.º 2: charge the co-owner must bear by law -/
  | condominio
  /-- n.º 5: IMI or stamp duty, with whether the property's income is taxed in the year of payment -/
  | imiOuSelo (rendimentoTributadoNesseAno : Bool)
  | financeiro
  | depreciacao
  | mobiliarioEletrodomesticosConfortoDecoracao
  | adicionalIMI

/-- Source: Lei 82-E/2014 [anexo] art. 41 n.º 1, n.º 2, n.º 5 (vigor 2024-09-11). Kinds of expense that can be deducted. -/
def Gasto41.dedutivel : Gasto41 → Bool
  | .geral | .condominio => true
  | .imiOuSelo t => t
  | .financeiro | .depreciacao | .mobiliarioEletrodomesticosConfortoDecoracao | .adicionalIMI => false

structure Despesa41 where
  tipo : Gasto41
  valor : Cents
  /-- actually borne and paid by the taxpayer -/
  suportadaEPaga : Bool
  /-- incurred to obtain or guarantee the income (for n.º 2, borne by legal duty) -/
  paraObterOuGarantir : Bool
  documentada : Bool

/-- Source: Lei 82-E/2014 [anexo] art. 41 n.º 1, n.º 6, n.º 9 (vigor 2024-09-11). Deduction for one property or part of it: the documented
expenses of a deductible kind, borne and paid to obtain or guarantee the income; nothing for a sublease. -/
def deducoes41 (sublocacao : Bool) (ds : List Despesa41) : Cents :=
  if sublocacao then 0
  else ((ds.filter fun d => d.tipo.dedutivel && d.suportadaEPaga && d.paraObterOuGarantir && d.documentada).map
    (·.valor)).sum

/-- Source: Lei 82-E/2014 [anexo] art. 41 n.º 3 (vigor 2024-09-11). More than one unit of the same building: share of a condominium charge
for one unit by its permillage in the constitutive title. `permilagens` are those of all the units the charge is for: the
taxpayer's own if it is what he pays for them, all (adding to 1000) if it is the whole building's. The result is a
numerator and a denominator. -/
def encargoPorPermilagem (encargo : Cents) (permilagem : Int) (permilagens : List Int) : Int × Int :=
  (encargo * permilagem, permilagens.sum)

/-- Source: Lei 82-E/2014 [anexo] art. 41 n.º 4 (vigor 2024-09-11). Letting an independent part of a building: share of the charge by tax
value or, failing that, by usable area. Pairs are (part, whole); result is numerator and denominator. -/
def encargoDaParte (encargo : Cents) (vpt : Option (Int × Int)) (areaUtilizavel : Int × Int) : Int × Int :=
  let (parte, todo) := vpt.getD areaUtilizavel
  (encargo * parte, todo)

/-- Source: Lei 82-E/2014 [anexo] art. 41 n.º 7, n.º 9 (vigor 2024-09-11). Expense before the lease starts: deductible if it is for conservation
and maintenance works, documented, borne and paid in the 24 months before the start, and the property was not used
meanwhile for anything other than letting. -/
def gastoPrevioDedutivel (pagoEm inicioArrendamento : Date)
    (obrasConservacaoManutencao outraUtilizacaoEntretanto documentado : Bool) : Bool :=
  obrasConservacaoManutencao && !outraUtilizacaoEntretanto && documentado &&
  decide (pagoEm < inicioArrendamento) && decide (inicioArrendamento ≤ addMonths pagoEm 24)

structure MudancaHabitacao where
  /-- months the let property was, before the lease, the own and permanent home of the taxpayer or of his household (by
  tax domicile) -/
  mesesHabitacaoPropria : Nat
  /-- the taxpayer moved his own and permanent home, shown by tax domicile -/
  alterouHabitacao : Bool
  /-- distance between the new home and the let property, metres -/
  distanciaM : Nat
  ambosContratosRegistados : Bool
  /-- the income comes from a housing lease -/
  arrendamentoHabitacional : Bool
  documentado : Bool

/-- Source: Lei 82-E/2014 [anexo] art. 41 n.º 8, n.º 9 (vigor 2024-09-11). Rent paid for the taxpayer's own home, deductible from gross income of
housing leases up to that income, if the let property was his (or his household's) home for at least 12 months, he moved
more than 100 km away, and both leases are registered on the Portal das Finanças. -/
def deducaoRendaPropria (rendasBrutas rendaPaga : Cents) (m : MudancaHabitacao) : Cents :=
  if m.arrendamentoHabitacional && m.alterouHabitacao && m.ambosContratosRegistados && m.documentado &&
    decide (12 ≤ m.mesesHabitacaoPropria) && decide (100000 < m.distanciaM)
  then min rendaPaga rendasBrutas else 0

/-! ## Art. 45: acquisition value of assets received for free -/

/-- Entries in the property register: date and tax value, oldest first. -/
abbrev Matriz := List (Date × Cents)

/-- Value standing on date `d`. -/
def vigenteEm (m : Matriz) (d : Date) : Option Cents := ((m.filter fun e => decide (e.1 ≤ d)).getLast?).map (·.2)

/-- The date `n` years earlier (29 February becomes 28 when needed). -/
def anosAntes (t : Date) (n : Nat) : Date := ⟨t.y - n, t.m, min t.d (Date.daysInMonth (t.y - n) t.m)⟩

inductive Aquisicao45
  /-- n.º 1 a): value taken for the assessment of stamp duty -/
  | seloLiquidado (valorConsiderado : Cents)
  /-- n.º 1 b): no stamp duty was due; value that would have been its base -/
  | seloNaoDevido (valorQueServiria : Cents)
  /-- n.º 3 a): gift exempt under art. 6.º e) of the stamp duty code, real rights over real property -/
  | doacaoIsentaImovel (matriz : Matriz) (doacao : Date)
  /-- n.º 3 b): the same for securities; `base d` is the value that would be the stamp duty base on `d` -/
  | doacaoIsentaValoresMobiliarios (base : Date → Cents) (doacao : Date)

/-- Source: Lei 82-E/2014 [anexo] art. 45 n.º 1, n.º 3 (vigor 2022-06-28). Acquisition value of assets received for free: the stamp duty value,
or the one that would serve as base; for gifts exempt as between spouses, partners, ascendants and descendants, the
register value (real property) or stamp duty base (securities) as it stood two years before the gift. -/
def valorAquisicaoGratuita : Aquisicao45 → Option Cents
  | .seloLiquidado v | .seloNaoDevido v => some v
  | .doacaoIsentaImovel m d => vigenteEm m (anosAntes d 2)
  | .doacaoIsentaValoresMobiliarios b d => some (b (anosAntes d 2))

/-- A revaluation entered in the two years before an exempt gift does not change the acquisition value. -/
theorem reavaliacao_recente_irrelevante (m : Matriz) (d e : Date) (v : Cents) (h : anosAntes d 2 < e) :
    valorAquisicaoGratuita (.doacaoIsentaImovel (m ++ [(e, v)]) d) =
      valorAquisicaoGratuita (.doacaoIsentaImovel m d) := by
  have h' : ¬ e ≤ anosAntes d 2 := by
    intro hc
    have h1 : (anosAntes d 2).key < e.key := h
    have h2 : e.key ≤ (anosAntes d 2).key := hc
    omega_c
  simp [valorAquisicaoGratuita, vigenteEm, List.filter_append, h']

/-- A property first entered in the register less than two years before the gift has no value under this reading. -/
theorem n3_sem_valor (d e : Date) (v : Cents) (h : anosAntes d 2 < e) :
    valorAquisicaoGratuita (.doacaoIsentaImovel [(e, v)] d) = none :=
  reavaliacao_recente_irrelevante [] d e v h

end Law.Acts.Lei_82_E_2014.P001
