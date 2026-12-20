import Law.Common
import Law.Prazos.Counting

/-!
# Lei n.º 27/2007 (Lei da Televisão e dos Serviços Audiovisuais a Pedido) — batch 001

## Formalized
* Art. 2: the quantitative or structural definitions (n.º 1 g domínio, i obra de produção independente, p produtor
  independente, u telepromoção, ff baixo volume de negócios, gg baixas audiências) and n.º 3 (essential functionality of
  a social-network service).
* Art. 3 n.º 1 to 3 (which services are subject to the law) and n.º 5 (how the duty to inform the ERC is met, 10 dias úteis).
* Art. 4-A: n.º 1 (items to disclose), n.º 2 a) (four-hour interval for the website address), n.º 4 and 5 (notification of
  on-demand operators, 10 dias úteis).
* Art. 4-B: n.º 3 (50 % of the licences), n.º 4 (waiting periods before a change of control), n.º 5 (30 dias úteis).
* Art. 7: n.º 1 (classification of the coverage), n.º 3 (limit of two hours of discontinuity).
* Art. 11: n.º 1, 2 and 5 (legal form), n.º 3 and 4 (minimum capital), n.º 6 (paying up the capital in 30 days).
* Arts. 15 and 16: the periods of the tender (20 dias úteis, 30 days), the display of the caderno de encargos, and the
  exclusion of candidates with tax or social security debts (art. 16 n.º 3).
* Art. 17: n.º 5 to 7 (15 + 15 days, refusal, 90 or 30 days).
* Art. 20 (12 months to start broadcasting), art. 21 n.º 1 and 2 (modification of the project), art. 22 (15 years, renewal
  window, decision date, condition for renewal).
* Art. 25: n.º 1 (priority order), n.º 8 to 10 (30 days' notice and right to terminate).
* Art. 27: n.º 2 to 6, 8 and 10 (limits on programming, time windows). Art. 29 n.º 2 to 5 (changes to the announced
  programming).

## Modelling choices and readings
* Dates are `Law.Date`. "Dias úteis" are counted with `Law.Prazos.addC` over the business-day predicate of a calendar `C`
  (a parameter; `Law.Prazos.pt` is the national one); the starting day is excluded (CC art. 279 b). "Dias" without
  qualification are calendar days (`Date.addDays`) and "meses" or "anos" use `Law.Prazos.addMonths`.
* A deadline "no prazo de N dias" is met by an act done on or before the last day. A waiting period "só pode ocorrer
  N anos após" (art. 4-B n.º 4, art. 21 n.º 2) is read as: strictly after the day that corresponds to the date plus N
  years (CC art. 279 c).
* Facts of judgment (is the programme harmful, is the editorial control effective, is there an "influência dominante")
  are `Bool` inputs.
* Art. 2 n.º 1 ff: the DB text reads "200 000 (euro) ano", read as 200 000 euros per year. Art. 2 n.º 1 gg: the audience is
  a share `audiencia / total`, compared with 0,5 % in exact integer arithmetic.
* Art. 11 n.º 3 c): "100 000 ou 50 000, consoante se trate de ... cobertura regional ou local" is read in order:
  regional 100 000 euros, local 50 000 euros; the text does not say it in so many words.
* Art. 4-B n.º 4: the three waiting periods are read as cumulative: each one that has happened (original licence,
  modification, renewal) must have elapsed. `earliestControlChangeLatestEvent` is the other reading (only the most recent
  event counts), shown to differ.
* Art. 27: times are minutes since midnight. "Entre as 22 horas e 30 minutos e as 6 horas" is minute >= 1350 or < 360;
  "entre as 24 horas e as 6 horas" is minute < 360.

## Findings
* `Lei_27_2007.P001.window5_subset_window4`, `permitted_cond_access_iff`, `n4_never_binds`: depends
  on the reading. Art. 27 n.º 4 («crianças e adolescentes», 22h30 to 6h) and n.º 5 («crianças e
  jovens», 24h to 6h) both govern «quaisquer outros programas» that may influence the formation of
  the personality «de modo negativo», with the same visual identifier; n.º 8 exempts
  conditioned-access services from n.º 4 and not from n.º 5. The law defines neither «adolescentes»
  nor «jovens».
  - the two words are the same group and the programmes are the same: the window of n.º 5 lies
    inside that of n.º 4, so n.º 4 never adds a restriction, and the exemption of n.º 8 changes
    nothing;
  - the two words are different age groups, so n.ºs 4 and 5 are about different contents, and n.º 8
    exempts only the first on purpose. No defect.

## Left out
Art. 2: the remaining paragraphs of n.º 1 (pure taxonomy: a, b, c, d, e, f, h, j, l, m, n, o, q, r, s, t, v, x, z, aa, bb,
cc, dd, ee), n.º 4 (competence) and n.º 5. Art. 3 n.º 4 and 6 to 10 (reporting, lists and notifications to the Commission,
with no deadline). Art. 4-A n.º 2 (visual element), 3. Art. 4-B n.º 1, 2 and 6. Art. 7 n.º 2 and 4. Art. 15 n.º 1 to 3, 4 to
7 (content of the regulation, ranking criteria, left to the regulation and to judgment). Art. 16 n.º 1, 2, 4 to 7. Art. 17
n.º 1 to 4. Art. 21 n.º 3. Art. 25 n.º 2 to 7, 11 to 13 (obligations of transport, remuneration, access, competence of ANACOM
and ERC). Art. 27 n.º 1, 7, 9, 11 and 12. Art. 29 n.º 1.
-/

namespace Law.Acts.Lei_27_2007.P001

open Law Law.Date Law.Prazos

/-! ## Counting helpers -/

/-- `k` dias úteis after `start` (start day excluded) under the calendar `C`. -/
def uteis (C : Cal) (start : Date) (k : Nat) : Date := ofDays (addC C.biz start.toDays k)

/-- `k` calendar days after `start`. -/
def corridos (start : Date) (k : Nat) : Date := start.addDays k

/-! ## Art. 2 -/

/-- Source: Lei 27/2007 [corpo] art. 2 n.º 1 g) (vigor 2021-02-17). "Domínio": a person has domínio over an enterprise
when it holds the majority of the capital or of the voting rights (i), can exercise the majority of the votes under a
parasocial agreement (ii), or can appoint or dismiss the majority of the management or supervisory members (iii); these
three are cases that always count, and any other direct or indirect dominant influence also counts (`outraInfluencia`).
Shares are in milli-percent. -/
def dominio (capital votos : Rate) (maioriaVotosPorAcordoParassocial nomeiaOuDestituiMaioriaOrgaos
    outraInfluenciaDominante : Bool) : Bool :=
  decide (50000 < capital) || decide (50000 < votos) || maioriaVotosPorAcordoParassocial ||
    nomeiaOuDestituiMaioriaOrgaos || outraInfluenciaDominante

/-- Source: Lei 27/2007 [corpo] art. 2 n.º 1 p) (vigor 2021-02-17). "Produtor independente": a legal person whose main
activity is producing cinematographic or audiovisual works, whose capital is not held, directly or indirectly, by more
than 25 % by one television operator, or by more than 50 % by several, and whose annual sales to the same television
operator do not exceed 90 %. All shares in milli-percent: `maxUmOperador` the largest holding of a single operator,
`totalOperadores` the holding of all operators together, `vendasMesmoOperador` the largest share of annual sales made to
one operator. -/
def produtorIndependente (pessoaColetiva actividadePrincipalProducao : Bool)
    (maxUmOperador totalOperadores vendasMesmoOperador : Rate) : Bool :=
  pessoaColetiva && actividadePrincipalProducao && decide (maxUmOperador ≤ 25000) &&
    decide (totalOperadores ≤ 50000) && decide (vendasMesmoOperador ≤ 90000)

/-- Source: Lei 27/2007 [corpo] art. 2 n.º 1 i) (vigor 2021-02-17). "Obra de produção independente": produced by an
independent producer who holds the rights over the work, with contractual definition of the duration and limits of the
broadcast rights granted (i), and produced with creative autonomy (ii); both requirements are cumulative. In a
co-production the first holds only if the independent producer holds the rights, and the second only if production
decisions are taken by agreement. -/
def obraProducaoIndependente (produtorIndependente titularDireitos duracaoLimitesContratuais
    autonomiaCriativa coproducao decisoesPorAcordo : Bool) : Bool :=
  produtorIndependente && titularDireitos && duracaoLimitesContratuais && autonomiaCriativa &&
    (!coproducao || decisoesPorAcordo)

/-- Source: Lei 27/2007 [corpo] art. 2 n.º 1 u) (vigor 2021-02-17). "Telepromoção": television advertising inserted in
the scenic interruption of a programme, by the presenter announcing goods or services. -/
def telepromocao (publicidadeTelevisiva inseridaNaInterrupcaoCenica anunciadaPeloApresentador : Bool) : Bool :=
  publicidadeTelevisiva && inseridaNaInterrupcaoCenica && anunciadaPeloApresentador

/-- Source: Lei 27/2007 [corpo] art. 2 n.º 1 ff) (vigor 2021-02-17). "Baixo volume de negócios": relevant revenue
(`proveitos`, in cents, per year) below 200 000 euros. -/
def baixoVolumeNegocios (proveitos : Cents) : Bool := decide (proveitos < 200000 * 100)

/-- Source: Lei 27/2007 [corpo] art. 2 n.º 1 gg) (vigor 2021-02-17). "Baixas audiências": the audience of the operator
(`audiencia`) is below 0,5 % of the total audience (or of the number of active subscribers), `total`. -/
def baixasAudiencias (audiencia total : Nat) : Bool := decide (audiencia * 100000 < 500 * total)

/-- Source: Lei 27/2007 [corpo] art. 2 n.º 3 (vigor 2021-02-17). Supplying programmes and user-generated videos is an
essential functionality of a social network service if the audiovisual content is not merely accessory to its
activities, or does not make up a minor part of them (read: either condition suffices). -/
def funcionalidadeEssencialRedeSocial (conteudoMeramenteAcessorio partemenor : Bool) : Bool :=
  !conteudoMeramenteAcessorio || !partemenor

/-- Of the 25 % and 50 % limits of art. 2 n.º 1 p) i), only the first matters if a single operator holds the whole
foreign share. -/
theorem produtor_single_operator (pc ap : Bool) (c v : Int) :
    produtorIndependente pc ap c c v = (pc && ap && decide (c ≤ 25000) && decide (v ≤ 90000)) := by
  unfold produtorIndependente
  by_cases h : c ≤ 25000
  · have h' : (c : Int) ≤ 25000 := h
    have : (c : Int) ≤ 50000 := by omega
    simp [h', this]
  · simp [h]

/-- A producer that sells more than 90 % of its annual output to one operator is not independent, whatever the
ownership. -/
theorem produtor_cap_sales (pc ap : Bool) (c t v : Int) (h : 90000 < v) :
    produtorIndependente pc ap c t v = false := by
  unfold produtorIndependente
  have h' : (90000 : Int) < v := h
  have : ¬ (v : Int) ≤ 90000 := by omega
  simp [this]

/-! ## Art. 3 -/

/-- Source: Lei 27/2007 [corpo] art. 3 n.º 1 a), b), c) e n.º 2 (vigor 2021-02-17). A television programme service, an
on-demand audiovisual service or a video-sharing platform service is subject to the law when the operator or provider
is under Portuguese jurisdiction, that is, meets the criteria of art. 2 (operators) or art. 28-A (platform providers)
of the Directive (`criteriosDiretiva`, an input). By n.º 3, the same holds for distribution operators, with the
necessary adaptations. -/
def sujeitoALei (criteriosDiretivaPreenchidos : Bool) : Bool := criteriosDiretivaPreenchidos

/-- Source: Lei 27/2007 [corpo] art. 3 n.º 5 a), b) (vigor 2021-02-17). The duty to inform the ERC (n.º 4) is met by the
act of registration when the facts are subject to it; otherwise, by written communication (registered post or the
general e-mail of the ERC) within 10 dias úteis after the facts occurred. `comunicacao` is the date of the written
communication, `ocorrencia` that of the facts. -/
def cumpreInformacaoERC (sujeitoARegisto actoDeRegistoPraticado : Bool) (C : Cal)
    (ocorrencia comunicacao : Date) : Bool :=
  if sujeitoARegisto then actoDeRegistoPraticado
  else decide (comunicacao ≤ uteis C ocorrencia 10)

/-! ## Art. 4-A -/

/-- The items of information of art. 4-A n.º 1, each `true` when it is disclosed in an easy, direct and permanent way. -/
structure Divulgacao where
  nomes : Bool
  designacaoEDiretores : Bool
  endereco : Bool
  contactos : Bool
  estadoMembro : Bool
  jurisdicaoEAutoridades : Bool

/-- Source: Lei 27/2007 [corpo] art. 4-A n.º 1 a) a f) (vigor 2021-02-17). All six items must be disclosed: names, the
designation of each service and the names of its directors (when applicable, `temDiretor`; the designation is always
required), the address, the contacts, the Member State with jurisdiction, and the jurisdiction and regulators. -/
def cumpreDivulgacao (d : Divulgacao) (temDiretor diretoresDivulgados : Bool) : Bool :=
  d.nomes && d.designacaoEDiretores && (!temDiretor || diretoresDivulgados) && d.endereco && d.contactos &&
    d.estadoMembro && d.jurisdicaoEAutoridades

/-- Consecutive gaps of a sorted list of instants are all at most `m`. -/
def gapsLe (m : Nat) : List Nat → Bool
  | a :: b :: rest => decide (b ≤ a + m) && gapsLe m (b :: rest)
  | _ => true

/-- Source: Lei 27/2007 [corpo] art. 4-A n.º 2 a) (vigor 2021-02-17). For a television programme service without
news programming, the address of the website is disclosed during broadcasts at intervals of at most four hours (240
minutes). `anuncios` are the sorted minutes at which it was announced; the broadcast runs from `inicio` to `fim`
(minutes). Read: the first announcement is at most four hours after the start and the last at most four hours before
the end. -/
def enderecoDivulgadoACadaQuatroHoras (inicio fim : Nat) (anuncios : List Nat) : Bool :=
  gapsLe 240 (inicio :: anuncios ++ [fim])

/-- Source: Lei 27/2007 [corpo] art. 4-A n.º 4 e 5 (vigor 2021-02-17). On-demand operators notify the ERC
electronically of the start and end of each service within 10 dias úteis after the fact (without fees). -/
def cumpreComunicacaoVideoAPedido (C : Cal) (facto comunicacao : Date) : Bool :=
  decide (comunicacao ≤ uteis C facto 10)

/-! ## Art. 4-B -/

/-- Source: Lei 27/2007 [corpo] art. 4-B n.º 3 (vigor 2011-05-11). No person may hold, directly or indirectly (including
through domínio), more than 50 % of the national free-access television licences in the same coverage area:
`detidas` is the number held, `total` the number of licences granted to like services in that area. -/
def respeitaLimiteLicencas (detidas total : Nat) : Bool := decide (2 * detidas ≤ total)

/-- Source: Lei 27/2007 [corpo] art. 4-B n.º 4 (vigor 2011-05-11). Earliest day on which an act that changes the control
of a licensed television operator may take place, read cumulatively: strictly after three years from the original grant,
after two years from the modification of the approved project (if any), and after one year from the last renewal (if
any). The act also needs the authorisation of the ERC. -/
def earliestControlChange (grant : Date) (modification renewal : Option Date) : Date :=
  let a := addMonths grant 36
  let b := match modification with | some m => addMonths m 24 | none => a
  let c := match renewal with | some r => addMonths r 12 | none => a
  let ab := if a ≤ b then b else a
  if ab ≤ c then c else ab

/-- The alternative reading of art. 4-B n.º 4: only the most recent event counts (a renewal after a modification
replaces the two-year period by the one-year period). -/
def earliestControlChangeLatestEvent (grant : Date) (modification renewal : Option Date) : Date :=
  match modification, renewal with
  | none, none => addMonths grant 36
  | some m, none => addMonths m 24
  | none, some r => addMonths r 12
  | some m, some r => if m ≤ r then addMonths r 12 else addMonths m 24

/-- Source: Lei 27/2007 [corpo] art. 4-B n.º 4 e 5 (vigor 2011-05-11). A legal act that changes the control of a licensed
television operator is allowed on `dia` when the ERC authorised it and `dia` is strictly after the earliest day. -/
def mudancaDominioPermitida (grant : Date) (modification renewal : Option Date) (autorizadaERC : Bool)
    (dia : Date) : Bool :=
  autorizadaERC && decide (earliestControlChange grant modification renewal < dia)

/-- Source: Lei 27/2007 [corpo] art. 4-B n.º 5 (vigor 2011-05-11). The ERC decides within 30 dias úteis after the
verification: last day for the decision. -/
def prazoDecisaoERC (C : Cal) (verificacao : Date) : Date := uteis C verificacao 30

/-- The two readings of art. 4-B n.º 4 differ: licence granted 2010-01-01, project modified 2025-03-01, licence renewed
2025-09-01. Cumulatively the act must wait until after 2027-03-01 (modification plus two years); counting only the most
recent event (the renewal), until after 2026-09-01. -/
theorem readings_art4B4_differ :
    earliestControlChange ⟨2010, 1, 1⟩ (some ⟨2025, 3, 1⟩) (some ⟨2025, 9, 1⟩) ≠
      earliestControlChangeLatestEvent ⟨2010, 1, 1⟩ (some ⟨2025, 3, 1⟩) (some ⟨2025, 9, 1⟩) := by
  decide

/-! ## Art. 7 -/

/-- What a television programme service is aimed at (art. 7 n.º 1). -/
inductive Alvo
  | outrosPaises
  | generalidadeTerritorioNacional
  | distritosOuAreaMetropolitanaOuIlhas
  | municipiosOuIlha
  deriving DecidableEq, Repr

/-- Scope of coverage (art. 7 n.º 1). -/
inductive Cobertura
  | internacional | nacional | regional | local
  deriving DecidableEq, Repr

/-- Source: Lei 27/2007 [corpo] art. 7 n.º 1 a) a d) (vigor 2011-05-11). A service has international, national, regional or
local coverage according to whether it is aimed predominantly at the territory of other countries, at the whole
national territory, at a district, contiguous districts, a metropolitan area or a group of islands, or at a
municipality, contiguous municipalities or an island with several municipalities. -/
def cobertura : Alvo → Cobertura
  | .outrosPaises => .internacional
  | .generalidadeTerritorioNacional => .nacional
  | .distritosOuAreaMetropolitanaOuIlhas => .regional
  | .municipiosOuIlha => .local

/-- Source: Lei 27/2007 [corpo] art. 7 n.º 3 (vigor 2011-05-11). The decision allowing national services to be broadcast
with a different programme fixes the daily limit of discontinuity (in minutes) up to a maximum of two hours (120 min);
a larger limit is possible only in exceptional and duly reasoned situations. -/
def limiteDescontinuidadeValido (limiteMinutos : Nat) (excecionalFundamentada : Bool) : Bool :=
  decide (limiteMinutos ≤ 120) || excecionalFundamentada

/-! ## Art. 11 -/

/-- Type of television programme service. -/
inductive Tipologia
  | generalista | tematicoInformativo | tematicoOutro
  deriving DecidableEq, Repr

/-- Legal form of the operator. -/
inductive Forma
  | sociedadeComercial | cooperativa | associacao | fundacao
  deriving DecidableEq, Repr

/-- Source: Lei 27/2007 [corpo] art. 11 n.º 1, 2 e 5 (vigor 2011-05-11). Legal form of the operator: general or
informative thematic services of international, national or regional coverage can be run only by commercial companies or
cooperatives whose main object is that activity (n.º 1); local ones, by those whose main object is social communication
activities (n.º 2); operators that run, without profit, educational, cultural or scientific services are excepted from
both and may also be associations or foundations (n.º 5). Other thematic services are not covered by n.º 1 and 2. -/
def formaAdmissivel (cob : Cobertura) (tip : Tipologia) (forma : Forma) (objectoPrincipalTelevisao
    objectoComunicacaoSocial semFinsLucrativosEducativoCultural : Bool) : Bool :=
  if semFinsLucrativosEducativoCultural then true
  else if tip = .tematicoOutro then true
  else match cob with
    | .local => (forma = .sociedadeComercial || forma = .cooperativa) && objectoComunicacaoSocial
    | _ => (forma = .sociedadeComercial || forma = .cooperativa) && objectoPrincipalTelevisao

/-- Source: Lei 27/2007 [corpo] art. 11 n.º 3 a), b), c) (vigor 2011-05-11). Minimum capital, in cents, of a television
operator that needs a licence: 5 000 000 euros for general services of national or international coverage; 1 000 000
euros for thematic services of national or international coverage; 100 000 euros (regional) or 50 000 euros (local) for
any type. -/
def capitalMinimoTelevisao (cob : Cobertura) (tip : Tipologia) : Cents :=
  match cob with
  | .internacional | .nacional => if tip = .generalista then 500000000 else 100000000
  | .regional => 10000000
  | .local => 5000000

/-- Scope of a distribution network (art. 11 n.º 4). -/
inductive Rede
  | todoOTerritorio | distritosOuIlhasOuMetropolitana | municipios
  deriving DecidableEq, Repr

/-- Source: Lei 27/2007 [corpo] art. 11 n.º 4 a), b), c) (vigor 2011-05-11). Minimum capital, in cents, of a
distribution operator of conditioned-access or subscription services using terrestrial spectrum: 5 000 000 euros for a
network covering the whole national territory; 500 000 euros for a set of districts, a set of islands, an island with
several municipalities or a metropolitan area; 100 000 euros for a municipality or contiguous municipalities. -/
def capitalMinimoDistribuicao : Rede → Cents
  | .todoOTerritorio => 500000000
  | .distritosOuIlhasOuMetropolitana => 50000000
  | .municipios => 10000000

/-- Source: Lei 27/2007 [corpo] art. 11 n.º 6 (vigor 2011-05-11). The capital must be paid up in full within 30 days after
notification of the decisions of art. 18; otherwise the licence or authorisation lapses. `pagamento` is the day on
which the capital was paid in full (`none` if never). -/
def caducaPorCapital (notificacao : Date) (pagamento : Option Date) : Bool :=
  match pagamento with
  | none => true
  | some p => decide (corridos notificacao 30 < p)

/-- The minimum capital never falls when the coverage widens (local, regional, national) and a general service never
needs less than a thematic one. -/
theorem capital_monotone (tip : Tipologia) :
    capitalMinimoTelevisao .local tip ≤ capitalMinimoTelevisao .regional tip ∧
    capitalMinimoTelevisao .regional tip ≤ capitalMinimoTelevisao .nacional tip ∧
    capitalMinimoTelevisao .nacional tip = capitalMinimoTelevisao .internacional tip := by
  cases tip <;> decide

theorem capital_generalista_ge_tematico (cob : Cobertura) (t : Tipologia) (h : t ≠ .generalista) :
    capitalMinimoTelevisao cob t ≤ capitalMinimoTelevisao cob .generalista := by
  cases cob <;> cases t <;> simp_all [capitalMinimoTelevisao]

theorem capital_distribuicao_monotone :
    capitalMinimoDistribuicao .municipios ≤ capitalMinimoDistribuicao .distritosOuIlhasOuMetropolitana ∧
    capitalMinimoDistribuicao .distritosOuIlhasOuMetropolitana ≤ capitalMinimoDistribuicao .todoOTerritorio := by
  decide

/-! ## Arts. 15 and 16 -/

/-- Source: Lei 27/2007 [corpo] art. 15 n.º 9 e 10 (vigor 2011-05-11). Tender for free-access services: the ERC
pronounces on the object, regulation and caderno de encargos within 20 dias úteis after receiving them (last day
below); after that period the draft regulation is submitted for 30 days of public consultation, which therefore ends
`fimApreciacaoPublica15`. -/
def prazoParecerERC15 (C : Cal) (recepcao : Date) : Date := uteis C recepcao 20

/-- Source: Lei 27/2007 [corpo] art. 15 n.º 10 (vigor 2011-05-11). Last day of the 30 days of public consultation that
start once the 20 dias úteis of n.º 9 have run (read: the period of n.º 9 has to elapse, even if the ERC replied early). -/
def fimApreciacaoPublica15 (C : Cal) (recepcao : Date) : Date := corridos (prazoParecerERC15 C recepcao) 30

/-- Source: Lei 27/2007 [corpo] art. 15 n.º 8 (vigor 2011-05-11). The caderno de encargos is on display from the date
the opening order is published up to the day and hour of the public opening of the tender: it is on display on `dia`
when `dia` lies between the two dates. -/
def cadernoPatente (publicacaoPortaria aberturaActo dia : Date) : Bool :=
  decide (publicacaoPortaria ≤ dia) && decide (dia ≤ aberturaActo)

/-- Source: Lei 27/2007 [corpo] art. 16 n.º 8 e 9 (vigor 1900-01-01). Tender for conditioned or subscription services:
the ERC and ANACOM pronounce within 20 dias úteis after receiving the documents (last day below), and 30 days of
public consultation follow. -/
def prazoParecer16 (C : Cal) (recepcao : Date) : Date := uteis C recepcao 20

/-- Source: Lei 27/2007 [corpo] art. 16 n.º 9 (vigor 1900-01-01). Last day of the 30 days of public consultation. -/
def fimApreciacaoPublica16 (C : Cal) (recepcao : Date) : Date := corridos (prazoParecer16 C recepcao) 30

/-- Source: Lei 27/2007 [corpo] art. 16 n.º 3 (vigor 1900-01-01). Candidates whose tax situation is not regularised, or
who owe social security contributions, cannot be admitted. (Art. 15 n.º 3 g) only requires the regulation to ask for
proof; art. 16 makes it an absolute exclusion.) -/
def candidatoAdmissivel16 (situacaoFiscalRegularizada semDividasSegurancaSocial : Bool) : Bool :=
  situacaoFiscalRegularizada && semDividasSegurancaSocial

/-! ## Art. 17 -/

/-- Source: Lei 27/2007 [corpo] art. 17 n.º 5 (vigor 1900-01-01). The regulator notifies the applicants of the
insufficiencies of the file within 15 days after receipt (last day), and they are to be remedied within the 15 days
after the notification (last day). -/
def prazoNotificarInsuficiencias (recepcao : Date) : Date := corridos recepcao 15

def prazoSuprirInsuficiencias (notificacao : Date) : Date := corridos notificacao 15

/-- Source: Lei 27/2007 [corpo] art. 17 n.º 5 (vigor 1900-01-01). Both limbs of n.º 5: the notification was made within
15 days of receipt and the remedy within 15 days of the notification. -/
def cumpreInstrucao (recepcao notificacao suprimento : Date) : Bool :=
  decide (notificacao ≤ prazoNotificarInsuficiencias recepcao) &&
    decide (suprimento ≤ prazoSuprirInsuficiencias notificacao)

/-- Source: Lei 27/2007 [corpo] art. 17 n.º 6 (vigor 1900-01-01). A file that does not meet the admission conditions of the
opening order is refused by a reasoned decision. -/
def processoRecusado (preencheCondicoesAdmissao : Bool) : Bool := !preencheCondicoesAdmissao

/-- Source: Lei 27/2007 [corpo] art. 17 n.º 7 (vigor 1900-01-01). An admitted file must be decided (granted or rejected)
within 90 days for a licence, or 30 days for an authorisation. The text does not say when the period starts; it is read as
starting on the day the file is admitted, once any insufficiencies are remedied (`inicio`). Last day for the decision. -/
def prazoDecisao17 (licenciamento : Bool) (inicio : Date) : Date :=
  corridos inicio (if licenciamento then 90 else 30)

/-! ## Arts. 20, 21 and 22 -/

/-- Source: Lei 27/2007 [corpo] art. 20 (vigor 2011-05-11). Television operators must start broadcasting within 12
months from the date of the final decision granting the title: last day. -/
def prazoInicioEmissoes (decisaoFinal : Date) : Date := addMonths decisaoFinal 12

/-- Source: Lei 27/2007 [corpo] art. 20 (vigor 2011-05-11). The operator started in time. -/
def iniciouEmTempo (decisaoFinal inicio : Date) : Bool := decide (inicio ≤ prazoInicioEmissoes decisaoFinal)

/-- Source: Lei 27/2007 [corpo] art. 21 n.º 1 (vigor 1900-01-01). The ERC pronounces on a modification of the licensed or
authorised project within 90 days: last day. -/
def prazoPronunciaModificacao (pedido : Date) : Date := corridos pedido 90

/-- Source: Lei 27/2007 [corpo] art. 21 n.º 2 (vigor 1900-01-01). A modification of the programme services may take
place only at the operator's request, strictly after three years from the grant of a licence, or one year from the grant
of an authorisation. -/
def modificacaoAdmissivel (licenca requerida : Bool) (atribuicao dia : Date) : Bool :=
  requerida && decide (addMonths atribuicao (if licenca then 36 else 12) < dia)

/-- Source: Lei 27/2007 [corpo] art. 22 n.º 1 (vigor 1900-01-01). Licences and authorisations last 15 years and are
renewable for equal periods: end of the period that starts on `inicio`. -/
def termoTitulo (inicio : Date) : Date := addMonths inicio (15 * 12)

/-- Source: Lei 27/2007 [corpo] art. 22 n.º 2 (vigor 1900-01-01). The request to renew must be filed with the ERC between
240 and 180 days before the end of the period (`fim`, `pedido` as day numbers `Date.toDays`). -/
def pedidoRenovacaoEmTempo (fim pedido : Nat) : Bool := decide (fim ≤ pedido + 240) && decide (pedido + 180 ≤ fim)

/-- Source: Lei 27/2007 [corpo] art. 22 n.º 3 (vigor 1900-01-01). The ERC decides on the renewal up to 90 days before the
end of the period. -/
def decisaoRenovacaoEmTempo (fim decisao : Nat) : Bool := decide (decisao + 90 ≤ fim)

/-- Source: Lei 27/2007 [corpo] art. 22 n.º 5 (vigor 1900-01-01). Renewal is granted only when the operator is recognised
to have complied with its obligations and conditions. -/
def renovacaoPodeSerConcedida (cumprimentoReconhecido : Bool) : Bool := cumprimentoReconhecido

/-- Between a timely request and the legal date for the decision the ERC has at least 90 days. -/
theorem erc_tem_90_dias (fim pedido : Nat) (h : pedidoRenovacaoEmTempo fim pedido = true) :
    pedido + 90 ≤ fim - 90 := by
  unfold pedidoRenovacaoEmTempo at h
  simp at h
  omega

/-- The renewal window (60 days wide) is never empty, and a request filed on time can always be decided in time. -/
theorem renovacao_janela_nao_vazia (fim : Nat) (h : 240 ≤ fim) :
    ∃ p, pedidoRenovacaoEmTempo fim p = true ∧ decisaoRenovacaoEmTempo fim (fim - 90) = true := by
  refine ⟨fim - 200, ?_, ?_⟩ <;> simp [pedidoRenovacaoEmTempo, decisaoRenovacaoEmTempo] <;> omega

/-! ## Art. 25 -/

/-- Class of a television programme service for the priority order of art. 25 n.º 1. -/
inductive ClasseServico
  | generalista | informacaoGeral | cientificoEducativoCultural | outro
  deriving DecidableEq, Repr

/-- Source: Lei 27/2007 [corpo] art. 25 n.º 1 (vigor 2021-02-17). Priority (0 is first) of a service in the order and
presentation of the offer of a distribution operator: successively, services of Portuguese original expression of general
content, of general information, of scientific, educational or cultural character. Other services come after. The
coverage and the conditions of access, which the text also says to consider, are not part of this order. -/
def prioridade (origemPortuguesa : Bool) : ClasseServico → Nat
  | .generalista => if origemPortuguesa then 0 else 4
  | .informacaoGeral => if origemPortuguesa then 1 else 4
  | .cientificoEducativoCultural => if origemPortuguesa then 2 else 4
  | .outro => 4

/-- Source: Lei 27/2007 [corpo] art. 25 n.º 8 (vigor 2021-02-17). Any change to the contracted conditions that concerns the
composition or price of the offer of television services or on-demand services must be communicated to the consumer at
least 30 days in advance (`comunicacao` the day of communication, `entradaEmVigor` the day the change takes effect). -/
def comunicacaoComAntecedencia (comunicacao entradaEmVigor : Date) : Bool :=
  decide (entradaEmVigor ≥ corridos comunicacao 30)

/-- Source: Lei 27/2007 [corpo] art. 25 n.º 8 e 9 (vigor 2021-02-17). The consumer may terminate the contract without
charges when the change concerns the composition or price of the offer, unless (n.º 9) only new channels were added and
the contracted ones stay unchanged, or the price was reduced, or the change concerns only separable items, such as the
price of renting films. Under n.º 10 no contract term can prevent it. -/
def direitoResolucao (afetaComposicaoOuPreco soNovosCanaisMantendoOsContratados reducaoDePrecos
    soPrestacaoAutonomizavel : Bool) : Bool :=
  afetaComposicaoOuPreco && !(soNovosCanaisMantendoOsContratados || reducaoDePrecos || soPrestacaoAutonomizavel)

/-! ## Art. 27 -/

/-- Source: Lei 27/2007 [corpo] art. 27 n.º 4 (vigor 1900-01-01). The window in which programmes that may negatively
influence children and adolescents may be broadcast: from 22h30 to 6h (minutes since midnight: at least 1350 or below
360). -/
def janela4 (minuto : Nat) : Bool := decide (1350 ≤ minuto) || decide (minuto < 360)

/-- Source: Lei 27/2007 [corpo] art. 27 n.º 5 (vigor 1900-01-01). The window for programmes that may negatively influence
children and young people: from 24h to 6h (minute below 360). -/
def janela5 (minuto : Nat) : Bool := decide (minuto < 360)

/-- Inputs for the broadcast of a programme in a television service. -/
structure Emissao where
  /-- Manifestly, seriously and gravely harms the free development of children (n.º 3). -/
  gravementeNocivo : Bool
  /-- Other programmes that may negatively influence children (n.º 4 and 5). -/
  nocivo : Bool
  acessoCondicionado : Bool
  identificativoPermanente : Bool
  minuto : Nat
  /-- Broadcast in a news service, of journalistic importance, with ethics and a prior warning (n.º 10). -/
  emNoticiosoComImportanciaEticaEAdvertencia : Bool

/-- Source: Lei 27/2007 [corpo] art. 27 n.º 3 e 10 (vigor 1900-01-01). Programmes that manifestly, seriously and gravely
harm minors (pornography, gratuitous violence) may not be broadcast in free-access services, except in news services
under n.º 10. -/
def cumpreN3 (e : Emissao) : Bool :=
  !e.gravementeNocivo || e.acessoCondicionado || e.emNoticiosoComImportanciaEticaEAdvertencia

/-- Source: Lei 27/2007 [corpo] art. 27 n.º 4, 8 e 10 (vigor 1900-01-01). Other harmful programmes need a permanent visual
identifier and may be broadcast only between 22h30 and 6h; conditioned-access services are exempt from n.º 4 (n.º 8), and
news services under n.º 10. -/
def cumpreN4 (e : Emissao) : Bool :=
  !e.nocivo || e.emNoticiosoComImportanciaEticaEAdvertencia || e.acessoCondicionado ||
    (e.identificativoPermanente && janela4 e.minuto)

/-- Source: Lei 27/2007 [corpo] art. 27 n.º 5 e 10 (vigor 1900-01-01). Other harmful programmes (for children and young
people) need a permanent visual identifier and may be broadcast only between 24h and 6h. Art. 27 n.º 8 does not exempt
conditioned-access services from this paragraph. -/
def cumpreN5 (e : Emissao) : Bool :=
  !e.nocivo || e.emNoticiosoComImportanciaEticaEAdvertencia || (e.identificativoPermanente && janela5 e.minuto)

/-- Source: Lei 27/2007 [corpo] art. 27 n.º 3 a 5, 8 e 10 (vigor 1900-01-01). A television broadcast is allowed when it
meets n.º 3, 4 and 5 together. -/
def emissaoPermitida (e : Emissao) : Bool := cumpreN3 e && cumpreN4 e && cumpreN5 e

/-- Source: Lei 27/2007 [corpo] art. 27 n.º 6 (vigor 1900-01-01). On-demand programmes that may negatively influence
children and young people may be made available only with a permanent visual identifier and technical functions that
let those with parental responsibility block access. -/
def servicoAPedidoPermitido (nocivo identificativoPermanente controloParental : Bool) : Bool :=
  !nocivo || (identificativoPermanente && controloParental)

/-- Source: Lei 27/2007 [corpo] art. 27 n.º 2 (vigor 1900-01-01). Audiovisual media services may not incite violence or
hatred against groups, or publicly incite terrorist offences. -/
def elementoProgramacaoPermitido (incitaViolenciaOuOdio incitaTerrorismo : Bool) : Bool :=
  !incitaViolenciaOuOdio && !incitaTerrorismo

/-- The window of n.º 5 lies inside that of n.º 4. -/
theorem window5_subset_window4 (m : Nat) (h : janela5 m = true) : janela4 m = true := by
  simp [janela5, janela4] at *
  omega

/-- Finding that depends on the reading: whenever n.º 5 is met, n.º 4 is met, so n.º 4 never adds a
restriction if "adolescentes" and "jovens" are the same group. No defect if they are different
groups and the two numbers are about different contents. -/
theorem n4_never_binds (e : Emissao) (h : cumpreN5 e = true) : cumpreN4 e = true := by
  unfold cumpreN5 at h
  unfold cumpreN4
  cases hn : e.nocivo <;> cases hj : e.emNoticiosoComImportanciaEticaEAdvertencia <;> simp_all
  have := window5_subset_window4 e.minuto (by simp_all)
  simp_all

/-- In the same reading, for a conditioned-access service the exemption of n.º 8 from n.º 4 changes
nothing: the broadcast is allowed exactly when n.º 3 and n.º 5 are met. -/
theorem permitted_cond_access_iff (e : Emissao) (h : e.acessoCondicionado = true) :
    emissaoPermitida e = (cumpreN3 e && cumpreN5 e) := by
  have h4 : cumpreN4 e = true := by simp [cumpreN4, h]
  simp [emissaoPermitida, h4]

/-- Without the news exception, a gravely harmful programme in a free-access service is never allowed. -/
theorem grave_free_access_forbidden (e : Emissao) (h1 : e.gravementeNocivo = true) (h2 : e.acessoCondicionado = false)
    (h3 : e.emNoticiosoComImportanciaEticaEAdvertencia = false) : emissaoPermitida e = false := by
  simp [emissaoPermitida, cumpreN3, h1, h2, h3]

/-! ## Art. 29 -/

/-- Source: Lei 27/2007 [corpo] art. 29 n.º 2, 3 e 4 (vigor 1900-01-01). The announced programming (content, duration,
time) may be changed only with more than 48 hours' notice (`antecedenciaHoras`), unless the nature of the events, the need
to cover unforeseen events or force majeure justify it (n.º 3); in every case the change is communicated to the public
in the service concerned (n.º 4). -/
def alteracaoProgramacaoPermitida (antecedenciaHoras : Nat) (excecao comunicadaAoPublico : Bool) : Bool :=
  (decide (48 < antecedenciaHoras) || excecao) && comunicadaAoPublico

/-- Source: Lei 27/2007 [corpo] art. 29 n.º 5 (vigor 1900-01-01). The announcement of programming in other media must
carry the identifier of art. 27 n.º 4 (when the programme is subject to it). -/
def anuncioOutrosOrgaosConforme (sujeitoAoIdentificativo comIdentificativo : Bool) : Bool :=
  !sujeitoAoIdentificativo || comIdentificativo

/-- Exactly 48 hours' notice is not enough ("superior a quarenta e oito horas"), 49 is. -/
theorem cliff_48h :
    alteracaoProgramacaoPermitida 48 false true = false ∧ alteracaoProgramacaoPermitida 49 false true = true := by
  decide

/-- Without a communication to the public no change is allowed, even in force majeure. -/
theorem sem_comunicacao_nunca (h : Nat) (x : Bool) : alteracaoProgramacaoPermitida h x false = false := by
  simp [alteracaoProgramacaoPermitida]

end Law.Acts.Lei_27_2007.P001
