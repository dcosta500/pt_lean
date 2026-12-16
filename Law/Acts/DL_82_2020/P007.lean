import Law.Common

/-!
# DL 82/2020 (Inventory of public real estate with housing aptitude and the "Bolsa"), batch 007

## Articles formalized
art. 4 (who enters the Inventory: devoluto/disponível and habitational or convertible under the municipal plans;
10-day access duty of DGTF and AT, no statutory period for IRN; free information; interior access only for
devoluto/disponível properties), 6 (6-month platform period, 4-month communication period after the IHRU
notification, 60 days for changes, mandatory lease regimes for State / indirect-administration housing with the
art. 10 n.º 2 exception, presumption of devoluto/disponível when nothing is communicated), 10-F (pool of valuers
updated at most every three years), 12 (municipal cession: scope, 30-day consultation, 18/36/60-month ceilings by
type of works, 45-day reply with silence = no direct promotion, free transfer, 25-year use, resolutive condition with
compensation limited to improvements), 13 (IHRU promotion: income to owners net of management charges, 5 %
commission, exceptions of n.º 8, preferred modalities for art. 8 b) properties), 13-A (long lease with duty to
rehabilitate: no rent before works end, term never below max(10 years, repayment months)), 15 (público-comunitária:
non-profit consortium partners, 60-day portaria period, mandatory reinvestment destinations), 16 (concession:
private or cooperative/social partners selected by tender, 60-day portaria period), 22 (prior municipal non-opposition
within 20 days for properties communicated under DL 106/2018 art. 5; dispensation from the art. 20 exclusion
procedure).

Triaged: none.

## Modelling choices and readings
* Periods are checked against an elapsed count supplied by the caller. DL 82/2020 art. 23 (read in this session)
  says the periods "são contados nos termos do artigo 87.º do Código do Procedimento Administrativo"; that counting
  rule is not encoded here, so the elapsed count is an input already computed that way.
* Art. 10-F "três anos" is checked in months (36).
* Art. 12 n.º 2: the three alíneas are read as exclusive, with c) (plan amendment or loteamento) taking precedence
  over b) (medium/deep rehabilitation or construction), and a) as the default (`classifica12`).
* Art. 12 n.º 3 and art. 22 n.º 1: a reply after the period is treated like no reply (only a timely reply counts).
* Art. 13 n.º 6/7: owner income = annual receipts − documented charges (a) to c)) − 5 % commission (d)). Kept exact
  in 10⁻⁵ cent (`Law.scaled`). It can be negative; the statute does not say who bears a deficit.
* Judgment inputs (devoluto, municipal-plan compatibility, light vs. deep works, n.º 3 criteria of art. 13) are
  `Bool` inputs.

## Notes (not findings)
* Art. 12 n.º 5 "A transmissão prevista no artigo anterior" and n.º 6 "transferidos nos termos do número anterior"
  point, literally, to art. 11 (transfer of management to IHRU) and to n.º 5 (a communication to DGTF); both clearly
  mean the n.º 4 cession. The rule survives: n.º 7 still attaches the deadline and 25-year use to "a transmissão dos
  imóveis" of this article, which is how it is encoded (`resolucaoAcionavel12`).
* Art. 4 n.º 8 "é efetuada de modo e gratuito" misses a word; only the gratuitousness is encoded.
* Art. 13-A n.º 5 b): the term floor compares with the repayment months d) only, while n.º 2/3 start the term at
  signature and the rent (and so the discount) only after the works. A contract at the floor can end before the
  works cost is repaid (`n13A_piso_nao_cobre_obras`). The floor is a minimum the parties may exceed, so this is a
  note, not a finding.
* Art. 6 n.º 7 sets no time for the presumption; it is read as arising when the n.º 3 period has run without the
  communication. Combined with art. 4 n.º 2 a), such a property enters the Inventory (`n6_presuncao_entra_inventario`).
* Art. 12 n.º 3 and art. 22 n.º 1 both read municipal silence in favour of the central procedure (no promotion /
  no opposition).

## Findings
None.

## Left out
Art. 4 n.os 1, 6, 7, 9 (competence, protocols, interoperability platform); art. 6 n.º 8 (authentication);
art. 12 n.º 8 (financing instruments); art. 13 n.os 2, 5 (funding sources, partnerships), n.º 3 criteria
(judgment, kept as the caller's choice); art. 13-A n.º 4 (monitoring by IHRU); art. 15 n.º 2 and art. 16 n.º 2
content of the portarias.
-/

namespace Law.Acts.DL_82_2020.P007

open Law

/-! ## Art. 4 — Inventory -/

/-- Facts about a property relevant to the Inventory. -/
structure Imovel where
  /-- belongs to an entity of art. 2 (State private domain, indirect administration, State business sector). -/
  entidadeArt2 : Bool
  devolutoOuDisponivel : Bool
  usoHabitacional : Bool
  /-- n.º 3: the municipal territorial plans (e.g. classification as urban land) allow housing use,
      directly or after reconversion or construction. -/
  afetavelSegundoPlanos : Bool
  deriving Repr, DecidableEq

/-- Source: DL 82/2020 [decreto] art. 4 n.º 2 (vigor 2023-05-30). The Inventory takes devoluto/disponível
    properties (land included) of art. 2 entities that are habitational (a) or convertible (b). -/
def integraInventario (i : Imovel) : Bool :=
  i.entidadeArt2 && i.devolutoOuDisponivel && (i.usoHabitacional || i.afetavelSegundoPlanos)

/-- Art. 4 n.º 2 b) case (convertible but not already habitational); used by art. 12 n.º 1. -/
def alineaB4 (i : Imovel) : Bool :=
  integraInventario i && !i.usoHabitacional && i.afetavelSegundoPlanos

inductive Cooperante | dgtf | at | irn
  deriving Repr, DecidableEq

/-- Source: DL 82/2020 [decreto] art. 4 n.º 5 (vigor 2023-05-30). DGTF and AT give access within 10 days of each
    request; IRN (n.º 7) gives access under a protocol, with no statutory period. -/
def prazoAcessoDias : Cooperante → Option Nat
  | .dgtf => some 10
  | .at => some 10
  | .irn => none

/-- Art. 4 n.º 5: access given `dias` days after the request is timely. -/
def acessoTempestivo (c : Cooperante) (dias : Nat) : Bool :=
  match prazoAcessoDias c with
  | some p => decide (dias ≤ p)
  | none => true

/-- Source: DL 82/2020 [decreto] art. 4 n.º 8 (vigor 2023-05-30). Information is free, and access to the interior
    of a property is guaranteed only if it is devoluto or disponível. Returns (charge in cents, interior access). -/
def acessoN8 (i : Imovel) : Cents × Bool := (0, i.devolutoOuDisponivel)

/-- An occupied property can never enter the Inventory, whatever its use. -/
theorem ocupado_fora_inventario (i : Imovel) (h : i.devolutoOuDisponivel = false) :
    integraInventario i = false := by
  simp [integraInventario, h]

/-! ## Art. 6 — Properties in habitational use -/

/-- Source: DL 82/2020 [decreto] art. 6 n.º 2 (vigor 1900-01-01). IHRU must create the platform within six months
    of the decree's entry into force; `meses` elapsed since then. -/
def plataformaNoPrazo (meses : Nat) : Bool := decide (meses ≤ 6)

/-- Source: DL 82/2020 [decreto] art. 24 (vigor 1900-01-01). "entra em vigor no dia seguinte ao da sua publicação";
    publication 2020-10-02 (DR n.º 193/2020), so 2020-10-03. Start of the art. 6 n.º 2 period. -/
def entradaEmVigor : Date := ⟨2020, 10, 3⟩

/-- Source: DL 82/2020 [decreto] art. 6 n.º 3 (vigor 1900-01-01). The communication of n.º 1 is due at most four
    months after the IHRU notification of n.º 2; with no notification the period has not started.
    `notificado` = months elapsed since the notification, if any; `comunicou` = communication made. -/
def comunicacaoEmFalta (notificado : Option Nat) (comunicou : Bool) : Bool :=
  match notificado with
  | some m => !comunicou && decide (m > 4)
  | none => false

/-- Source: DL 82/2020 [decreto] art. 6 n.º 4 (vigor 1900-01-01). A change must be reported within 60 days of the
    fact causing it. -/
def alteracaoTempestiva (dias : Nat) : Bool := decide (dias ≤ 60)

inductive RegimeArrendamento
  | arrendamentoAcessivel | arrendamentoApoiado | rendaCondicionada | regimeEspecial | outro
  deriving Repr, DecidableEq

/-- Source: DL 82/2020 [decreto] art. 6 n.º 5 (vigor 1900-01-01). New leases of habitational property of the State
    private domain or indirect administration must use the PAA, arrendamento apoiado, renda condicionada or a special
    regime; n.º 6 excepts the properties of the entities of art. 10 n.º 2. -/
def regimeAdmitido (dominioEstadoOuAdmIndireta excecaoArt10n2 : Bool) (r : RegimeArrendamento) : Bool :=
  if dominioEstadoOuAdmIndireta && !excecaoArt10n2 then r != .outro else true

/-- Source: DL 82/2020 [decreto] art. 6 n.º 7 (vigor 1900-01-01). Habitational properties of art. 2 entities without
    the n.º 1 communication are presumed devoluto or disponível (read: once the n.º 3 period has run). -/
def presumidoDevoluto (i : Imovel) (notificado : Option Nat) (comunicou : Bool) : Bool :=
  i.entidadeArt2 && i.usoHabitacional && comunicacaoEmFalta notificado comunicou

/-- The presumption of art. 6 n.º 7 makes the property enter the Inventory under art. 4 n.º 2 a). -/
theorem n6_presuncao_entra_inventario (i : Imovel) (n : Option Nat) (c : Bool)
    (h : presumidoDevoluto i n c = true) :
    integraInventario { i with devolutoOuDisponivel := true } = true := by
  simp [presumidoDevoluto] at h
  simp [integraInventario, h.1.1, h.1.2]

/-- Without the IHRU notification the communication period never starts, so there is no presumption. -/
theorem n6_sem_notificacao_sem_presuncao (i : Imovel) (c : Bool) :
    presumidoDevoluto i none c = false := by
  simp [presumidoDevoluto, comunicacaoEmFalta]

/-! ## Art. 10-F — Pool of valuers -/

/-- Source: DL 82/2020 [decreto] art. 10-F n.º 2 (vigor 2021-12-10). The pool (optional, n.º 1) is updated at most
    every three years; `meses` since the last update. -/
def bolsaPeritosAtualizada (constituida : Bool) (meses : Nat) : Bool :=
  !constituida || decide (meses ≤ 36)

/-! ## Art. 12 — Cession for municipal promotion -/

/-- Source: DL 82/2020 [decreto] art. 12 n.º 1 (vigor 2023-05-30). Applies to art. 4 n.º 2 b) properties integrated
    through art. 9; IHRU consults the municipality within 30 days of integration. -/
def consultaMunicipioDevida (i : Imovel) (integradoArt9 : Bool) : Bool :=
  alineaB4 i && integradoArt9

/-- Art. 12 n.º 1 deadline check (`dias` since integration in the Bolsa). -/
def consultaTempestiva (dias : Nat) : Bool := decide (dias ≤ 30)

inductive Intervencao
  | nenhumaOuLigeira          -- a)
  | mediaProfundaOuConstrucao -- b)
  | planoOuLoteamento         -- c)
  deriving Repr, DecidableEq

/-- Art. 12 n.º 2 classification: c) takes precedence, then b), default a). -/
def classifica12 (exigePlanoOuLoteamento excedeLigeira : Bool) : Intervencao :=
  if exigePlanoOuLoteamento then .planoOuLoteamento
  else if excedeLigeira then .mediaProfundaOuConstrucao
  else .nenhumaOuLigeira

/-- Source: DL 82/2020 [decreto] art. 12 n.º 2 (vigor 2023-05-30). Maximum months to make the housing available:
    18 (a), 36 (b), 60 (c). -/
def prazoMaxMeses : Intervencao → Nat
  | .nenhumaOuLigeira => 18
  | .mediaProfundaOuConstrucao => 36
  | .planoOuLoteamento => 60

/-- Heavier works never get a shorter period. -/
theorem prazo_monotono (p1 p2 l1 l2 : Bool) (hp : p1 → p2) (hl : l1 → l2) :
    prazoMaxMeses (classifica12 p1 l1) ≤ prazoMaxMeses (classifica12 p2 l2) := by
  cases p1 <;> cases p2 <;> cases l1 <;> cases l2 <;> simp_all [classifica12, prazoMaxMeses]

/-- Source: DL 82/2020 [decreto] art. 12 n.º 3 (vigor 2023-05-30). The municipality answers within 45 days;
    silence means it opts against direct promotion. `resposta` = (wants to promote, days after consultation). -/
def municipioPromove (resposta : Option (Bool × Nat)) : Bool :=
  match resposta with
  | some (quer, d) => quer && decide (d ≤ 45)
  | none => false

/-- Source: DL 82/2020 [decreto] art. 12 n.º 4 (vigor 2023-05-30). If the municipality promotes, the property is
    transferred to it free of charge (price 0) by auto de cessão; otherwise no transfer (art. 13 promotion). -/
def cessao12 (resposta : Option (Bool × Nat)) : Option Cents :=
  if municipioPromove resposta then some 0 else none

/-- Source: DL 82/2020 [decreto] art. 12 n.º 6 (vigor 2023-05-30). Minimum years of housing use after transfer. -/
def anosMinAfetacao : Nat := 25

/-- Source: DL 82/2020 [decreto] art. 12 n.º 7 (vigor 2023-05-30). The resolutive condition can be triggered if the
    housing was not made available within the n.º 2 ceiling, or housing use ended before 25 years.
    `disponibilizadoMeses` = months after transfer when made available (none = not yet);
    `mesesDecorridos` = months since transfer; `afetacaoCessouAnos` = years after transfer when housing use ended. -/
def resolucaoAcionavel12 (iv : Intervencao) (mesesDecorridos : Nat) (disponibilizadoMeses : Option Nat)
    (afetacaoCessouAnos : Option Nat) : Bool :=
  let atraso := match disponibilizadoMeses with
    | some m => decide (m > prazoMaxMeses iv)
    | none => decide (mesesDecorridos > prazoMaxMeses iv)
  let cessouCedo := match afetacaoCessouAnos with
    | some a => decide (a < anosMinAfetacao)
    | none => false
  atraso || cessouCedo

/-- Source: DL 82/2020 [decreto] art. 12 n.º 7 (vigor 2023-05-30). On resolution the municipality is compensated only
    for the improvements made (benfeitorias), with no other indemnity. -/
def compensacaoResolucao (benfeitorias _outrosPrejuizos : Cents) : Cents := benfeitorias

/-- Silence or a late answer never leads to cession. -/
theorem silencio_sem_cessao (q : Bool) (d : Nat) (h : d > 45) :
    cessao12 none = none ∧ cessao12 (some (q, d)) = none := by
  constructor
  · rfl
  · have : decide (d ≤ 45) = false := by simp; omega
    simp [cessao12, municipioPromove, this]

/-- Making the housing available on time and keeping the use for 25 years never triggers the condition. -/
theorem cumprimento_sem_resolucao (iv : Intervencao) (n m : Nat) (h : m ≤ prazoMaxMeses iv) :
    resolucaoAcionavel12 iv n (some m) none = false := by
  simp [resolucaoAcionavel12]; omega

/-! ## Art. 13 — Promotion by IHRU -/

/-- Documented management charges of art. 13 n.º 7 a) to c), in cents. -/
structure Encargos where
  operacoesUrbanisticas : Cents
  condominioSeguros : Cents
  taxasImpostos : Cents
  deriving Repr

/-- Source: DL 82/2020 [decreto] art. 13 n.º 7 d) (vigor 1900-01-01). Management commission: 5 % of the annual
    receipts generated by the property (milli-percent). -/
def taxaComissao : Rate := 5000

/-- Source: DL 82/2020 [decreto] art. 13 n.º 6 (vigor 1900-01-01). Income to the owner (or, for State property, the
    afetatária) = receipts − charges (n.º 7 a–c) − 5 % commission, in 10⁻⁵ cent. n.º 8: none for art. 8 b)
    properties and art. 10 integrations (the agreement governs). -/
def rendimentoProprietario (art8b art10 : Bool) (receitas : Cents) (e : Encargos) : Option Int :=
  if art8b || art10 then none
  else some (receitas * 100000
    - (e.operacoesUrbanisticas + e.condominioSeguros + e.taxasImpostos) * 100000
    - scaled receitas taxaComissao)

/-- With non-negative charges the owner gets at most 95 % of the receipts. -/
theorem rendimento_le_95 (receitas : Cents) (e : Encargos) (r : Int)
    (h1 : 0 ≤ e.operacoesUrbanisticas) (h2 : 0 ≤ e.condominioSeguros) (h3 : 0 ≤ e.taxasImpostos)
    (h : rendimentoProprietario false false receitas e = some r) :
    r ≤ scaled receitas 95000 := by
  simp [rendimentoProprietario, scaled, taxaComissao] at h
  simp only [scaled]
  unfold Cents at *
  omega

inductive Modalidade | promocaoDireta | fnre | publicoComunitaria | concessao
  deriving Repr, DecidableEq

/-- Source: DL 82/2020 [decreto] art. 13 n.º 4 (vigor 1900-01-01). For art. 8 b) properties (IHRU's own housing)
    the preferred modalities are direct promotion by IHRU or integration in the FNRE. -/
def modalidadePreferencial (art8b : Bool) (m : Modalidade) : Bool :=
  !art8b || m == .promocaoDireta || m == .fnre

/-! ## Art. 13-A — Long lease with duty to rehabilitate -/

/-- Source: DL 82/2020 [decreto] art. 13-A n.º 3 (vigor 2023-05-30). Monthly rent is due only after the works end. -/
def rendaDevida (obrasConcluidas : Bool) (renda : Cents) : Cents :=
  if obrasConcluidas then renda else 0

/-- Source: DL 82/2020 [decreto] art. 13-A n.º 5 b) (vigor 2023-05-30). Lease term never below 10 years (120 months)
    or the repayment months of d), whichever is greater. -/
def prazoMinimoMeses (mesesAmortizacao : Nat) : Nat := max 120 mesesAmortizacao

def prazoValido (prazoMeses mesesAmortizacao : Nat) : Bool :=
  decide (prazoMinimoMeses mesesAmortizacao ≤ prazoMeses)

/-- The term starts at signature (n.º 2) and the discount runs only once rent is due (n.º 3): a contract at the
    floor with any works period ends before the d) months of discount have run. -/
theorem n13A_piso_nao_cobre_obras :
    ∃ prazo d obras : Nat, prazoValido prazo d = true ∧ obras > 0 ∧ obras + d > prazo :=
  ⟨120, 120, 1, by decide, by decide, by decide⟩

/-! ## Art. 15 and 16 — Público-comunitária and concession -/

/-- Source: DL 82/2020 [decreto] art. 15 n.º 1 (vigor 1900-01-01). Consortium partners: third-sector non-profit
    entities (cooperatives, residents' associations, others) selected by tender. -/
def parceiroComunitarioElegivel (semFinsLucrativos selecionadoConcurso : Bool) : Bool :=
  semFinsLucrativos && selecionadoConcurso

/-- Source: DL 82/2020 [decreto] art. 15 n.º 2 (vigor 1900-01-01). The portaria is due within 60 days of the
    publication of the decree; `dias` elapsed since publication. -/
def portaria15NoPrazo (dias : Nat) : Bool := decide (dias ≤ 60)

inductive DestinoRendimento
  | melhoriaEdificadoEnvolvente | apoioVulneraveis | servicosComunidade | outrosEmpreendimentosHabitacao | outro
  deriving Repr, DecidableEq

/-- Source: DL 82/2020 [decreto] art. 15 n.º 3 (vigor 1900-01-01). Income from público-comunitária promotions must be
    reinvested in community development (building and surroundings, vulnerable groups, community services) or other
    housing schemes under art. 3 n.º 2; any other destination is not allowed. -/
def destinoAdmitido (d : DestinoRendimento) : Bool := d != .outro

inductive Setor | privado | cooperativoSocial | publico
  deriving Repr, DecidableEq

/-- Source: DL 82/2020 [decreto] art. 16 n.º 1 (vigor 1900-01-01). Concessionaires: private or cooperative/social
    sector entities selected by tender. -/
def concessionarioElegivel (s : Setor) (selecionadoConcurso : Bool) : Bool :=
  (s == .privado || s == .cooperativoSocial) && selecionadoConcurso

/-- Source: DL 82/2020 [decreto] art. 16 n.º 2 (vigor 1900-01-01). The portaria is due within 60 days of the
    publication of the decree. -/
def portaria16NoPrazo (dias : Nat) : Bool := decide (dias ≤ 60)

/-- A for-profit private entity can be a concessionaire (art. 16) but never a público-comunitária partner (art. 15). -/
theorem privado_so_concessao :
    concessionarioElegivel .privado true = true ∧ parceiroComunitarioElegivel false true = false := by
  decide

/-! ## Art. 22 — Municipalities -/

/-- Source: DL 82/2020 [decreto] art. 22 n.º 1 (vigor 1900-01-01). A property communicated under DL 106/2018 art. 5
    enters the Bolsa only if the municipality, consulted beforehand, does not oppose within 20 days.
    `oposicao` = days after consultation when opposition was expressed, if any. -/
def integracaoPermitida22 (comunicado106 consultado : Bool) (oposicao : Option Nat) : Bool :=
  !comunicado106 || (consultado && match oposicao with
    | some d => decide (d > 20)
    | none => true)

/-- Source: DL 82/2020 [decreto] art. 22 n.º 2 (vigor 1900-01-01). IHRU properties transferred to municipalities
    under DL 105/2018 do not need the art. 20 exclusion procedure. -/
def exigeProcedimentoExclusao (ihruTransferido105 : Bool) : Bool := !ihruTransferido105

/-- Without the prior consultation a DL 106/2018 property can never enter the Bolsa. -/
theorem n22_sem_consulta (o : Option Nat) : integracaoPermitida22 true false o = false := by
  simp [integracaoPermitida22]

end Law.Acts.DL_82_2020.P007
