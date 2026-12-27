import Law.Common
import Law.Prazos.Counting

/-!
# DLR 29/2011/A (Açores): waste management regime, selected articles

## Articles formalized
* 4 (definitions): only the definitions that carry a decidable condition: landfill (n.º 1 i) and the
  exclusions of n.º 2), waste (ttt), holder (bb), hazardous waste (bbbb), urban waste (cccc), disposal (cc),
  granular waste (yyy), and the three kinds of packaging of n.º 3.
* 23 n.ºs 2 and 4: one year to draw up multimunicipal/intermunicipal plans; 20 days for the opinion.
* 24: evaluation at least every six years.
* 27: public consultation: when it applies, 20 to 40 days, publicity, availability on the Portal.
* 29: consultation report in 10 days (contents), written answers in 5 days.
* 33: minimum technical requirements for storage and sorting of waste (a) to f)).
* 38: internal waste plans: who must have one, approval deadline (30 working days), health departments (30 days).
* 45: hospital waste plan (90 days), hazard groups, on-site incineration, cytostatics at 1100 ºC.
* 47: colour of containers, storage capacity (3 days) and refrigeration (up to 7 days), emergency plan (1 t/month).
* 50: recycled content (5 % by volume) in public works.
* 52: duties of the contractor, hazardous construction waste at most three months on site.
* 53: construction and demolition waste plan: when required, deposit or fee, return, contents, changes.
* 54: waste transfer: forms, register number, copy sent five days before the start.
* 55: hospital waste transfers into the region: opinion of the health department (15 working days),
  requested within 5 working days.

## Modelling choices and readings
* Periods in "dias" are counted in calendar days from the date given (`Date.addDays`); the statute does not
  say otherwise and the DLR does not refer to the CPA. Periods in "dias úteis" use `Law.Prazos.addC` with a
  business-day predicate `biz` (a parameter: calendar). Periods in months/years use `Law.Prazos.addMonths`.
* Facts for the administration or the producer to judge ("tecnicamente exequível", "devidamente fundamentado",
  "quando apropriado", "se justifica") are `Bool` inputs.
* 4 n.º 1 i) ii) «vida útil superior a um ano» and 33 f) «duração superior a um mês» are counted
  between the two dates (`addMonths`, Código Civil art. 279 c)): over the period is an end after the
  corresponding day.
* 4 n.º 2: exclusion a) has no time limit; b) three years and c) one year are strict ("inferior a")
  and are given in whole months of storage.
  The exclusion prevails over n.º 1 i) ii) (permanent installation used for temporary storage).
* 27 n.º 3: "meios electrónicos ... nomeadamente publicação na página da Internet ... e da publicação de
  anúncios" is read cumulatively (website and notices in two successive editions of a regional newspaper); the
  alternative reading (electronic means only) is `Leitura27.soEletronica`.
* 27 n.º 4: "não prejudica" is read as: a period fixed by specific legislation must also be met.
* 47 n.º 3: the period that may be altered is not identified ("o prazo referido na alínea b)"); both the
  3 days and the 7 days are carried by `Prazo47`, and the approved pair replaces the default.
* 50 n.º 3: "quantidade total de matérias-primas usadas em obra" read with or without the recycled materials
  in the total (`Leitura50`).

## Findings
None.

## Observations (not claimed as errors)
* `leituras50_diferem`: the two readings of the 5 % denominator differ (e.g. 20 of 400 volume units).
* `n3_nunca_depois_de_n2`: art. 38 n.º 3 gives the health departments 30 days, n.º 2 gives the environmental
  authority 30 working days; the first is never later than the second.
* `parecer_55_no_limite`: with the opinion requested on the last allowed day, the opinion is due on the 20th
  working day after the notification.
* 38 n.º 2 and 55 n.º 1: the statute does not say what follows silence of the authority.

## Left out
* The other definitions of art. 4 n.º 1 (verbal, they define terms by description or refer to other acts),
  38 n.º 5, 53 n.º 8 (model on the Portal), 54 n.º 5 (communication to the national authority),
  45 n.º 2 beyond the naming of the technical manager, 23 n.º 1 and n.º 3 (content, procedure by reference).
-/

namespace Law.Acts.DLR_29_2011_A.P001
open Law Law.Date Law.Prazos

/-- `n` working days after `d`, for the business-day predicate `biz` over day numbers. -/
def diasUteisApos (biz : Nat → Bool) (d : Date) (n : Nat) : Date :=
  Date.ofDays (addC biz d.toDays n)

/-! ## Article 4: definitions -/

/-- What a temporary use of an installation is for (art. 4 n.º 2). -/
inductive FinalidadeUso
  | prepararTransporte
  | antesValorizacaoOuTratamento
  | antesEliminacao
  deriving DecidableEq, Repr

/-- An installation, for the definition of landfill. Its useful life runs from `inicioVida` to
`fimVida`; `uso` is the temporary use made of it, with the duration in months of the storage. -/
structure Instalacao where
  deposicaoParaEliminacao : Bool
  inicioVida : Date
  fimVida : Date
  uso : Option (FinalidadeUso × Nat)

/-- Source: DLR 29/2011/A [decreto] art. 4 n.º 2 (vigor 1900-01-01). Uses excluded from the definition of
landfill: a) unloading to prepare transport (no time limit); b) storage before recovery or treatment under
three years (36 months); c) storage before disposal under one year (12 months). -/
def usoExcluidoDeAterro (f : FinalidadeUso) (meses : Nat) : Bool :=
  match f with
  | .prepararTransporte => true
  | .antesValorizacaoOuTratamento => decide (meses < 36)
  | .antesEliminacao => decide (meses < 12)

/-- Source: DLR 29/2011/A [decreto] art. 4 n.º 1 i) (vigor 1900-01-01). A permanent installation is one whose
useful life exceeds one year. -/
def instalacaoPermanente (i : Instalacao) : Bool := decide (addMonths i.inicioVida 12 < i.fimVida)

/-- Source: DLR 29/2011/A [decreto] art. 4 n.º 1 i) and n.º 2 (vigor 1900-01-01). Landfill: an installation
for disposal by deposit, or a permanent installation used for temporary storage, unless the use is one of the
exclusions of n.º 2. -/
def eAterro (i : Instalacao) : Bool :=
  (i.deposicaoParaEliminacao || (instalacaoPermanente i && i.uso.isSome)) &&
  !(match i.uso with
    | some (f, m) => usoExcluidoDeAterro f m
    | none => false)

/-- A useful life of one year to the day is not permanent; one year and twenty days is. -/
example : eAterro ⟨false, ⟨2026, 3, 2⟩, ⟨2027, 3, 2⟩, some (.antesEliminacao, 12)⟩ = false ∧
    eAterro ⟨false, ⟨2026, 3, 2⟩, ⟨2027, 3, 22⟩, some (.antesEliminacao, 12)⟩ = true := by
  decide +kernel

/-- Source: DLR 29/2011/A [decreto] art. 4 n.º 1 ttt) (vigor 1900-01-01). Waste: any substance or object that
the holder discards, intends to discard or is obliged to discard. -/
def eResiduo (desfazSe temIntencao temObrigacao : Bool) : Bool := desfazSe || temIntencao || temObrigacao

/-- Source: DLR 29/2011/A [decreto] art. 4 n.º 1 bb) (vigor 1900-01-01). Waste holder: the producer or the
person (natural or legal) who has the waste in its possession. -/
def eDetentor (eProdutor temNaSuaPosse : Bool) : Bool := eProdutor || temNaSuaPosse

/-- Source: DLR 29/2011/A [decreto] art. 4 n.º 1 bbbb) (vigor 1900-01-01). Hazardous waste: at least one of
the hazard characteristics of annex III is present (one entry per characteristic). -/
def eResiduoPerigoso (caracteristicas : List Bool) : Bool := caracteristicas.any id

/-- Source: DLR 29/2011/A [decreto] art. 4 n.º 1 cccc) (vigor 1900-01-01). Urban waste: from households, or
similar in nature or composition to household waste. -/
def eResiduoUrbano (deHabitacoes similarNaturezaOuComposicao : Bool) : Bool :=
  deHabitacoes || similarNaturezaOuComposicao

/-- Source: DLR 29/2011/A [decreto] art. 4 n.º 1 cc) (vigor 1900-01-01). Disposal: any operation that is not
recovery, even if it secondarily recovers substances or energy. -/
def eEliminacao (eValorizacao : Bool) : Bool := !eValorizacao

/-- Source: DLR 29/2011/A [decreto] art. 4 n.º 1 yyy) (vigor 1900-01-01). Granular waste: not monolithic,
liquid or sludge. -/
def eResiduoGranular (monolitico liquido lama : Bool) : Bool := !(monolitico || liquido || lama)

/-- The three kinds of packaging of art. 4 n.º 3. -/
inductive TipoEmbalagem | venda | grupada | transporte
  deriving DecidableEq, Repr

/-- The facts that decide the kind of a packaging. -/
structure Embalagem where
  /-- designed as a sales unit for the final user or consumer at the point of purchase -/
  unidadeDeVendaNoPontoDeCompra : Bool
  /-- designed as a grouping, at the point of purchase, of a number of sales units -/
  grupagemNoPontoDeCompra : Bool
  /-- designed to ease handling and transport of sales units or groupings, to avoid physical damage -/
  facilitaMovimentacaoETransporte : Bool
  /-- a container for road, rail, sea or air transport -/
  contentorDeTransporteModal : Bool

/-- Source: DLR 29/2011/A [decreto] art. 4 n.º 3 a), b), c) (vigor 1900-01-01). The kinds a packaging has:
sales (primary), grouped (secondary), transport (tertiary), the latter never a road/rail/sea/air container. -/
def tiposDeEmbalagem (e : Embalagem) : List TipoEmbalagem :=
  (if e.unidadeDeVendaNoPontoDeCompra then [TipoEmbalagem.venda] else []) ++
  (if e.grupagemNoPontoDeCompra then [TipoEmbalagem.grupada] else []) ++
  (if e.facilitaMovimentacaoETransporte && !e.contentorDeTransporteModal then [TipoEmbalagem.transporte] else [])

/-- Source: DLR 29/2011/A [decreto] art. 4 n.º 3 (vigor 1900-01-01). A packaging is covered by the definition
only if it is of at least one of the three kinds. -/
def embalagemAbrangida (e : Embalagem) : Bool := !(tiposDeEmbalagem e).isEmpty

/-- Storage for recovery or treatment under three years is not landfill, even in a permanent installation. -/
theorem armazenagem_valorizacao_nao_e_aterro (i : Instalacao) (m : Nat)
    (h : i.uso = some (.antesValorizacaoOuTratamento, m)) (hm : m < 36) (hd : i.deposicaoParaEliminacao = false) :
    eAterro i = false := by
  simp [eAterro, h, usoExcluidoDeAterro, hm, hd]

/-- Exactly at three years (storage before recovery) or one year (before disposal), in a permanent
installation, the use is landfill: the exclusions are strict. -/
theorem limites_estritos_do_n2 :
    let dois_anos (uso : FinalidadeUso × Nat) : Instalacao :=
      ⟨false, ⟨2026, 3, 2⟩, ⟨2028, 3, 2⟩, some uso⟩
    eAterro (dois_anos (.antesValorizacaoOuTratamento, 36)) = true ∧
    eAterro (dois_anos (.antesValorizacaoOuTratamento, 35)) = false ∧
    eAterro (dois_anos (.antesEliminacao, 12)) = true ∧
    eAterro (dois_anos (.antesEliminacao, 11)) = false := by decide

/-- A transport container is never tertiary packaging, whatever its purpose. -/
theorem contentor_modal_nao_e_terciaria (e : Embalagem) (h : e.contentorDeTransporteModal = true) :
    TipoEmbalagem.transporte ∉ tiposDeEmbalagem e := by
  simp [tiposDeEmbalagem, h]

/-! ## Articles 23 and 24: plans -/

/-- Source: DLR 29/2011/A [decreto] art. 23 n.º 2 (vigor 1900-01-01). Last day to draw up a multimunicipal or
intermunicipal plan: one year from the concession or from the signing of the management contract. -/
def prazoPlanoMultimunicipal (concessaoOuContrato : Date) : Date := addMonths concessaoOuContrato 12

/-- Source: DLR 29/2011/A [decreto] art. 23 n.º 2 (vigor 1900-01-01). The plan was drawn up in time. -/
def planoMultimunicipalEmTempo (concessaoOuContrato elaboracao : Date) : Bool :=
  decide (elaboracao ≤ prazoPlanoMultimunicipal concessaoOuContrato)

/-- Source: DLR 29/2011/A [decreto] art. 23 n.º 4 (vigor 1900-01-01). Last day for the environmental
authority's opinion on a municipal action plan: 20 days from entry at the authority. -/
def prazoParecerPlanoMunicipal (entradaNaAutoridade : Date) : Date := addDays entradaNaAutoridade 20

/-- Source: DLR 29/2011/A [decreto] art. 24 (vigor 1900-01-01). Last day of the next evaluation of the
regional strategic plan and of the multimunicipal, intermunicipal and municipal action plans: six years
(72 months) after the last. -/
def prazoAvaliacaoPlano (ultimaAvaliacao : Date) : Date := addMonths ultimaAvaliacao 72

/-- Source: DLR 29/2011/A [decreto] art. 24 (vigor 1900-01-01). The evaluation is overdue on `hoje`. -/
def avaliacaoEmAtraso (ultimaAvaliacao hoje : Date) : Bool :=
  decide (prazoAvaliacaoPlano ultimaAvaliacao < hoje)

/-- Source: DLR 29/2011/A [decreto] art. 24 (vigor 1900-01-01). The plan must be revised after an evaluation
if revision is necessary to meet the targets set for prevention, reuse and recycling. -/
def revisaoObrigatoria (revisaoNecessariaParaAsMetas : Bool) : Bool := revisaoNecessariaParaAsMetas

/-! ## Articles 27 and 29: public consultation -/

/-- Readings of the publicity required by art. 27 n.º 3. -/
inductive Leitura27 | cumulativa | soEletronica
  deriving DecidableEq, Repr

/-- Source: DLR 29/2011/A [decreto] art. 27 n.º 1 (vigor 1900-01-01). The consultation procedure of art. 27
applies to a plan or programme not subject to environmental assessment under DLR 30/2010/A. -/
def aplicaConsultaDoArtigo27 (sujeitoAAmbiental : Bool) : Bool := !sujeitoAAmbiental

/-- Source: DLR 29/2011/A [decreto] art. 27 n.º 3 (vigor 1900-01-01). The duration of the consultation is
not under 20 nor over 40 days. -/
def duracaoConsultaValida (dias : Nat) : Bool := decide (20 ≤ dias) && decide (dias ≤ 40)

/-- Source: DLR 29/2011/A [decreto] art. 27 n.º 3 (vigor 1900-01-01). Publicity of the consultation and its
duration: on the entity's website and in notices in at least two successive editions of a regional
newspaper (cumulative reading), or by electronic means alone. -/
def publicidadeConsultaValida (l : Leitura27) (nosMeiosEletronicos : Bool) (edicoesSucessivasJornal : Nat) : Bool :=
  match l with
  | .cumulativa => nosMeiosEletronicos && decide (2 ≤ edicoesSucessivasJornal)
  | .soEletronica => nosMeiosEletronicos

/-- Source: DLR 29/2011/A [decreto] art. 27 n.º 3 and n.º 4 (vigor 1900-01-01). The consultation period is
valid: within 20 to 40 days and, when specific legislation fixes a period (`some (min, max)`), within that too. -/
def prazoConsultaConforme (dias : Nat) (legislacaoEspecifica : Option (Nat × Nat)) : Bool :=
  duracaoConsultaValida dias &&
    (match legislacaoEspecifica with
     | none => true
     | some (lo, hi) => decide (lo ≤ dias) && decide (dias ≤ hi))

/-- Source: DLR 29/2011/A [decreto] art. 27 n.º 5 (vigor 1900-01-01). During the consultation the plan or
programme must be on the Regional Government Portal when it is the direct or indirect responsibility of the
regional administration, and in the places indicated by the entity responsible. -/
def disponivelNoPortalObrigatorio (responsabilidadeDaAdministracaoRegional : Bool) : Bool :=
  responsabilidadeDaAdministracaoRegional

/-- Source: DLR 29/2011/A [decreto] art. 29 n.º 1 (vigor 1900-01-01). Last day for the consultation report:
10 days after the consultation was held. -/
def prazoRelatorioConsulta (fimDaConsulta : Date) : Date := addDays fimDaConsulta 10

/-- Source: DLR 29/2011/A [decreto] art. 29 n.º 1 a), b), c) (vigor 1900-01-01). The report has the
mandatory contents: a) the publicity means; b) the comments received and their weighing, with reasons for not
accepting them, and the summary of the opinions and their representativeness; c) the results of the
consultations on cross-border impacts, when there are such impacts. -/
def relatorioConsultaCompleto (meiosDePublicitacao observacoesPonderadasEJustificadas sinteseComRepresentatividade
    resultadosTransfronteiricos impactesTransfronteiricos : Bool) : Bool :=
  meiosDePublicitacao && observacoesPonderadasEJustificadas && sinteseComRepresentatividade &&
    (!impactesTransfronteiricos || resultadosTransfronteiricos)

/-- Source: DLR 29/2011/A [decreto] art. 29 n.º 2 (vigor 1900-01-01). Last day to answer in writing the
requests for clarification made in writing, during the consultation, by identified interested parties: five
days after the report was concluded. -/
def prazoRespostaEsclarecimentos (conclusaoRelatorio : Date) : Date := addDays conclusaoRelatorio 5

/-- Source: DLR 29/2011/A [decreto] art. 29 n.º 2 (vigor 1900-01-01). A written answer is owed for a request
made in writing, by an interested party duly identified, during the consultation. -/
def respostaDevida (porEscrito interessadoIdentificado duranteAConsulta : Bool) : Bool :=
  porEscrito && interessadoIdentificado && duranteAConsulta

/-- The valid durations of the consultation are exactly 20 to 40 days. -/
theorem duracao_consulta_iff (d : Nat) : duracaoConsultaValida d = true ↔ 20 ≤ d ∧ d ≤ 40 := by
  simp [duracaoConsultaValida]

/-- Specific legislation can only narrow the 20-to-40-day window, never widen it. -/
theorem legislacao_especifica_so_restringe (d : Nat) (e : Option (Nat × Nat))
    (h : prazoConsultaConforme d e = true) : duracaoConsultaValida d = true := by
  unfold prazoConsultaConforme at h
  simp only [Bool.and_eq_true] at h
  exact h.1

/-- The two readings of the publicity differ when the website is used and the notices are fewer than two. -/
theorem leituras27_diferem :
    publicidadeConsultaValida .cumulativa true 1 = false ∧ publicidadeConsultaValida .soEletronica true 1 = true := by
  decide

/-! ## Article 33: storage and sorting of waste -/

/-- The facts about a place where waste is stored or sorted. -/
structure LocalDeArmazenagem where
  /-- hazardous / inert waste being handled -/
  residuoPerigoso : Bool
  residuoInerte : Bool
  /-- the waste is liquid -/
  liquido : Bool
  /-- is the area one of sorting (otherwise storage) -/
  eTriagem : Bool
  coberto : Bool
  pavimentado : Bool
  /-- separate from non-hazardous waste -/
  separadoDeNaoPerigosos : Bool
  vedado : Bool
  acessoRestrito : Bool
  superficieImpermeavel : Bool
  sistemaRecolhaDrenagemETratamento : Bool
  /-- decanters and oil/grease separators are appropriate / are installed -/
  decantadoresApropriados : Bool
  decantadoresInstalados : Bool
  contentoresEstanquesParedeDuplaOuBacia : Bool
  equipamentoContencaoDerrames : Bool
  protegidoDeIntemperies : Bool
  pisoImpermeabilizado : Bool

/-- Source: DLR 29/2011/A [decreto] art. 33 a) (vigor 1900-01-01). Non-hazardous waste is stored and sorted in
a covered, paved place; the requirements are not compulsory for inert waste. -/
def requisito33a (l : LocalDeArmazenagem) : Bool :=
  l.residuoPerigoso || l.residuoInerte || (l.coberto && l.pavimentado)

/-- Source: DLR 29/2011/A [decreto] art. 33 b) (vigor 1900-01-01). Hazardous waste is stored apart from
non-hazardous waste. -/
def requisito33b (l : LocalDeArmazenagem) : Bool := !l.residuoPerigoso || l.separadoDeNaoPerigosos

/-- Source: DLR 29/2011/A [decreto] art. 33 c) (vigor 1900-01-01). Hazardous waste is stored in a covered,
fenced place with restricted access and an impermeable surface, with a system for collection, drainage and
treatment of waste water and spills and, when appropriate, decanters and oil and grease separators. -/
def requisito33c (l : LocalDeArmazenagem) : Bool :=
  !l.residuoPerigoso ||
    (l.coberto && l.vedado && l.acessoRestrito && l.superficieImpermeavel && l.sistemaRecolhaDrenagemETratamento &&
      (!l.decantadoresApropriados || l.decantadoresInstalados))

/-- Source: DLR 29/2011/A [decreto] art. 33 d) (vigor 1900-01-01). Liquid hazardous waste is stored in
double-walled watertight containers or in containers with a retention basin, with spill-containment
equipment suited to its physical and chemical characteristics at the place. -/
def requisito33d (l : LocalDeArmazenagem) : Bool :=
  !(l.residuoPerigoso && l.liquido) || (l.contentoresEstanquesParedeDuplaOuBacia && l.equipamentoContencaoDerrames)

/-- Source: DLR 29/2011/A [decreto] art. 33 e) (vigor 1900-01-01). For hazardous waste the sorting area is
covered, protected from the weather, with an impermeable floor, a system for collection, drainage and
treatment of waste water and spills and, when appropriate, decanters and oil and grease separators. -/
def requisito33e (l : LocalDeArmazenagem) : Bool :=
  !(l.residuoPerigoso && l.eTriagem) ||
    (l.coberto && l.protegidoDeIntemperies && l.pisoImpermeabilizado && l.sistemaRecolhaDrenagemETratamento &&
      (!l.decantadoresApropriados || l.decantadoresInstalados))

/-- Source: DLR 29/2011/A [decreto] art. 33 f) (vigor 1900-01-01). Every container used for storage shows the
waste by common name and LER code; the producer, the carrier and the filling date (if storage lasts over a
month) are only recommended. -/
def requisito33f (nomeComum codigoLER : Bool) : Bool := nomeComum && codigoLER

/-- Source: DLR 29/2011/A [decreto] art. 33 f) (vigor 1900-01-01). The recommended filling date on the
container applies when storage, from `inicio` to `fim`, lasts over a month (the producer and carrier
are recommended in any case); not a condition of compliance. -/
def recomendacao33f (inicio fim : Date) : Bool := decide (addMonths inicio 1 < fim)

/-- One month to the day is not over a month; one month and twenty days is. -/
example : recomendacao33f ⟨2026, 3, 2⟩ ⟨2026, 4, 2⟩ = false ∧
    recomendacao33f ⟨2026, 3, 2⟩ ⟨2026, 4, 22⟩ = true := by
  decide +kernel

/-- Source: DLR 29/2011/A [decreto] art. 33 (vigor 1900-01-01). Minimum technical requirements met: a) to e)
for the place and f) for the containers. -/
def armazenagemConforme (l : LocalDeArmazenagem) (nomeComum codigoLER : Bool) : Bool :=
  requisito33a l && requisito33b l && requisito33c l && requisito33d l && requisito33e l && requisito33f nomeComum codigoLER

/-- A non-hazardous, non-inert waste in a place that is not covered fails a). -/
theorem nao_perigoso_nao_inerte_exige_cobertura (l : LocalDeArmazenagem)
    (hp : l.residuoPerigoso = false) (hi : l.residuoInerte = false) (hc : l.coberto = false) :
    requisito33a l = false := by
  simp [requisito33a, hp, hi, hc]

/-- Only waste that is hazardous can be required to be fenced: for non-hazardous waste b) to e) hold
trivially. -/
theorem so_perigosos_tem_b_a_e (l : LocalDeArmazenagem) (h : l.residuoPerigoso = false) :
    requisito33b l = true ∧ requisito33c l = true ∧ requisito33d l = true ∧ requisito33e l = true := by
  simp [requisito33b, requisito33c, requisito33d, requisito33e, h]

/-! ## Article 38: internal prevention and management plans -/

/-- Source: DLR 29/2011/A [decreto] art. 38 n.º 1 (vigor 1900-01-01). A waste producer subject to
registration in the Regional Waste Information System (article 161 n.º 1) must draw up and implement an
internal plan. -/
def obrigadoAPlanoInterno (sujeitoAoRegistoSRIR : Bool) : Bool := sujeitoAoRegistoSRIR

/-- Source: DLR 29/2011/A [decreto] art. 38 n.º 2 (vigor 1900-01-01). The plan of an installation that
produces hazardous waste is sent to the environmental authority for approval. -/
def planoPrecisaAprovacao (produzResiduosPerigosos : Bool) : Bool := produzResiduosPerigosos

/-- Source: DLR 29/2011/A [decreto] art. 38 n.º 2 (vigor 1900-01-01). Last day for the environmental
authority to rule: 30 working days after the plan is sent. -/
def prazoAprovacaoPlanoInterno (biz : Nat → Bool) (envio : Date) : Date := diasUteisApos biz envio 30

/-- Which department of the regional administration must see a hospital plan first (art. 38 n.º 3). -/
inductive Saude | humana | animal
  deriving DecidableEq, Repr

/-- Source: DLR 29/2011/A [decreto] art. 38 n.º 3 (vigor 1900-01-01). Installations producing hazardous
hospital waste: the plan is first sent to the department for human health or for animal health, depending
on whether the waste comes from activities related to humans or to animals. -/
def departamentoDeSaudeCompetente (origemHumana : Bool) : Saude := if origemHumana then .humana else .animal

/-- Source: DLR 29/2011/A [decreto] art. 38 n.º 3 (vigor 1900-01-01). Last day for the health department to
rule: 30 days (calendar) after the plan is sent. -/
def prazoParecerSaude (envio : Date) : Date := addDays envio 30

/-- Source: DLR 29/2011/A [decreto] art. 38 n.º 4 (vigor 1900-01-01). The plan is available at the
installation for inspection and known to every employee. -/
def planoDisponivelEConhecido (disponivelNaInstalacao conhecidoDeTodosOsFuncionarios : Bool) : Bool :=
  disponivelNaInstalacao && conhecidoDeTodosOsFuncionarios

/-- For every calendar and every start day `s` (as a day number), 30 calendar days (art. 38 n.º 3) end no
later than 30 working days (n.º 2). -/
theorem n3_nunca_depois_de_n2 (biz : Nat → Bool) (s : Nat) : s + 30 ≤ addC biz s 30 := addC_ge biz s 30

/-! ## Article 45: hospital waste -/

/-- Hazard groups of hospital waste (annex V). -/
inductive GrupoHospitalar | i | ii | iii | iv
  deriving DecidableEq, Repr

/-- Legal classes of hospital waste (art. 45 n.º 5). -/
inductive ClasseResiduo | urbanoOuEquiparado | perigoso
  deriving DecidableEq, Repr

/-- Source: DLR 29/2011/A [decreto] art. 45 n.º 5 (vigor 1900-01-01). Groups I and II are urban waste or
equivalent; groups III and IV are hazardous waste. -/
def classeDoGrupo : GrupoHospitalar → ClasseResiduo
  | .i | .ii => .urbanoOuEquiparado
  | .iii | .iv => .perigoso

/-- Source: DLR 29/2011/A [decreto] art. 45 n.º 1 and n.º 2 (vigor 1900-01-01). Each health-care unit and
other producer of hospital waste has an internal plan (article 39) that provides for an autonomous circuit and
names the technical manager. -/
def planoHospitalarConforme (temPlano circuitoAutonomo indicaResponsavelTecnico : Bool) : Bool :=
  temPlano && circuitoAutonomo && indicaResponsavelTecnico

/-- Source: DLR 29/2011/A [decreto] art. 45 n.º 3 (vigor 1900-01-01). Last day to submit the plan for
approval: 90 days after the start of activity or after any change in the premises or operation. -/
def prazoSubmissaoPlanoHospitalar (inicioOuAlteracao : Date) : Date := addDays inicioOuAlteracao 90

/-- Source: DLR 29/2011/A [decreto] art. 45 n.º 6 (vigor 1900-01-01). Hospital waste may be incinerated on
site when this is acceptable in terms of waste management, provided for in the internal plan and authorised
by the environmental authority. -/
def incineracaoNoLocalAdmissivel (aceitavelNaGestao previstaNoPlano autorizada : Bool) : Bool :=
  aceitavelNaGestao && previstaNoPlano && autorizada

/-- Source: DLR 29/2011/A [decreto] art. 45 n.º 7 (vigor 1900-01-01). Once the on-site incineration is
approved, cytostatics and waste containing them are incinerated only at a temperature of at least 1100 ºC. -/
def incineracaoCitostaticosValida (aprovada : Bool) (temperaturaC : Nat) : Bool :=
  aprovada && decide (1100 ≤ temperaturaC)

/-- Groups I and II are never hazardous by classification; groups III and IV always are. -/
theorem classe_por_grupo (g : GrupoHospitalar) :
    classeDoGrupo g = .perigoso ↔ (g = .iii ∨ g = .iv) := by
  cases g <;> simp [classeDoGrupo]

/-! ## Article 47: storage and packaging of hospital waste -/

/-- Container colours. -/
inductive Cor | preta | branca | vermelha
  deriving DecidableEq, Repr

/-- A container used for hospital waste. -/
structure Recipiente where
  cor : Cor
  indicativoRiscoBiologicoVisivel : Bool
  imperfuravel : Bool

/-- Source: DLR 29/2011/A [decreto] art. 47 n.º 1 a), b), c) (vigor 1900-01-01). Colour of the container by
group: I and II black; III white with a clearly visible biological-risk mark; IV red, except sharp and
piercing materials, which go in puncture-proof containers designed for the purpose. -/
def acondicionamentoConforme (g : GrupoHospitalar) (cortanteOuPerfurante : Bool) (r : Recipiente) : Bool :=
  match g with
  | .i | .ii => decide (r.cor = Cor.preta)
  | .iii => decide (r.cor = Cor.branca) && r.indicativoRiscoBiologicoVisivel
  | .iv => if cortanteOuPerfurante then r.imperfuravel else decide (r.cor = Cor.vermelha)

/-- Source: DLR 29/2011/A [decreto] art. 47 n.º 1 d) (vigor 1900-01-01). Containers for storing and
transporting groups III and IV are easy to handle, shock resistant, watertight and hermetically closed even
when tilted, and, if multiple-use, easy to wash and disinfect. -/
def contentorGrupoIIIouIVConforme (manuseavel resistenteAoChoque estanque hermeticoMesmoInclinado
    usoMultiplo lavavelEDesinfectavel : Bool) : Bool :=
  manuseavel && resistenteAoChoque && estanque && hermeticoMesmoInclinado && (!usoMultiplo || lavavelEDesinfectavel)

/-- Source: DLR 29/2011/A [decreto] art. 47 n.º 2 a) and c) (vigor 1900-01-01). Storage place: a specific
place for groups I and II, separate from III and IV, which are signposted; easy access and cleaning; accidental
spills can be safely contained inside. -/
def localArmazenamentoConforme (especificoParaIeII separadoDeIIIeIV sinalizado acessoELimpezaFaceis
    derramesContidos : Bool) : Bool :=
  especificoParaIeII && separadoDeIIIeIV && sinalizado && acessoELimpezaFaceis && derramesContidos

/-- Periods of art. 47 n.º 2 b), in days of production: the minimum capacity (3) and the maximum storage
with refrigeration (7). -/
structure Prazo47 where
  base : Nat
  maximo : Nat

/-- Source: DLR 29/2011/A [decreto] art. 47 n.º 2 b) (vigor 1900-01-01). The default periods: 3 and 7 days. -/
def prazo47PorOmissao : Prazo47 := ⟨3, 7⟩

/-- Source: DLR 29/2011/A [decreto] art. 47 n.º 3 (vigor 1900-01-01). The period may be changed if duly
justified by the producer and approved by the environmental authority, after hearing the health department;
otherwise the default applies. -/
def prazo47Aplicavel (proposto : Prazo47) (fundamentadoPeloProdutor aprovadoPelaAutoridade ouvidaASaude : Bool) : Prazo47 :=
  if fundamentadoPeloProdutor && aprovadoPelaAutoridade && ouvidaASaude then proposto else prazo47PorOmissao

/-- Source: DLR 29/2011/A [decreto] art. 47 n.º 2 b) (vigor 1900-01-01). The storage place is sized for at
least the base period of production. -/
def capacidadeMinimaOk (p : Prazo47) (capacidadeEmDiasDeProducao : Nat) : Bool :=
  decide (p.base ≤ capacidadeEmDiasDeProducao)

/-- Source: DLR 29/2011/A [decreto] art. 47 n.º 2 b) (vigor 1900-01-01). Waste may be kept for up to the base
period without refrigeration; beyond it, up to the maximum, only if the installation has adequate
refrigeration; never beyond the maximum. -/
def permanenciaAdmissivel (p : Prazo47) (diasArmazenados : Nat) (refrigeracaoAdequada : Bool) : Bool :=
  decide (diasArmazenados ≤ p.base) || (decide (diasArmazenados ≤ p.maximo) && refrigeracaoAdequada)

/-- Source: DLR 29/2011/A [decreto] art. 47 n.º 4 and n.º 5 (vigor 1900-01-01). An emergency plan is
required when the installation handles more than 1 t (1000 kg) of waste per month, or whenever the
environmental authority considers it justified by the hazard or specificity of the waste. -/
def planoEmergenciaObrigatorio (quilosPorMes : Nat) (autoridadeConsideraJustificado : Bool) : Bool :=
  decide (1000 < quilosPorMes) || autoridadeConsideraJustificado

/-- With the default periods, nothing may be stored beyond 7 days, refrigerated or not. -/
theorem nunca_alem_de_7_dias (d : Nat) (r : Bool) (h : 7 < d) :
    permanenciaAdmissivel prazo47PorOmissao d r = false := by
  simp [permanenciaAdmissivel, prazo47PorOmissao]
  omega

/-- Refrigeration only matters between 4 and 7 days: up to 3 days it is not needed, and it never makes
storage beyond 7 days possible. -/
theorem refrigeracao_so_conta_entre_4_e_7 (d : Nat) (r : Bool) :
    permanenciaAdmissivel prazo47PorOmissao d r = true ↔
      d ≤ 3 ∨ (d ≤ 7 ∧ r = true) := by
  simp [permanenciaAdmissivel, prazo47PorOmissao]

/-- Exactly 1000 kg a month does not require the plan; 1001 does. -/
theorem emergencia_so_acima_de_1_tonelada :
    planoEmergenciaObrigatorio 1000 false = false ∧ planoEmergenciaObrigatorio 1001 false = true := by decide

/-! ## Articles 50, 52 and 53: construction and demolition waste -/

/-- Readings of the 5 % of art. 50 n.º 3. -/
inductive Leitura50 | sobreTotalDosMateriais | sobreMateriaisVirgens
  deriving DecidableEq, Repr

/-- Source: DLR 29/2011/A [decreto] art. 50 n.º 3 (vigor 1900-01-01). At least 5 % by volume of recycled
materials, or materials incorporating recycled materials, in relation to the total raw materials used in the
work: with the recycled in the total, or against the virgin materials only. -/
def cumpreCincoPorCento (l : Leitura50) (volumeReciclado volumeVirgem : Nat) : Bool :=
  match l with
  | .sobreTotalDosMateriais => decide (5 * (volumeReciclado + volumeVirgem) ≤ 100 * volumeReciclado)
  | .sobreMateriaisVirgens => decide (5 * volumeVirgem ≤ 100 * volumeReciclado)

/-- Source: DLR 29/2011/A [decreto] art. 50 n.º 3 (vigor 1900-01-01). The use of at least 5 % recycled
material is mandatory, where technically feasible, in the contracting of construction and maintenance works
of infrastructure under the Código dos Contratos Públicos. -/
def reciclagem50Obrigatoria (tecnicamenteExequivel contratoAoAbrigoDoCCP : Bool) : Bool :=
  tecnicamenteExequivel && contratoAoAbrigoDoCCP

/-- Source: DLR 29/2011/A [decreto] art. 50 n.º 3 (vigor 1900-01-01). Compliance of a work: the obligation
does not apply, or the 5 % is met. -/
def obra50Conforme (l : Leitura50) (tecnicamenteExequivel contratoAoAbrigoDoCCP : Bool)
    (volumeReciclado volumeVirgem : Nat) : Bool :=
  !reciclagem50Obrigatoria tecnicamenteExequivel contratoAoAbrigoDoCCP || cumpreCincoPorCento l volumeReciclado volumeVirgem

/-- Source: DLR 29/2011/A [decreto] art. 52 a), b), c), e) (vigor 1900-01-01). Duties of the contractor or
concessionaire in executing the plan: promote reuse and incorporation of recycled material; an adequate
containment system for selective management; sorting on site of what cannot be reused, by flows and
materials, for recycling or other recovery; a register of waste and destination kept with the site book, with
the receipts from a licensed operator whenever there is a transfer. -/
def deveresDoEmpreiteiro (promoveReutilizacaoEReciclados sistemaDeAcondicionamento triagemEmObra registoComLivroDeObra
    houveTransferencia recibosDeOperadorLicenciado : Bool) : Bool :=
  promoveReutilizacaoEReciclados && sistemaDeAcondicionamento && triagemEmObra && registoComLivroDeObra &&
    (!houveTransferencia || recibosDeOperadorLicenciado)

/-- Source: DLR 29/2011/A [decreto] art. 52 d) (vigor 1900-01-01). Hazardous construction and demolition
waste stays on site no longer than three months: last day of stay. -/
def prazoPermanenciaPerigososEmObra (entrada : Date) : Date := addMonths entrada 3

/-- Source: DLR 29/2011/A [decreto] art. 52 d) (vigor 1900-01-01). Stay on site as short as possible; for
hazardous waste, not over three months. -/
def permanenciaEmObraConforme (perigoso : Bool) (entrada saida : Date) : Bool :=
  !perigoso || decide (saida ≤ prazoPermanenciaPerigososEmObra entrada)

/-- Source: DLR 29/2011/A [decreto] art. 53 n.º 1 (vigor 1900-01-01). The execution project is accompanied by
a plan for prevention and management of construction and demolition waste in public works and concessions
and in works subject to licence or prior communication under the urbanisation and building regime. -/
def planoRCDObrigatorio (obraPublicaOuConcessao sujeitaALicenca sujeitaAComunicacaoPrevia : Bool) : Bool :=
  obraPublicaOuConcessao || sujeitaALicenca || sujeitaAComunicacaoPrevia

/-- Source: DLR 29/2011/A [decreto] art. 53 n.º 2 (vigor 1900-01-01). For private works subject to licence
or prior communication, before issuing the permit or authorisation the municipality collects a deposit or fee
proportional to the quantity and hazardousness of the waste. -/
def caucaoOuTaxaDevida (obraParticular sujeitaALicencaOuComunicacao : Bool) : Bool :=
  obraParticular && sujeitaALicencaOuComunicacao

/-- Source: DLR 29/2011/A [decreto] art. 53 n.º 2 (vigor 1900-01-01). "Proporcional à quantidade e
perigosidade": the amount does not decrease when either the quantity or the hazardousness increases. -/
def ProporcionalAQuantidadeEPerigosidade (valor : Nat → Nat → Nat) : Prop :=
  ∀ q q' p p', q ≤ q' → p ≤ p' → valor q p ≤ valor q' p'

/-- Source: DLR 29/2011/A [decreto] art. 53 n.º 3 (vigor 1900-01-01). The deposit is returned to the owner of
the work on presenting, at the end of the work, the guides proving delivery of the waste to a licensed
operator. -/
def caucaoDevolvida (guiasDeEntregaApresentadas : Bool) : Bool := guiasDeEntregaApresentadas

/-- Source: DLR 29/2011/A [decreto] art. 53 n.º 4 (vigor 1900-01-01). Fees are the municipality's own revenue;
so are sums given as deposit and not claimed within 30 days after the end of the work (`reclamada` is the
date of the claim, if any). -/
def caucaoReceitaDoMunicipio (conclusaoDaObra : Date) (reclamada : Option Date) : Bool :=
  match reclamada with
  | none => true
  | some r => decide (addDays conclusaoDaObra 30 < r)

/-- The facts of the mandatory contents of the plan (n.º 5). -/
structure ConteudoPlanoRCD where
  identificaDonoDaObra : Bool
  descricaoDaObra : Bool
  identificaEmpreiteiro : Bool
  origemEIdentificacaoDosReciclados : Bool
  metodologiaDePrevencaoComEstimativa : Bool
  materiaisAReutilizar : Bool
  residuosAProduzirEDestino : Bool
  metodologiaDeTriagemEAcondicionamento : Bool
  estimativaDeCustos : Bool
  compromissoDeLimpeza : Bool

/-- Source: DLR 29/2011/A [decreto] art. 53 n.º 5 a) to f) (vigor 1900-01-01). The plan has all the mandatory
contents; the contractor is identified only after the work is awarded or contracted. -/
def conteudoPlanoCompleto (c : ConteudoPlanoRCD) (obraJaAdjudicada : Bool) : Bool :=
  c.identificaDonoDaObra && c.descricaoDaObra && (!obraJaAdjudicada || c.identificaEmpreiteiro) &&
    c.origemEIdentificacaoDosReciclados && c.metodologiaDePrevencaoComEstimativa && c.materiaisAReutilizar &&
    c.residuosAProduzirEDestino && c.metodologiaDeTriagemEAcondicionamento && c.estimativaDeCustos &&
    c.compromissoDeLimpeza

/-- Who proposes or makes a change to the plan (n.º 6). -/
inductive QuemAltera | donoDaObra | adjudicatarioConcepcaoConstrucao
  deriving DecidableEq, Repr

/-- Source: DLR 29/2011/A [decreto] art. 53 n.º 6 (vigor 1900-01-01). The plan may be changed during
execution, if duly justified: by the owner of the work on the proposal of the waste producer, or, in
design-and-build contracts, by the contractor with the owner's authorisation. -/
def alteracaoDoPlanoAdmissivel (q : QuemAltera) (fundamentada propostaDoProdutor autorizadaPeloDono : Bool) : Bool :=
  fundamentada &&
    (match q with
     | .donoDaObra => propostaDoProdutor
     | .adjudicatarioConcepcaoConstrucao => autorizadaPeloDono)

/-- Source: DLR 29/2011/A [decreto] art. 53 n.º 7 (vigor 1900-01-01). The plan is on site for inspection,
known to everyone involved in the execution, and complemented, as the work proceeds, by copies of the road
transport guides used. -/
def planoNaObraConforme (disponivelNoLocal conhecidoDeTodos complementadoComGuias : Bool) : Bool :=
  disponivelNoLocal && conhecidoDeTodos && complementadoComGuias

/-- The two readings of the 5 % differ: 20 of 400 virgin volume units satisfy one and not the other. -/
theorem leituras50_diferem :
    cumpreCincoPorCento .sobreMateriaisVirgens 20 400 = true ∧
    cumpreCincoPorCento .sobreTotalDosMateriais 20 400 = false := by decide

/-- Every work that meets the 5 % over the total also meets it over the virgin materials only: the second
reading is the weaker. -/
theorem total_implica_virgens (r v : Nat)
    (h : cumpreCincoPorCento .sobreTotalDosMateriais r v = true) :
    cumpreCincoPorCento .sobreMateriaisVirgens r v = true := by
  simp [cumpreCincoPorCento] at *
  omega

/-- A deposit claimed exactly 30 days after the end of the work is not lost; one claimed on day 31 is. -/
theorem caucao_limite_30_dias :
    caucaoReceitaDoMunicipio ⟨2024, 3, 1⟩ (some ⟨2024, 3, 31⟩) = false ∧
    caucaoReceitaDoMunicipio ⟨2024, 3, 1⟩ (some ⟨2024, 4, 1⟩) = true := by decide

/-- Hazardous waste that leaves on the day three months after entry is within the limit; a day later is not. -/
theorem tres_meses_perigosos :
    permanenciaEmObraConforme true ⟨2024, 1, 31⟩ ⟨2024, 4, 30⟩ = true ∧
    permanenciaEmObraConforme true ⟨2024, 1, 31⟩ ⟨2024, 5, 1⟩ = false := by decide

/-! ## Articles 54 and 55: transfers of waste -/

/-- Source: DLR 29/2011/A [decreto] art. 54 n.ºs 1 and 2 (vigor 1900-01-01). The notification file is
complete: the forms available on the Regional Government's website, with the notifier's registration number
in the Regional Waste Information System. -/
def instrucaoNotificacaoCompleta (formulariosApresentados indicaNumeroDeRegistoSRIR : Bool) : Bool :=
  formulariosApresentados && indicaNumeroDeRegistoSRIR

/-- Source: DLR 29/2011/A [decreto] art. 54 n.º 3 (vigor 1900-01-01). Waste in transfers under article 3 n.ºs 2
and 4 of Regulation (EC) 1013/2006, subject to the procedural requirements of its article 18, travels with the
form available on the Regional Government's website. -/
def acompanhadoDeFormulario (abrangidaPeloN2Ou4DoArtigo3 sujeitaAosRequisitosDoArtigo18 formularioAcompanha : Bool) : Bool :=
  !(abrangidaPeloN2Ou4DoArtigo3 && sujeitaAosRequisitosDoArtigo18) || formularioAcompanha

/-- Source: DLR 29/2011/A [decreto] art. 54 n.º 4 (vigor 1900-01-01). For transfers under article 3 n.º 2 of the
Regulation, a copy of the form and a copy of the contract of its article 18 n.º 2 are sent to the environmental
authority at least five days before the transfer starts. -/
def envioAnteriorAoInicio (envio inicioDaTransferencia : Date) (copiaDoFormulario copiaDoContrato : Bool) : Bool :=
  copiaDoFormulario && copiaDoContrato && decide (envio.toDays + 5 ≤ inicioDaTransferencia.toDays)

/-- Source: DLR 29/2011/A [decreto] art. 55 n.º 1 (vigor 1900-01-01). Transfers of hospital waste into the
region, resulting specifically from medical activities and subject, under the Regulation, to prior
notification and written consent, need an opinion of the regional health department. -/
def carecedeParecerDeSaude (paraOTerritorioRegional resultaDeActividadesMedicas sujeitaANotificacaoEConsentimento : Bool) : Bool :=
  paraOTerritorioRegional && resultaDeActividadesMedicas && sujeitaANotificacaoEConsentimento

/-- Source: DLR 29/2011/A [decreto] art. 55 n.º 1 (vigor 1900-01-01). Last day for the opinion: 15 working
days from receipt of the request by the health department. -/
def prazoParecerTransferencia (biz : Nat → Bool) (recepcaoDoPedido : Date) : Date :=
  diasUteisApos biz recepcaoDoPedido 15

/-- Source: DLR 29/2011/A [decreto] art. 55 n.º 2 (vigor 1900-01-01). Last day for the environmental
authority to request the opinion: five working days after the notification is presented. -/
def prazoSolicitacaoDoParecer (biz : Nat → Bool) (apresentacaoDaNotificacao : Date) : Date :=
  diasUteisApos biz apresentacaoDaNotificacao 5

/-- Counting working days in two steps is counting them in one: with the opinion requested on the last
allowed day (5th working day after the notification) and received that day, it is due on the 20th working day
after the notification, for every calendar. -/
theorem parecer_55_no_limite (biz : Nat → Bool) (s : Nat) :
    addC biz (addC biz s 5) 15 = addC biz s 20 := (addC_add biz s 5 15).symm

/-- Five days before the start means the copy must be sent no later than the fifth day before. -/
theorem envio_cinco_dias :
    envioAnteriorAoInicio ⟨2024, 5, 10⟩ ⟨2024, 5, 15⟩ true true = true ∧
    envioAnteriorAoInicio ⟨2024, 5, 11⟩ ⟨2024, 5, 15⟩ true true = false := by decide

end Law.Acts.DLR_29_2011_A.P001
