import Law.Common

/-!
# Portaria 176-B/2024 (Regulamento do sistema de incentivos «Flexibilidade da Rede e Armazenamento»), part 7

## Articles formalized
Anexo: 2 (decidable definitions: incentive effect, firm in difficulty, single undertaking, start of works, PME /
non-PME, unrelated third parties and control), 3 (territory, 180 M€ total, 30 M€ per beneficiary and project, 20 %
maximum rate), 5 (beneficiary eligibility, incl. the 20 % of 500 MW capacity ceiling), 6 (typology: battery storage of
at least 1 MVA and 2 h, linked to a renewable producer above 1 MVA, 75 % renewable absorption, injection cap, DNSH
exclusions), 7 (minimum maturity, priority of licensed producers, start of works after submission, 6-month start of
execution), 8 (operation eligibility), 9 (eligible expenses; 15 % cap on public funding of b) and c)),
13 (majority deliberation, classification up to the budget, clarification deadline of up to 10 working days),
16 (beneficiary obligations: 6-month start, 30-day repayment, 5 / 3-year maintenance, prohibited changes, resolution),
18 (de minimis: 300 000 € per single undertaking over three years).
Triaged: none.

## Modelling choices and readings
* Money in cents, rates in milli-percent (`Law.Common`). Power in kVA / kW, capacity in kW, durations in minutes.
* Amounts at a rate are kept exact in units of 10⁻⁵ cent (`scaled`); the Regulamento says nothing about rounding.
* Month deadlines (7 n.º 5, 16 n.º 1 b)) keep the day number, clamped to the end of the target month; the last day is
  included. Year periods (16 n.º 1 n)) add calendar years. 16 n.º 1 h) "30 dias" is read as consecutive days.
* "Em data anterior" (2 b)) and "após a submissão" (7 n.º 4) are compared at date granularity, so a start of works on
  the submission day fails both; 7 n.º 1 only excludes a start "antes da data de submissão", so a same-day start passes
  the maturity test but not the incentive effect (`mesmo_dia_maturidade_sem_efeito_incentivo`). Note only: the
  stricter 2 b) / 7 n.º 4 govern.
* 2 n.º 1 d) i) and ii) both use one input `perdaLiquida`: the amount by which accumulated losses exceed reserves and
  other own-funds items; "mais de metade do capital" is `2 * perdaLiquida > capital`. d) v) "nos últimos dois anos" is
  read as both conditions holding in each of the two years; ratios are inputs in thousandths (7,5 = 7500, 1,0 = 1000).
  The text writes "EBTIDA" (typo for EBITDA), harmless.
* 2 n.º 1 i): a PME must both meet Recomendação 2003/361/CE and hold the electronic certification of DL 372/2007, so a
  firm of PME size without certification is a "Não PME ou grande empresa" (2 h)) and gets the 5-year maintenance of
  16 n.º 1 n) (`sem_certificacao_cinco_anos`) and is exposed to d) v). Reading note.
* 2 n.º 1 e) "maioria" is more than 50 %; relations through intermediaries are a chain of direct relations.
* 6 n.º 1: storage needs "pelo menos 1 MVA" (≥ 1000 kVA) but the producer "superior a 1MVA" (> 1000 kVA)
  (`fronteira_1MVA`). Note only.
* 6 n.º 4 a) iii) excepts from a) the CELE fossil assets whose projected emissions are "não inferiores" to the
  benchmarks, but b) excludes exactly those CELE assets, so the exception never changes the outcome
  (`dnsh_excecao_a_iii_inoperante`). n.º 5 (assets "não significativamente inferiores" must explain) suggests "inferiores"
  was meant in a) iii). Kept as a note, not a finding: art. 6 n.º 1 makes only battery storage linked to renewable
  producers eligible, so no fossil asset can be decided by the exception in this Regulamento.
* 7 n.º 5 and 16 n.º 1 b) both set a 6-month start of execution; 7 counts from the "termo de aceitação", 16 from the
  "contrato de financiamento" (read as the same instrument, 13 n.º 7), and only 16 admits accepted force majeure
  (`prazo_inicio_leituras_diferem`). Read as 16 b) qualifying 7 n.º 5; note.
* 7 n.º 2–3 with 13 n.º 5: the ranking by anexo ii is an input (ordered lists of requested support). Licensed projects
  are served first, in order, while they fit the budget; TRC projects are considered only if the licensed ones do not
  exhaust the 180 M€ total of 3 n.º 2. "Até ao limite orçamental" is read as stopping at the first project that does not
  fit (`prefixoNoLimite`). Ties (13 n.º 6) are broken by the lottery, i.e. by the input order.
* 9 n.º 2: with the 20 % rate of 3 n.º 5 applied uniformly, the 15 % cap on funding b) + c) binds only when
  b) + c) exceed three times a) (`limite15_vincula_iff`).
* 16 n.º 1 p) cites "alínea d) do artigo 2.º" for «gases de origem renovável» and "n.º 6 do artigo 10.º"; art. 2 d) is
  "Empresa em dificuldade" and art. 10 (read from the DB: a list of non-eligible expenses) has no numbered paragraphs.
  A copy-over from another regulation; renewable-gas projects are not eligible here (art. 6), so the clause is dead.
  Note only; encoded as a Bool obligation.
* Judgement calls ("adequado", "equilibrada" per anexo i, aviso requirements, DNSH compliance) are `Bool` inputs.

## Findings
None.

## Left out
Descriptive definitions in art. 2 (a, c, f); the anexo i financial-situation test and the anexo ii scoring grid
(inputs); the content of the aviso; the conditions for charging from the RESP (6 n.º 2 c), second part).
-/

namespace Law.Acts.Portaria_176_B_2024.P007

open Law

/-! ## Helpers -/

/-- Earlier of two dates. -/
def dmin (a b : Date) : Date := if a ≤ b then a else b

/-- Earlier of two optional dates (absent events are ignored). -/
def optMin : Option Date → Option Date → Option Date
  | none, b => b
  | a, none => a
  | some a, some b => some (dmin a b)

/-- `k` months later, same day number clamped to the end of the month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let n := (t.m - 1) + k
  let y := t.y + n / 12
  let m := n % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Same day and month, `k` years later. -/
def addYears (t : Date) (k : Nat) : Date := { t with y := t.y + k }

/-- Sum of a list of amounts. -/
def total : List Int → Int
  | [] => 0
  | x :: xs => x + total xs

/-! ## Art. 2 — definitions -/

/-- Source: Portaria 176-B/2024 [anexo] art. 2 n.º 1 b) (vigor 1900-01-01). Incentive effect: application filed on a
date before the start of works. -/
def efeitoIncentivo (candidatura inicioTrabalhos : Date) : Bool := decide (candidatura < inicioTrabalhos)

/-- Dated events of an investment. Land purchase, licences and feasibility studies are deliberately not fields: they
are not a start of works. -/
structure EventosInvestimento where
  aquisicaoEstabelecimento : Bool
  inicioConstrucao : Option Date
  compromissoFirme : Option Date
  dataAquisicaoAtivos : Option Date
  deriving Repr

/-- Source: Portaria 176-B/2024 [anexo] art. 2 n.º 1 g) (vigor 1900-01-01). Start of works: the earlier of the start
of construction and the first firm / irreversible commitment; for acquisitions, the acquisition of the assets. -/
def inicioTrabalhos (e : EventosInvestimento) : Option Date :=
  if e.aquisicaoEstabelecimento then e.dataAquisicaoAtivos
  else optMin e.inicioConstrucao e.compromissoFirme

inductive TipoSociedade where
  | responsabilidadeLimitada | responsabilidadeIlimitada | outra
  deriving DecidableEq, Repr

structure SituacaoEmpresa where
  tipo : TipoSociedade
  pme : Bool
  idadeAnos : Nat
  capital : Cents
  perdaLiquida : Cents
  insolvencia : Bool
  auxilioEmergenciaPorReembolsar : Bool
  planoReestruturacaoEmCurso : Bool
  /-- debt / equity in thousandths, for each of the last two years -/
  racioDividaFP1 : Int
  racioDividaFP2 : Int
  /-- EBITDA interest coverage in thousandths, for each of the last two years -/
  coberturaJuros1 : Int
  coberturaJuros2 : Int
  deriving Repr

/-- PME existing for less than three years (outside d) i) and ii)). -/
def jovemPME (s : SituacaoEmpresa) : Bool := s.pme && decide (s.idadeAnos < 3)

/-- Source: Portaria 176-B/2024 [anexo] art. 2 n.º 1 d) (vigor 1900-01-01). Firm in difficulty: any of i)–v). -/
def emDificuldade (s : SituacaoEmpresa) : Bool :=
  let perdeuMetade := decide (2 * s.perdaLiquida > s.capital)
  let i := s.tipo == .responsabilidadeLimitada && !jovemPME s && perdeuMetade
  let ii := s.tipo == .responsabilidadeIlimitada && !jovemPME s && perdeuMetade
  let iii := s.insolvencia
  let iv := s.auxilioEmergenciaPorReembolsar || s.planoReestruturacaoEmCurso
  let v := !s.pme && decide (s.racioDividaFP1 > 7500 ∧ s.racioDividaFP2 > 7500
              ∧ s.coberturaJuros1 < 1000 ∧ s.coberturaJuros2 < 1000)
  i || ii || iii || iv || v

/-- A PME under three years old is in difficulty only through insolvency or rescue / restructuring aid. -/
theorem jovemPME_dificuldade (s : SituacaoEmpresa) (h : jovemPME s = true) :
    emDificuldade s = (s.insolvencia || s.auxilioEmergenciaPorReembolsar || s.planoReestruturacaoEmCurso) := by
  have hp : s.pme = true := by
    unfold jovemPME at h; cases hpme : s.pme <;> simp_all
  simp [emDificuldade, h, hp, Bool.or_assoc]

structure RelacaoEmpresas where
  direitosVoto : Rate
  nomeiaMaioriaOrgaos : Bool
  influenciaDominanteContratoEstatutos : Bool
  maioriaVotosPorAcordo : Bool
  deriving Repr

/-- Source: Portaria 176-B/2024 [anexo] art. 2 n.º 1 e) (vigor 1900-01-01). Single undertaking: one of the relations
i)–iv) holds directly, or through a chain of other undertakings. -/
def relacaoDireta (r : RelacaoEmpresas) : Bool :=
  decide (r.direitosVoto > 50000) || r.nomeiaMaioriaOrgaos || r.influenciaDominanteContratoEstatutos
    || r.maioriaVotosPorAcordo

/-- Source: Portaria 176-B/2024 [anexo] art. 2 n.º 1 e) (vigor 1900-01-01). Relation through intermediaries: every
link of a non-empty chain is a direct relation. -/
def empresaUnicaVia (cadeia : List RelacaoEmpresas) : Bool := !cadeia.isEmpty && cadeia.all relacaoDireta

/-- Source: Portaria 176-B/2024 [anexo] art. 2 n.º 1 i) (vigor 1900-01-01). PME: size under Recomendação
2003/361/CE and the electronic certification. -/
def isPME (dimensaoRecomendacao certificacao : Bool) : Bool := dimensaoRecomendacao && certificacao

/-- Source: Portaria 176-B/2024 [anexo] art. 2 n.º 1 h) (vigor 1900-01-01). Non-PME or large firm. -/
def naoPME (dimensaoRecomendacao certificacao : Bool) : Bool := !isPME dimensaoRecomendacao certificacao

/-- Source: Portaria 176-B/2024 [anexo] art. 2 n.º 2 (vigor 1900-01-01). Control: a means of decisive influence
(rights over assets, or rights / contracts over the organs) held by the holder, the beneficiary of the contracts, or
whoever can exercise those rights. -/
def detemControlo (direitosAtivos influenciaOrgaos titular beneficiario poderExercer : Bool) : Bool :=
  (direitosAtivos || influenciaOrgaos) && (titular || beneficiario || poderExercer)

/-- Source: Portaria 176-B/2024 [anexo] art. 2 n.º 1 j) (vigor 1900-01-01). Unrelated third party: no control in
either direction. -/
def terceiroNaoRelacionado (adquirenteControla terceiroControla : Bool) : Bool :=
  !adquirenteControla && !terceiroControla

/-! ## Art. 3 — envelope, ceiling, rate -/

/-- Source: Portaria 176-B/2024 [anexo] art. 3 n.º 2 (vigor 2026-04-29). Total envelope: 180 000 000,00 €. -/
def dotacaoTotal : Cents := 18000000000

/-- Source: Portaria 176-B/2024 [anexo] art. 3 n.º 3 (vigor 2026-04-29). Ceiling per beneficiary and project:
30 000 000,00 €. -/
def tetoBeneficiarioProjeto : Cents := 3000000000

/-- Source: Portaria 176-B/2024 [anexo] art. 3 n.º 5 (vigor 2026-04-29). Maximum financing rate: 20 % of eligible
expenses. -/
def taxaMaxima : Rate := 20000

/-- Source: Portaria 176-B/2024 [anexo] art. 3 n.º 3 e n.º 5 (vigor 2026-04-29). Highest support (10⁻⁵ cent). -/
def apoioMaximoScaled (elegivel : Cents) : Int :=
  min (scaled elegivel taxaMaxima) (tetoBeneficiarioProjeto * 100000)

/-- Source: Portaria 176-B/2024 [anexo] art. 3 n.º 1 a n.º 5 (vigor 2026-04-29). Support allowed: mainland Portugal,
non-repayable grant, within rate and ceiling. -/
def apoioOK (continente subvencaoNaoReembolsavel : Bool) (elegivel apoio : Cents) : Bool :=
  continente && subvencaoNaoReembolsavel && decide (0 ≤ apoio) && decide (apoio * 100000 ≤ apoioMaximoScaled elegivel)

/-- The 30 M€ ceiling binds exactly from 150 M€ of eligible expenses. -/
theorem teto_vincula_iff (e : Cents) :
    apoioMaximoScaled e = tetoBeneficiarioProjeto * 100000 ↔ 15000000000 ≤ e := by
  simp only [apoioMaximoScaled, scaled, taxaMaxima, tetoBeneficiarioProjeto, Int.min_def]
  unfold Cents Rate at *
  split <;> omega

/-- The envelope covers at most six projects at the ceiling. -/
theorem sete_no_teto_excedem : 6 * tetoBeneficiarioProjeto ≤ dotacaoTotal ∧ dotacaoTotal < 7 * tetoBeneficiarioProjeto := by
  decide

/-! ## Art. 5 — beneficiary eligibility -/

/-- Source: Portaria 176-B/2024 [anexo] art. 5 h) (vigor 1900-01-01). Total storage capacity to support: 500 MW. -/
def capacidadeTotalKW : Int := 500000

/-- Source: Portaria 176-B/2024 [anexo] art. 5 h) (vigor 1900-01-01). Ceiling per applicant (with its group): 20 % of
the total capacity. -/
def limiteCapacidadeKW : Int := capacidadeTotalKW * 20000 / 100000

theorem limiteCapacidade_100MW : limiteCapacidadeKW = 100000 := by decide

structure CriteriosBeneficiario where
  constituidoRegistadoRCBE : Bool
  situacaoTributariaContributiva : Bool
  reposicoesRegularizadas : Bool
  podeDesenvolverAtividade : Bool
  meiosNecessarios : Bool
  situacaoEquilibradaAnexoI : Bool
  mesmosInvestimentosPendentesOuAprovados : Bool
  desistenciaApresentada : Bool
  acedeuFinanciamentoPublico : Bool
  capacidadeGrupoKW : Int
  semSalariosAtraso : Bool
  injuncaoRecuperacaoPendente : Bool
  contabilidadeOrganizada : Bool
  registoBalcaoFundos : Bool
  registoSIGA : Bool
  deriving Repr

/-- Source: Portaria 176-B/2024 [anexo] art. 5 (vigor 1900-01-01). Beneficiary eligibility, a) to n). -/
def elegivelBeneficiario (c : CriteriosBeneficiario) (s : SituacaoEmpresa) : Bool :=
  let g := !c.mesmosInvestimentosPendentesOuAprovados
            || (c.desistenciaApresentada && !c.acedeuFinanciamentoPublico)
  c.constituidoRegistadoRCBE && c.situacaoTributariaContributiva && c.reposicoesRegularizadas
    && c.podeDesenvolverAtividade && c.meiosNecessarios && c.situacaoEquilibradaAnexoI && g
    && decide (c.capacidadeGrupoKW ≤ limiteCapacidadeKW) && c.semSalariosAtraso && !emDificuldade s
    && !c.injuncaoRecuperacaoPendente && c.contabilidadeOrganizada && c.registoBalcaoFundos && c.registoSIGA

/-! ## Art. 6 — typology of operations -/

structure SistemaArmazenamento where
  baterias : Bool
  escalaRede : Bool
  potenciaNominalKVA : Nat
  duracaoPotenciaMaxMin : Nat
  potenciaCentroKVA : Nat
  centroRenovavelIndependente : Bool
  centroLigadoDiretamenteRESP : Bool
  montanteContadorMesmoPonto : Bool
  unicoNoPonto : Bool
  absorcaoRenovavel : Rate
  injecaoMaxKW : Nat
  capacidadeInjecaoKW : Nat
  capacidadeNovaOuRenovada : Bool
  requisitosAviso : Bool
  declaracaoSustentabilidadeDNSH : Bool
  deriving Repr

/-- Source: Portaria 176-B/2024 [anexo] art. 6 n.º 1 a n.º 3 (vigor 2026-02-20). Battery storage of at least 1 MVA,
2 h at full power, linked to an independent renewable producer above 1 MVA connected to the RESP, upstream of the
meter, single per point, ≥ 75 % renewable absorption, injection within the producer's capacity, new or renewed. -/
def tipologiaOK (s : SistemaArmazenamento) : Bool :=
  s.baterias && s.escalaRede && decide (s.potenciaNominalKVA ≥ 1000) && decide (s.duracaoPotenciaMaxMin ≥ 120)
    && decide (s.potenciaCentroKVA > 1000) && s.centroRenovavelIndependente && s.centroLigadoDiretamenteRESP
    && s.montanteContadorMesmoPonto && s.unicoNoPonto && decide (s.absorcaoRenovavel ≥ 75000)
    && decide (s.injecaoMaxKW ≤ s.capacidadeInjecaoKW) && s.capacidadeNovaOuRenovada && s.requisitosAviso
    && s.declaracaoSustentabilidadeDNSH

/-- A 1 MVA storage system qualifies on power, a 1 MVA producer does not. -/
theorem fronteira_1MVA (s : SistemaArmazenamento) (h : s.potenciaCentroKVA = 1000) : tipologiaOK s = false := by
  simp [tipologiaOK, h]

structure AtivoDNSH where
  fossil : Bool
  fossilEletricidadeCalor : Bool
  fossilInfraGasAnexoIII : Bool
  cele : Bool
  emissoesNaoInferioresRef : Bool
  fossilTemporarioInevitavel : Bool
  aterro : Bool
  incinerador : Bool
  incResiduosPerigososNaoReciclaveis : Bool
  incPreExistenteEficiencia : Bool
  incAumentaCapacidadeOuVida : Bool
  tmb : Bool
  tmbPreExistenteFinalidade : Bool
  tmbAumentaCapacidadeOuVida : Bool
  deriving Repr

/-- Source: Portaria 176-B/2024 [anexo] art. 6 n.º 4 (vigor 2026-02-20). DNSH exclusions a) to d) with their
exceptions. -/
def excluidoDNSH (a : AtivoDNSH) : Bool :=
  let excecaoFossil := a.fossilEletricidadeCalor || a.fossilInfraGasAnexoIII
                        || (a.cele && a.emissoesNaoInferioresRef && a.fossilTemporarioInevitavel)
  let exA := a.fossil && !excecaoFossil
  let exB := a.cele && a.emissoesNaoInferioresRef
  let exC := a.aterro || (a.incinerador && !((a.incResiduosPerigososNaoReciclaveis || a.incPreExistenteEficiencia)
                && !a.incAumentaCapacidadeOuVida))
  let exD := a.tmb && !(a.tmbPreExistenteFinalidade && !a.tmbAumentaCapacidadeOuVida)
  exA || exB || exC || exD

/-- Exception a) iii) never changes the outcome: every asset it saves from a) is excluded by b). -/
theorem dnsh_excecao_a_iii_inoperante (a : AtivoDNSH) :
    excluidoDNSH a = excluidoDNSH { a with fossilTemporarioInevitavel := false } := by
  obtain ⟨f, f1, f2, ce, em, t, ate, inc, i1, i2, i3, tm, t1, t2⟩ := a
  cases ce <;> cases em <;> cases t <;> simp [excluidoDNSH]

/-- Source: Portaria 176-B/2024 [anexo] art. 6 n.º 5 (vigor 2026-02-20). Assets outside b) whose emissions are not
significantly below the benchmarks must explain why. -/
def exigeExplicacaoEmissoes (a : AtivoDNSH) (naoSignificativamenteInferiores : Bool) : Bool :=
  !(a.cele && a.emissoesNaoInferioresRef) && naoSignificativamenteInferiores

/-! ## Art. 7 — maturity, priority, deadlines -/

/-- Source: Portaria 176-B/2024 [anexo] art. 7 n.º 1 (vigor 2026-02-20). Minimum maturity: preparatory procurement
documents and no start of works before the submission date. -/
def maturidadeMinima (pecasPreparatorias : Bool) (submissao : Date) (inicio : Option Date) : Bool :=
  pecasPreparatorias && (match inicio with
    | none => true
    | some s => decide (submissao ≤ s))

/-- Source: Portaria 176-B/2024 [anexo] art. 7 n.º 4 (vigor 2026-02-20). Start of works only after submission. -/
def inicioTrabalhosPermitido (submissao inicio : Date) : Bool := decide (submissao < inicio)

theorem mesmo_dia_maturidade_sem_efeito_incentivo (d : Date) :
    maturidadeMinima true d (some d) = true ∧ efeitoIncentivo d d = false ∧ inicioTrabalhosPermitido d d = false := by
  refine ⟨?_, decide_eq_false (Nat.lt_irrefl d.key), decide_eq_false (Nat.lt_irrefl d.key)⟩
  show (true && decide (d ≤ d)) = true
  rw [decide_eq_true (show d ≤ d from Nat.le_refl d.key)]; rfl

/-- Ordered prefix of requests that fits the budget, stopping at the first that does not. -/
def prefixoNoLimite : List Int → Int → List Int
  | [], _ => []
  | x :: xs, b => if x ≤ b then x :: prefixoNoLimite xs (b - x) else []

theorem total_prefixo_le (xs : List Int) (b : Int) (hb : 0 ≤ b) : total (prefixoNoLimite xs b) ≤ b := by
  induction xs generalizing b with
  | nil => simp only [prefixoNoLimite, total]; omega
  | cons x xs ih =>
    simp only [prefixoNoLimite]
    split
    · rename_i hx
      have := ih (b - x) (by omega)
      simp only [total]; omega
    · simp only [total]; omega

/-- Source: Portaria 176-B/2024 [anexo] art. 7 n.º 2 e n.º 3 (vigor 2026-02-20). Licensed producers first; TRC
projects only if the licensed ones do not exhaust the total envelope of 3 n.º 2. Also 13 n.º 5 (budget of the aviso). -/
def selecao (licenciados trc : List Int) (orcamento : Int) : List Int × List Int :=
  let l := prefixoNoLimite licenciados orcamento
  (l, if total l < dotacaoTotal then prefixoNoLimite trc (orcamento - total l) else [])

/-- Source: Portaria 176-B/2024 [anexo] art. 13 n.º 5 (vigor 2026-02-20). Selected projects stay within the budget. -/
theorem selecao_no_orcamento (lic trc : List Int) (b : Int) (hb : 0 ≤ b) :
    total (selecao lic trc b).1 + total (selecao lic trc b).2 ≤ b := by
  have h1 := total_prefixo_le lic b hb
  simp only [selecao]
  split
  · have h2 := total_prefixo_le trc (b - total (prefixoNoLimite lic b)) (by omega)
    omega
  · simp only [total]; omega

/-- If licensed projects exhaust the envelope, no TRC project is selected. -/
theorem trc_so_se_sobra (lic trc : List Int) (b : Int)
    (h : dotacaoTotal ≤ total (prefixoNoLimite lic b)) : (selecao lic trc b).2 = [] := by
  simp only [selecao]
  unfold Cents at *
  rw [if_neg (by omega)]

/-- Source: Portaria 176-B/2024 [anexo] art. 7 n.º 5 (vigor 2026-02-20). Start of execution at most six months after
signing the termo de aceitação. -/
def inicioExecucaoOK7 (termoAceitacao inicio : Date) : Bool := decide (inicio ≤ addMonths termoAceitacao 6)

/-! ## Art. 8 — operation eligibility -/

structure CriteriosOperacao where
  objetivosMRR : Bool
  necessidadeOuMenorEscala : Bool
  caracterizacaoTecnicaCustos : Bool
  planoComunicacao : Bool
  declaracaoDadosPotencia : Bool
  dnshDemonstrado : Bool
  licenciamentosPrevios : Bool
  indicadores : Bool
  fundamentacaoCriterios : Bool
  declaracaoUsoExclusivo : Bool
  declaracaoArmazenamentoRenovavel : Bool
  deriving Repr

/-- Source: Portaria 176-B/2024 [anexo] art. 8 (vigor 2026-02-20). Operation eligibility a) to m); a) is art. 6,
c) is art. 7, m) repeats the upstream-of-meter and 75 % absorption test. -/
def elegivelOperacao (s : SistemaArmazenamento) (a : AtivoDNSH) (maturidade : Bool) (c : CriteriosOperacao) : Bool :=
  tipologiaOK s && !excluidoDNSH a && c.objetivosMRR && maturidade && c.necessidadeOuMenorEscala
    && c.caracterizacaoTecnicaCustos && c.planoComunicacao && c.declaracaoDadosPotencia && c.dnshDemonstrado
    && c.licenciamentosPrevios && c.indicadores && c.fundamentacaoCriterios && c.declaracaoUsoExclusivo
    && c.declaracaoArmazenamentoRenovavel && s.montanteContadorMesmoPonto && decide (s.absorcaoRenovavel ≥ 75000)

/-! ## Art. 9 — eligible expenses -/

structure Despesas where
  a : Cents
  b : Cents
  c : Cents
  deriving Repr

/-- Source: Portaria 176-B/2024 [anexo] art. 9 n.º 2 (vigor 2026-02-20). Total eligible cost: a) + b) + c). -/
def custoTotalElegivel (d : Despesas) : Cents := d.a + d.b + d.c

/-- Source: Portaria 176-B/2024 [anexo] art. 9 n.º 2 (vigor 2026-02-20). Public funding of b) and c), when carried out
by the beneficiary, is capped at 15 % of the total eligible cost. -/
def financiamentoBCOK (d : Despesas) (peloBeneficiario : Bool) (financiamentoBC : Cents) : Bool :=
  !peloBeneficiario || decide (financiamentoBC * 100000 ≤ scaled (custoTotalElegivel d) 15000)

/-- Source: Portaria 176-B/2024 [anexo] art. 9 n.º 1, n.º 3 a n.º 5 (vigor 2026-02-20). An expense counts if it is in
an approved category, coded, based on paid invoices, adequate and bought from unrelated third parties. -/
def despesaElegivel (categoriaAviso indispensavel codificada faturaPaga adequada terceiro : Bool) : Bool :=
  categoriaAviso && indispensavel && codificada && faturaPaga && adequada && terceiro

/-- With the 20 % rate applied to b) + c), the 15 % cap binds only when b) + c) exceed three times a). -/
theorem limite15_vincula_iff (d : Despesas) :
    scaled (d.b + d.c) taxaMaxima ≤ scaled (custoTotalElegivel d) 15000 ↔ d.b + d.c ≤ 3 * d.a := by
  simp only [scaled, taxaMaxima, custoTotalElegivel]
  unfold Cents Rate at *
  omega

/-! ## Art. 13 — decision procedure -/

/-- Source: Portaria 176-B/2024 [anexo] art. 13 n.º 1 (vigor 2026-02-20). Board deliberation by majority of votes. -/
def deliberacaoAprovada (aFavor votos : Nat) : Bool := decide (2 * aFavor > votos)

/-- Next working day after `t` (scans at most `fuel` days). -/
def proximoDiaUtil (util : Date → Bool) (t : Date) : Nat → Date
  | 0 => t.addDays 1
  | fuel + 1 => let u := t.addDays 1; if util u then u else proximoDiaUtil util u fuel

/-- `n` working days after `t`. -/
def addDiasUteis (util : Date → Bool) (t : Date) : Nat → Date
  | 0 => t
  | n + 1 => addDiasUteis util (proximoDiaUtil util t 31) n

/-- Source: Portaria 176-B/2024 [anexo] art. 13 n.º 8 (vigor 2026-02-20). Clarification answer: the ApC deadline is
at most 10 working days, and the answer is timely if given by its end. -/
def esclarecimentoTempestivo (util : Date → Bool) (pedido resposta : Date) (prazoDiasUteis : Nat) : Bool :=
  decide (prazoDiasUteis ≤ 10) && decide (resposta ≤ addDiasUteis util pedido prazoDiasUteis)

/-- Source: Portaria 176-B/2024 [anexo] art. 13 n.º 4 (vigor 2026-02-20). Applications are admitted on the criteria of
arts. 5 and 8. -/
def candidaturaAdmissivel (cb : CriteriosBeneficiario) (se : SituacaoEmpresa) (s : SistemaArmazenamento)
    (a : AtivoDNSH) (mat : Bool) (co : CriteriosOperacao) : Bool :=
  elegivelBeneficiario cb se && elegivelOperacao s a mat co

/-! ## Art. 16 — obligations -/

/-- Source: Portaria 176-B/2024 [anexo] art. 16 n.º 1 b) (vigor 2026-02-20). Start of execution within six months of
the financing contract, unless accepted force majeure. -/
def inicioExecucaoOK16 (contrato inicio : Date) (forcaMaiorAceite : Bool) : Bool :=
  forcaMaiorAceite || decide (inicio ≤ addMonths contrato 6)

/-- 7 n.º 5 has no force-majeure exception, 16 n.º 1 b) has one. -/
theorem prazo_inicio_leituras_diferem :
    ∃ t i : Date, inicioExecucaoOK16 t i true = true ∧ inicioExecucaoOK7 t i = false :=
  ⟨⟨2025, 1, 15⟩, ⟨2026, 1, 1⟩, by decide, by decide⟩

/-- Source: Portaria 176-B/2024 [anexo] art. 16 n.º 1 h) (vigor 2026-02-20). Repayment within 30 days of the
notification. -/
def reposicaoTempestiva (notificacao pagamento : Date) : Bool := decide (pagamento ≤ notificacao.addDays 30)

/-- Source: Portaria 176-B/2024 [anexo] art. 16 n.º 1 n) (vigor 2026-02-20). Maintenance period: 3 years for PME,
5 for large firms, or a longer period under EU / State-aid rules. -/
def anosManutencao (pme : Bool) (prazoLegal : Nat) : Nat := max (if pme then 3 else 5) prazoLegal

/-- Source: Portaria 176-B/2024 [anexo] art. 16 n.º 1 n) (vigor 2026-02-20). End of maintenance, counted from the
final payment. -/
def fimManutencao (pagamentoFinal : Date) (pme : Bool) (prazoLegal : Nat) : Date :=
  addYears pagamentoFinal (anosManutencao pme prazoLegal)

/-- A firm of PME size without the electronic certification keeps the investment five years. -/
theorem sem_certificacao_cinco_anos : anosManutencao (isPME true false) 0 = 5 := by decide

/-- Source: Portaria 176-B/2024 [anexo] art. 16 n.º 1 o) (vigor 2026-02-20). Unauthorised cessation / relocation,
change of ownership giving an undue advantage, or substantial change during the maintenance period is a breach. -/
def violaManutencao (pagamentoFinal data : Date) (pme : Bool) (prazoLegal : Nat)
    (cessacaoRelocalizacao mudancaPropriedadeIndevida alteracaoSubstancial autorizado : Bool) : Bool :=
  decide (pagamentoFinal ≤ data ∧ data < fimManutencao pagamentoFinal pme prazoLegal)
    && (cessacaoRelocalizacao || mudancaPropriedadeIndevida || alteracaoSubstancial) && !autorizado

structure Obrigacoes where
  cumprimentoLegal : Bool
  inicioExecucao : Bool
  execucaoConforme : Bool
  acessoLocais : Bool
  conservacaoDados : Bool
  publicitacao : Bool
  condicoesLegais : Bool
  reposicao : Bool
  situacaoTributaria : Bool
  transparencia : Bool
  disponibilizaElementos : Bool
  comunicaAlteracoes : Bool
  semOnerarSemAutorizacao : Bool
  manutencao : Bool
  semAlteracoesProibidas : Bool
  justificacaoDominioGases : Bool
  deriving Repr

/-- Source: Portaria 176-B/2024 [anexo] art. 16 n.º 2 (vigor 2026-02-20). Breach of any obligation of n.º 1 is
ground for the ApC to terminate the termo de aceitação. -/
def fundamentoResolucao (o : Obrigacoes) : Bool :=
  !(o.cumprimentoLegal && o.inicioExecucao && o.execucaoConforme && o.acessoLocais && o.conservacaoDados
    && o.publicitacao && o.condicoesLegais && o.reposicao && o.situacaoTributaria && o.transparencia
    && o.disponibilizaElementos && o.comunicaAlteracoes && o.semOnerarSemAutorizacao && o.manutencao
    && o.semAlteracoesProibidas && o.justificacaoDominioGases)

/-! ## Art. 18 — State-aid framework -/

/-- Source: Portaria 176-B/2024 [anexo] art. 18 n.º 2 (vigor 1900-01-01). De minimis ceiling: 300 000 € per single
undertaking over three years. -/
def tetoDeMinimis : Cents := 30000000

/-- Source: Portaria 176-B/2024 [anexo] art. 18 n.º 1 e n.º 2 (vigor 1900-01-01). Costs financed under the RGIC
category of anexo iii follow the RGIC; the rest is de minimis, within the three-year ceiling. -/
def auxilioEnquadradoOK (financiadoRGIC categoriaRGICok : Bool) (deMinimisTresAnos novo : Cents) : Bool :=
  if financiadoRGIC then categoriaRGICok else decide (deMinimisTresAnos + novo ≤ tetoDeMinimis)

end Law.Acts.Portaria_176_B_2024.P007
