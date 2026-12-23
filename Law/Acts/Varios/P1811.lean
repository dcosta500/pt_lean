import Law.Common

/-!
# Varios — batch 1811

## Validity
DL 15/2022 [decreto] art. 305 h) revoked DL 138-A/2010 from 2022-01-15 (art. 307). For art. 8-A
this module formalizes the text before the revocation. The DB prints 8-A, alone in the act, as in
force. Art. 306 keeps «a regulamentação vigente e relativa aos decretos-leis revogados [...], bem
como as respetivas disposições sancionatórias», where it does not contradict the new act, until
updated. If «respetivas» refers to the revoked decree-laws, art. 8-A is still in force on those
terms; if it refers to their regulation, art. 8-A ended with the rest of the act. DL 15/2022 fixes
no coima of its own: art. 196 n.º 8 punishes the false declarations «nos termos definidos no regime
sancionatório do setor elétrico», and art. 273 n.º 3 leaves the regime to a «decreto-lei
específico».

## Articles formalized
* Portaria 151/2016 [decreto] arts. 7, 10, 12, 14, 16, 17 (SAAF: monitoring committee composition and
  meetings, recognition procedure deadlines, annual report deadline, advisory service phases and
  deadlines, suspension and revocation grounds, transitional re-application).
* DLR 37/2006/M [corpo] arts. 10, 10-A, 10-B (Madeira RJUE adaptation: which sizing parameters apply,
  three-year lapse of the nullity declaration, exception for the destaque of plots with pre-2019 housing).
* DLR 15/2025/A [decreto] art. 4 (SIADAPRA transitional rule: points per mention for 2023/2024,
  conversion of biennial mentions, deadline for revising adapted systems).
* DL 246/2000 [corpo] arts. 12, 12-A, 14, 15, 18, 23 (recreational fishing: licence requirement and
  coverage, fee distribution, coima frames, accessory sanctions, distribution of coima revenue, entry
  into force).
* DL 138-A/2010 [corpo] art. 8-A (social tariff false declarations: coima ceiling, negligence, attempt,
  revenue split).
* DL 16/2016 [corpo] arts. 4-A, 5, 8, 9, 10, 14 (Fundo Azul: advances, repayment term, Docapesca
  dividend share, management fee order deadline, ministerial threshold, fiscal único mandate).

Triaged: Portaria 151/2016 art. 6 (`organisational`).

## Modelling choices and readings
* Periods in working days ("dias úteis") are given as working days elapsed (`Nat`); calendar periods in
  months/years use `addMonths` (same day k months later, clamped to the last day of the month).
* Entry-into-force dates read from the DB: Portaria 151/2016 art. 19 (day after publication on
  2016-05-25); DLR 37/2006/M art. 11 (day after publication on 2006-08-18); DL 246/2000 art. 23 (60 days
  after publication on 2000-09-29, i.e. 2000-11-28).
* Judgment facts ("devidamente fundamentado", "de forma reiterada", "situações excecionais",
  "comprovada a sua existência") are `Bool` inputs.
* Portaria 151/2016 art. 7 n.º 3: "a solicitação de um terço dos seus membros" read as at least one third
  (3·requesters ≥ members).
* Portaria 151/2016 art. 10: the text does not say whether the 10-day request for supplements suspends the
  60-working-day decision period; the decision period is modelled as running from submission, as worded.
* DLR 37/2006/M art. 10-A: the start of the three-year period is not stated in the article; it is an input.
* DLR 15/2025/A art. 4 n.º 4: "convertidas, proporcionalmente, em ciclos anuais" read as one biennial
  mention = two annual cycles.
* DL 246/2000 art. 14 n.º 5: negligence and attempt halve both the minimum and the maximum.
* DL 138-A/2010 art. 8-A: no minimum is stated; the RGCO default minimum for natural persons
  (DL 433/1982 art. 17 n.º 1, 3,74 €) is defined locally. Attempt is "especialmente atenuada", which by
  DL 433/1982 art. 18 n.º 3 halves both limits; negligence (n.º 2) halves only the maximum.

## Theorems
* `entidades_sozinhas_convocam_iff` (Portaria 151/2016 art. 7 n.ºs 2-3): the recognised entities'
  representatives alone reach one third of the committee iff there are at least three of them.
* `suspensao_a_pedido_nunca_revoga` (art. 16 n.º 1 a) vs n.º 2 a)): a suspension within the one-year limit
  of a request can never by itself ground revocation under 2 a).
* `aconselhamento_tipo_unico` (art. 14 n.º 2).
* `pontos_monotonos` (DLR 15/2025/A art. 4 n.º 2).
* `destaque_2019_excluido` (DLR 37/2006/M art. 10-B n.º 1).
* `licenca_geral_cobre_tudo`, `embarcada_cobre_apeada`, `menor_16_acompanhado_isento` (DL 246/2000 art. 12).
* `taxa_distribuicao_total`, `coimas_distribuicao_total` (arts. 12-A, 18: the shares add up to 100 %).
* `leve_metade_de_grave`, `grave_negligente_igual_leve_dolosa`, `coletiva_dez_vezes_maximo`
  (art. 14 n.ºs 1, 2, 5).
* `tentativa_igual_negligencia_maximo`, `tentativa_minimo_menor` (DL 138-A/2010 art. 8-A n.ºs 2-3).
* `adiantamento_acima_metade_exige_garantia` (DL 16/2016 art. 4-A n.ºs 3-4); `fiscal_max_dez_anos` (art. 14).

## Findings
None.

## Notes (not findings)
* DL 246/2000 art. 14 n.º 6 ("A negligência e a tentativa são sempre puníveis") repeats the first half of
  n.º 5; redundant, harmless.
* DL 246/2000 art. 14 n.º 1 c) and n.º 2 c) are revoked; they have no constructor here.
* DLR 37/2006/M art. 10 n.ºs 3-4 (portaria within 30 days; Portaria 9/95 "que será revogada") are spent
  transitional provisions, formalized anyway.
* DLR 15/2025/A art. 4 n.º 2 c) says "Três pontos pela menção" where the other alíneas say "por cada
  menção"; the wording difference changes no number.
* DL 16/2016 art. 9 n.º 2 ends with "inscritas em cada ano", a drafting slip without effect on the
  30 January deadline.

## Left out
Portaria 151/2016 art. 12 n.ºs 1, 3 (lists of duties), art. 14 n.º 7 (report contents); DL 16/2016 art. 8
n.º 1 a)-l), n) (revenue sources without a fixed share), art. 10 n.ºs 1-2, art. 14 n.ºs 3-4 (competences);
DLR 15/2025/A art. 4 n.ºs 1, 3, 5 (scope of application; the entry-into-force date of DLR 15/2025/A was not
read, so the replanning trimester is not computed).
-/

namespace Law.Acts.Varios.P1811

open Law

/-- Same day `k` months later, clamped to the last day of the target month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  let y := t.y + m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-! ## Portaria 151/2016 (SAAF) -/

/-- Source: Portaria 151/2016 [decreto] art. 19 (vigor 1900-01-01). Entry into force the day after publication (DR n.º 101/2016 of 2016-05-25). -/
def saafVigor : Date := Date.addDays ⟨2016, 5, 25⟩ 1

/-- Source: Portaria 151/2016 [decreto] art. 7 n.º 2 (vigor 1900-01-01). CA membership: six institutional members (a)-f)) plus one per entity recognised under art. 8 n.º 1 a). -/
def caMembros (entidadesA : Nat) : Nat := 6 + entidadesA

/-- Source: Portaria 151/2016 [decreto] art. 7 n.º 3 (vigor 1900-01-01). The CA meets on its president's initiative or at the request of (at least) one third of its members. -/
def caReuneAPedido (iniciativaPresidente : Bool) (requerentes membros : Nat) : Bool :=
  iniciativaPresidente || decide (membros ≤ 3 * requerentes)

/-- Source: Portaria 151/2016 [decreto] art. 7 n.º 3 (vigor 1900-01-01). Minimum annual frequency: at least one meeting a year. -/
def caPeriodicidadeOk (reunioesNoAno : Nat) : Bool := decide (1 ≤ reunioesNoAno)

/-- Source: Portaria 151/2016 [decreto] art. 7 n.º 4 (vigor 1900-01-01). The convening notice is sent at least five working days before the meeting. -/
def caConvocatoriaTempestiva (diasUteisAntecedencia : Nat) : Bool := decide (5 ≤ diasUteisAntecedencia)

/-- The representatives of the `n` art. 8 n.º 1 a) entities alone can force a meeting iff `n ≥ 3`. -/
theorem entidades_sozinhas_convocam_iff (n : Nat) :
    caReuneAPedido false n (caMembros n) = true ↔ 3 ≤ n := by
  simp only [caReuneAPedido, caMembros, Bool.false_or, decide_eq_true_eq]
  omega

/-- Source: Portaria 151/2016 [decreto] art. 10 n.º 2 (vigor 1900-01-01). The period granted to remedy shortcomings is at most 10 working days. -/
def prazoSuprimentoOk (diasUteisConcedidos : Nat) : Bool := decide (diasUteisConcedidos ≤ 10)

/-- Source: Portaria 151/2016 [decreto] art. 10 n.º 3 (vigor 1900-01-01). The decision on recognition is issued within 60 working days of submission. -/
def decisaoReconhecimentoTempestiva (diasUteisDesdeApresentacao : Nat) : Bool :=
  decide (diasUteisDesdeApresentacao ≤ 60)

/-- Source: Portaria 151/2016 [decreto] art. 12 n.º 2 c) (vigor 1900-01-01). Partnership leaders deliver the activity report for year `y` by 31 March of year `y+1`. -/
def relatorioPrazo (ano : Nat) : Date := ⟨ano + 1, 3, 31⟩

/-- Source: Portaria 151/2016 [decreto] art. 12 n.º 2 c) (vigor 1900-01-01). The duty binds only the leaders (art. 8 n.º 1 a) entities); delivery on `d` is timely if not after the deadline. -/
def relatorioEmFalta (lider : Bool) (ano : Nat) (entrega : Option Date) : Bool :=
  lider && match entrega with
    | none => true
    | some d => decide (relatorioPrazo ano < d)

/-- Thematic sets of art. 9 n.º 1. -/
inductive ConjuntoTematico | a | b | c
  deriving DecidableEq, Repr

inductive TipoAconselhamento | agricola | florestal
  deriving DecidableEq, Repr

/-- Source: Portaria 151/2016 [decreto] art. 14 n.º 2 (vigor 1900-01-01). Sets a) or b) of art. 9 n.º 1: agricultural advice; set c): forestry advice. -/
def tipoServico : ConjuntoTematico → TipoAconselhamento
  | .a | .b => .agricola
  | .c => .florestal

theorem aconselhamento_tipo_unico (k : ConjuntoTematico) :
    tipoServico k = .florestal ↔ k = .c := by
  cases k <;> simp [tipoServico]

/-- Source: Portaria 151/2016 [decreto] art. 14 n.º 4 e 5 (vigor 1900-01-01). The service is concluded only after the diagnosis and the action plan, with at least one visit to the holding. -/
def servicoConcluido (diagnostico planoAcao : Bool) (visitas : Nat) : Bool :=
  diagnostico && planoAcao && decide (1 ≤ visitas)

/-- Source: Portaria 151/2016 [decreto] art. 14 n.º 5 (vigor 1900-01-01). The service must be concluded within one year of the contract. -/
def prazoConclusao (contrato : Date) : Date := addMonths contrato 12

/-- Source: Portaria 151/2016 [decreto] art. 14 n.º 6 (vigor 1900-01-01). Results monitoring within one year after conclusion. -/
def prazoMonitorizacao (conclusao : Date) : Date := addMonths conclusao 12

/-- Source: Portaria 151/2016 [decreto] art. 14 n.ºs 5-6 (vigor 1900-01-01). The provider complies if the service is concluded by the deadline and monitored within a year of conclusion. -/
def servicoCumprido (contrato conclusao : Date) (monitorizacao : Option Date) : Bool :=
  decide (conclusao ≤ prazoConclusao contrato) &&
    match monitorizacao with
    | none => false
    | some m => decide (m ≤ prazoMonitorizacao conclusao)

/-- Source: Portaria 151/2016 [decreto] art. 16 n.º 1 (vigor 1900-01-01). Grounds on which the authority may suspend recognition. -/
structure FundamentosSuspensao where
  /-- a) reasoned request, with the requested end of suspension -/
  pedidoFundamentado : Bool
  inicio : Date
  fimPedido : Date
  /-- b) months without conditions to provide the service (as start date of that situation and today) -/
  semCondicoesDesde : Option Date
  hoje : Date
  /-- c) repeated non-compliance -/
  incumprimentoReiterado : Bool

/-- Source: Portaria 151/2016 [decreto] art. 16 n.º 1 a) (vigor 1900-01-01). A suspension at request is admissible only up to one year. -/
def pedidoSuspensaoAdmissivel (f : FundamentosSuspensao) : Bool :=
  f.pedidoFundamentado && decide (f.fimPedido ≤ addMonths f.inicio 12)

/-- Source: Portaria 151/2016 [decreto] art. 16 n.º 1 (vigor 1900-01-01). The authority may suspend: a) admissible request; b) no service conditions for more than three months; c) repeated non-compliance. -/
def podeSuspender (f : FundamentosSuspensao) : Bool :=
  pedidoSuspensaoAdmissivel f ||
    (match f.semCondicoesDesde with
     | none => false
     | some s => decide (addMonths s 3 < f.hoje)) ||
    f.incumprimentoReiterado

/-- Source: Portaria 151/2016 [decreto] art. 16 n.º 2 (vigor 1900-01-01). Revocation: always at the entity's request; on the authority's initiative only on grounds a)-d) (suspension over one year, obstruction, grave repeated disregard, final civil-liability conviction). -/
def podeRevogar (aPedido : Bool) (suspensaoInicio suspensaoFim : Date)
    (impedeAcompanhamento desrespeitoGrave condenada : Bool) : Bool :=
  aPedido || decide (addMonths suspensaoInicio 12 < suspensaoFim) ||
    impedeAcompanhamento || desrespeitoGrave || condenada

inductive SancaoFalsidade | suspensao | revogacao
  deriving DecidableEq, Repr

/-- Source: Portaria 151/2016 [decreto] art. 16 n.º 3 (vigor 1900-01-01). Forgery or culpable false statements mandatorily lead to suspension or revocation (which one: authority's assessment). -/
def sancaoFalsidade (falsidade : Bool) (revogacaoAdequada : Bool) : Option SancaoFalsidade :=
  if falsidade then some (if revogacaoAdequada then .revogacao else .suspensao) else none

/-- A suspension granted at request (art. 16 n.º 1 a)), lasting as requested, can never by itself
ground revocation under art. 16 n.º 2 a). -/
theorem suspensao_a_pedido_nunca_revoga (f : FundamentosSuspensao)
    (h : pedidoSuspensaoAdmissivel f = true) :
    podeRevogar false f.inicio f.fimPedido false false false = false := by
  simp only [pedidoSuspensaoAdmissivel, Bool.and_eq_true, decide_eq_true_eq] at h
  have h2 := h.2
  simp only [podeRevogar, Bool.false_or, Bool.or_false, decide_eq_false_iff_not]
  show ¬ ((addMonths f.inicio 12).key < f.fimPedido.key)
  have : f.fimPedido.key ≤ (addMonths f.inicio 12).key := h2
  omega

/-- Source: Portaria 151/2016 [decreto] art. 17 n.º 2 (vigor 1900-01-01). Entities recognised before the Portaria must re-apply within six months of its entry into force. -/
def transitorioPrazo : Date := addMonths saafVigor 6

/-- Source: Portaria 151/2016 [decreto] art. 17 n.º 2 (vigor 1900-01-01). Without a timely application the previous recognition lapses ("caducidade"). -/
def reconhecimentoAnteriorCaduca (pedido : Option Date) : Bool :=
  match pedido with
  | none => true
  | some d => decide (transitorioPrazo < d)

example : transitorioPrazo = ⟨2016, 11, 26⟩ := by decide +kernel

/-! ## DLR 37/2006/M (Madeira RJUE adaptation) -/

/-- Source: DLR 37/2006/M [corpo] art. 11 (vigor 1900-01-01). Entry into force the day after publication (DR n.º 159/2006 of 2006-08-18). -/
def dlr37Vigor : Date := Date.addDays ⟨2006, 8, 18⟩ 1

inductive FonteParametros | pmot | portariaRegional
  deriving DecidableEq, Repr

/-- Source: DLR 37/2006/M [corpo] art. 10 n.ºs 1, 2 e 5 (vigor 1900-01-01). Sizing parameters come from the municipal plan only if the PROT has set directives, the plan is effective and defines parameters according to them; otherwise the regional portaria applies. -/
def fonteParametros (directivasPROT pmotEficaz pmotDefineSegundoPROT : Bool) : FonteParametros :=
  if directivasPROT && pmotEficaz && pmotDefineSegundoPROT then .pmot else .portariaRegional

/-- Source: DLR 37/2006/M [corpo] art. 10 n.º 3 (vigor 1900-01-01). The portaria is approved within 30 days of entry into force. -/
def prazoPortariaParametros : Date := Date.addDays dlr37Vigor 30

example : prazoPortariaParametros = ⟨2006, 9, 18⟩ := by decide +kernel

/-- Source: DLR 37/2006/M [corpo] art. 10 n.º 4 (vigor 1900-01-01). From the new portaria's entry into force, PMOT references to Portaria n.º 9/95 are read as references to it. -/
def referenciaPortaria95LidaComoNova (vigorNova : Date) (d : Date) : Bool := decide (vigorNova ≤ d)

/-- Source: DLR 37/2006/M [corpo] art. 10-A (vigor 1900-01-01). The issuing organ may still declare the nullities of RJUE art. 68 a) and c): always for national monuments and their protection zone; otherwise within three years, or later if the facts were reported to the Ministério Público within those three years. -/
def nulidadeDeclaravel (monumentoNacional : Bool) (inicio hoje : Date) (participacaoMP : Option Date) : Bool :=
  monumentoNacional || decide (hoje ≤ addMonths inicio 36) ||
    match participacaoMP with
    | none => false
    | some p => decide (p ≤ addMonths inicio 36)

/-- Source: DLR 37/2006/M [corpo] art. 10-B n.º 1 (vigor 2024-12-12). RJUE art. 6 n.º 5 b) and n.º 6 do not apply to the destaque of a plot for land regularisation of buildings with a housing component built up to 2018 inclusive, with existence proven by official cartography or other suitable records. -/
def excecaoDestaque (regularizacaoFundiaria componenteHabitacional : Bool) (anoConstrucao : Nat)
    (existenciaComprovada : Bool) : Bool :=
  regularizacaoFundiaria && componenteHabitacional && decide (anoConstrucao ≤ 2018) && existenciaComprovada

theorem destaque_2019_excluido (r h e : Bool) (ano : Nat) (hy : 2019 ≤ ano) :
    excecaoDestaque r h ano e = false := by
  simp only [excecaoDestaque]
  have : decide (ano ≤ 2018) = false := by simp; omega
  simp [this]

inductive Via | rodoviaria | pedonal | mista | outra
  deriving DecidableEq, Repr

/-- Source: DLR 37/2006/M [corpo] art. 10-B n.º 2 (vigor 2024-12-12). In Madeira, "arruamentos públicos" (RJUE art. 6 n.º 4) are road, pedestrian or mixed ways for common use and circulation. -/
def arruamentoPublico (v : Via) (usoComumECirculacao : Bool) : Bool :=
  usoComumECirculacao && (v == .rodoviaria || v == .pedonal || v == .mista)

/-! ## DLR 15/2025/A art. 4 (SIADAPRA transitional) -/

inductive Mencao | excelente | muitoBom | bom | regular | inadequado
  deriving DecidableEq, Repr

/-- Source: DLR 15/2025/A [decreto] art. 4 n.º 2 (vigor 1900-01-01). Points for the 2023/2024 biennium, counted in 2025 for mandatory pay repositioning. -/
def pontos2023_24 : Mencao → Nat
  | .excelente => 6
  | .muitoBom => 4
  | .bom => 3
  | .regular => 2
  | .inadequado => 0

def mencaoRank : Mencao → Nat
  | .excelente => 4 | .muitoBom => 3 | .bom => 2 | .regular => 1 | .inadequado => 0

theorem pontos_monotonos (a b : Mencao) (h : mencaoRank a ≤ mencaoRank b) :
    pontos2023_24 a ≤ pontos2023_24 b := by
  cases a <;> cases b <;> simp_all [mencaoRank, pontos2023_24]

/-- Source: DLR 15/2025/A [decreto] art. 4 n.º 4 (vigor 1900-01-01). Qualifying biennial mentions (2021/2022 excelente/relevante not yet used; 2023/2024 excelente/muito bom) are converted proportionally into annual cycles (one biennium = two annual cycles). -/
def ciclosAnuaisConvertidos (mencoesBienais : Nat) : Nat := 2 * mencoesBienais

/-- Source: DLR 15/2025/A [decreto] art. 4 n.º 6 (vigor 1900-01-01). Adapted evaluation systems lapse unless revised by 31 December 2025. -/
def sistemaAdaptadoCaduca (revisao : Option Date) : Bool :=
  match revisao with
  | none => true
  | some d => decide ((⟨2025, 12, 31⟩ : Date) < d)

/-! ## DL 246/2000 (recreational fishing) -/

/-- Source: DL 246/2000 [corpo] art. 23 (vigor 1900-01-01). Entry into force 60 days after publication (DR n.º 226/2000 of 2000-09-29). -/
def dl246Vigor : Date := Date.addDays ⟨2000, 9, 29⟩ 60

example : dl246Vigor = ⟨2000, 11, 28⟩ := by decide +kernel

inductive Modalidade | apanha | apeada | embarcada | submarina
  deriving DecidableEq, Repr

structure Praticante where
  modalidade : Modalidade
  idade : Nat
  acompanhadoPorTitular : Bool
  naoResidente : Bool
  campeonatoInternacionalComprovado : Bool

/-- Source: DL 246/2000 [corpo] art. 12 n.ºs 1-2 (vigor 2013-08-24). A licence is required, except for apanha lúdica, minors under 16 accompanied by licence holders, and non-residents in international championships with proof of registration. -/
def licencaExigida (p : Praticante) : Bool :=
  !(p.modalidade == .apanha
    || (decide (p.idade < 16) && p.acompanhadoPorTitular)
    || (p.naoResidente && p.campeonatoInternacionalComprovado))

theorem menor_16_acompanhado_isento (p : Praticante) (h1 : p.idade < 16) (h2 : p.acompanhadoPorTitular = true) :
    licencaExigida p = false := by
  simp [licencaExigida, h1, h2]

inductive TipoLicenca | apeada | embarcada | submarina | geral
  deriving DecidableEq, Repr

inductive Validade | diaria | mensal | anual
  deriving DecidableEq, Repr

/-- Source: DL 246/2000 [corpo] art. 12 n.º 3 (vigor 2013-08-24). Which modalities each licence type covers (embarcada includes apeada; geral includes all). -/
def licencaCobre : TipoLicenca → Modalidade → Bool
  | .apeada, .apeada => true
  | .embarcada, .embarcada | .embarcada, .apeada => true
  | .submarina, .submarina => true
  | .geral, .apeada | .geral, .embarcada | .geral, .submarina => true
  | _, _ => false

/-- Source: DL 246/2000 [corpo] art. 12 n.º 4 (vigor 2013-08-24). The licence is valid in the whole mainland territory only. -/
def licencaValidaTerritorio (continente : Bool) : Bool := continente

theorem licenca_geral_cobre_tudo (t : TipoLicenca) (m : Modalidade) (h : licencaCobre t m = true) :
    licencaCobre .geral m = true := by
  cases t <;> cases m <;> simp_all [licencaCobre]

theorem embarcada_cobre_apeada : licencaCobre .embarcada .apeada = true ∧ licencaCobre .apeada .embarcada = false :=
  ⟨rfl, rfl⟩

/-- Source: DL 246/2000 [corpo] art. 12-A n.º 2 (vigor 2013-08-24). Shares of the fee remainder (milli-percent): DGRM 55 %; AMN and GNR 35 % split 50/50 (17,5 % each); FCNB 10 %. -/
def taxaQuotas : List (String × Rate) :=
  [("DGRM", 55000), ("AMN", 17500), ("GNR", 17500), ("FCNB", 10000)]

theorem taxa_distribuicao_total : (taxaQuotas.map (·.2)).foldl (· + ·) 0 = 100000 := by decide

/-- Source: DL 246/2000 [corpo] art. 12-A n.º 2 (vigor 2013-08-24). Amount for each body from remainder `r`, exact (units of 10⁻⁵ cent). -/
def taxaParte (r : Cents) (q : Rate) : Int := scaled r q

inductive Agente | singular | coletiva
  deriving DecidableEq, Repr

inductive InfracaoPesca
  -- n.º 1 (graves): a, b, d–q (c revoked)
  | semLicenca | embarcacaoIrregular | submarinaNocturna | contraProibicao | periodoAreaProibida
  | venda | armasExplosivos | lancarAoMar | competicaoSemAutorizacao | equipamentosNaoAutorizados
  | especiesProibidas | excessoQuantitativos | iscoOvas | submarinaSemBoia | semColete | semSegurancaApeada
  -- n.º 2 (leves): a, b, d–k (c revoked)
  | tamanhoMinimo | fontesLuminosas | distanciaPraias | localProibidoOutrosMotivos | armaCarregada
  | finsLucrativos | distanciaPraticantes | embarcacaoProfissional | semCorteBarbatana | semRegistoEsforco
  deriving DecidableEq, Repr

/-- Source: DL 246/2000 [corpo] art. 14 n.ºs 1-2 (vigor 2013-08-24). Whether the offence is in the n.º 1 list (heavier frame). -/
def infracaoN1 : InfracaoPesca → Bool
  | .semLicenca | .embarcacaoIrregular | .submarinaNocturna | .contraProibicao | .periodoAreaProibida
  | .venda | .armasExplosivos | .lancarAoMar | .competicaoSemAutorizacao | .equipamentosNaoAutorizados
  | .especiesProibidas | .excessoQuantitativos | .iscoOvas | .submarinaSemBoia | .semColete
  | .semSegurancaApeada => true
  | _ => false

structure Moldura where
  min : Cents
  max : Cents
  deriving DecidableEq, Repr

/-- Source: DL 246/2000 [corpo] art. 14 n.ºs 1, 2 e 5 (vigor 2013-08-24). Coima frame: n.º 1 200–2 000 € (natural) / 500–20 000 € (legal); n.º 2 100–1 000 € / 250–10 000 €; negligence or attempt halve both limits. -/
def molduraPesca (i : InfracaoPesca) (a : Agente) (negligenciaOuTentativa : Bool) : Moldura :=
  let base : Moldura :=
    match infracaoN1 i, a with
    | true, .singular => ⟨20000, 200000⟩
    | true, .coletiva => ⟨50000, 2000000⟩
    | false, .singular => ⟨10000, 100000⟩
    | false, .coletiva => ⟨25000, 1000000⟩
  if negligenciaOuTentativa then ⟨base.min / 2, base.max / 2⟩ else base

theorem leve_metade_de_grave (a : Agente) :
    molduraPesca .tamanhoMinimo a false = molduraPesca .semLicenca a true := by
  cases a <;> decide

theorem grave_negligente_igual_leve_dolosa (i j : InfracaoPesca) (a : Agente)
    (hi : infracaoN1 i = true) (hj : infracaoN1 j = false) :
    molduraPesca i a true = molduraPesca j a false := by
  cases a <;> simp [molduraPesca, hi, hj]

theorem coletiva_dez_vezes_maximo (i : InfracaoPesca) (n : Bool) :
    (molduraPesca i .coletiva n).max = 10 * (molduraPesca i .singular n).max := by
  cases h : infracaoN1 i <;> cases n <;> simp [molduraPesca, h]

/-- Source: DL 246/2000 [corpo] art. 14 n.ºs 3-4 (vigor 2013-08-24). Illegal gear is always seized; it is forfeited to the State when the owner cannot be identified. -/
def destinoApreendidos (ilegal proprietarioIdentificado : Bool) : Option Bool :=
  if ilegal then some (!proprietarioIdentificado) else none

/-- Source: DL 246/2000 [corpo] art. 15 n.º 2 (vigor 2013-08-24). Suspension / deprivation of licence (n.º 1 b), c)) lasts 2 months to 2 years from the final decision. -/
def duracaoAcessoriaOk (meses : Nat) : Bool := decide (2 ≤ meses ∧ meses ≤ 24)

/-- Source: DL 246/2000 [corpo] art. 15 n.º 2 (vigor 2013-08-24). End of the accessory sanction counted from the final conviction. -/
def fimAcessoria (decisaoDefinitiva : Date) (meses : Nat) : Date := addMonths decisaoDefinitiva meses

/-- Source: DL 246/2000 [corpo] art. 18 (vigor 1900-01-01). Coima revenue: 20 % to the entity drawing up the report, 20 % to the entity applying the coima, 60 % to the State (milli-percent). -/
def coimasQuotas : List (String × Rate) := [("auto", 20000), ("aplicacao", 20000), ("Estado", 60000)]

theorem coimas_distribuicao_total : (coimasQuotas.map (·.2)).foldl (· + ·) 0 = 100000 := by decide

/-! ## DL 138-A/2010 art. 8-A (social tariff) -/

/-- Source: DL 433/1982 [corpo] art. 17 n.º 1 (vigor 2002-01-01). Default minimum coima for natural persons: 3,74 €. -/
def rgcoMinimoSingular : Cents := 374

/-- Source: DL 138-A/2010 [corpo] art. 8-A n.ºs 1-3 (vigor 2014-11-15). False declarations on social-tariff eligibility: coima up to 2 500 €; negligence halves the maximum; attempt is specially attenuated (DL 433/1982 art. 18 n.º 3: both limits halved). Minimum: `minimo` (RGCO default). -/
def molduraTarifaSocial (minimo : Cents) (negligencia tentativa : Bool) : Moldura :=
  if tentativa then ⟨minimo / 2, 250000 / 2⟩
  else if negligencia then ⟨minimo, 250000 / 2⟩
  else ⟨minimo, 250000⟩

theorem tentativa_igual_negligencia_maximo (m : Cents) :
    (molduraTarifaSocial m false true).max = (molduraTarifaSocial m true false).max := rfl

theorem tentativa_minimo_menor :
    (molduraTarifaSocial rgcoMinimoSingular false true).min < (molduraTarifaSocial rgcoMinimoSingular true false).min := by
  decide

/-- Source: DL 138-A/2010 [corpo] art. 8-A n.º 5 (vigor 2014-11-15). Coima revenue: 60 % State, 40 % DGEG (milli-percent). -/
def tarifaSocialQuotas : List (String × Rate) := [("Estado", 60000), ("DGEG", 40000)]

theorem tarifa_quotas_total : (tarifaSocialQuotas.map (·.2)).foldl (· + ·) 0 = 100000 := by decide

/-! ## DL 16/2016 (Fundo Azul) -/

/-- Source: DL 16/2016 [corpo] art. 4-A n.ºs 3-5 (vigor 2023-08-23). An advance is allowed within the Fund's availability: up to 50 % of the support if reasoned in the notice/protocol; above that only in reasoned exceptional cases with a guarantee constituted beforehand. -/
def adiantamentoPermitido (apoio adiantamento disponivel : Cents)
    (fundamentado excecional garantiaPrevia : Bool) : Bool :=
  decide (adiantamento ≤ disponivel) &&
    ((fundamentado && decide (2 * adiantamento ≤ apoio)) || (excecional && fundamentado && garantiaPrevia))

theorem adiantamento_acima_metade_exige_garantia (ap ad disp : Cents) (f e : Bool)
    (h : ap < 2 * ad) (hp : adiantamentoPermitido ap ad disp f e false = true) : False := by
  simp only [adiantamentoPermitido, Bool.and_false, Bool.or_false, Bool.and_eq_true,
    decide_eq_true_eq] at hp
  unfold Cents at *
  omega

/-- Source: DL 16/2016 [corpo] art. 5 n.ºs 1 e 5 (vigor 2021-12-31). Sea-economy financing is reimbursable, except support granted as PRR intermediary beneficiary. -/
def reembolsavel (economiaDoMar intermediarioPRR : Bool) : Bool := economiaDoMar && !intermediarioPRR

/-- Source: DL 16/2016 [corpo] art. 5 n.º 4 (vigor 2021-12-31). The repayment term does not exceed eight years from the last payment. -/
def prazoReembolsoMax (ultimoPagamento : Date) : Date := addMonths ultimoPagamento 96

/-- Source: DL 16/2016 [corpo] art. 8 n.º 1 m) (vigor 2025-01-01). 5 % of Docapesca dividends are Fund revenue (exact, units of 10⁻⁵ cent). -/
def receitaDocapesca (dividendos : Cents) : Int := scaled dividendos 5000

/-- Source: DL 16/2016 [corpo] art. 9 n.º 2 (vigor 2025-01-01). The annual management fee of ApC is set by order issued by 30 January of each year. -/
def despachoComissaoPrazo (ano : Nat) : Date := ⟨ano, 1, 30⟩

/-- Source: DL 16/2016 [corpo] art. 10 n.º 3 c) (vigor 2025-01-01). Participations above 10 000 000 € require the decision of the ministers for the sea and the environment. -/
def participacaoExigeDecisaoMinisterial (montante : Cents) : Bool := decide (1000000000 < montante)

/-- Source: DL 16/2016 [corpo] art. 14 n.º 2 (vigor 2026-11-03). Fiscal único: five-year mandate, renewable once (at most two mandates). -/
def mandatosFiscalOk (mandatos : Nat) : Bool := decide (1 ≤ mandatos ∧ mandatos ≤ 2)

/-- Source: DL 16/2016 [corpo] art. 14 n.ºs 2 e 5 (vigor 2026-11-03). End of the current mandate; after it the fiscal único stays in office until replaced or until ministerial declaration of cessation. -/
def emFuncoes (inicioMandato hoje : Date) (substituido cessacaoDeclarada : Bool) : Bool :=
  decide (hoje ≤ addMonths inicioMandato 60) || !(substituido || cessacaoDeclarada)

theorem fiscal_max_dez_anos (n : Nat) (h : mandatosFiscalOk n = true) : 5 * n ≤ 10 := by
  simp only [mandatosFiscalOk, decide_eq_true_eq] at h
  omega

end Law.Acts.Varios.P1811
