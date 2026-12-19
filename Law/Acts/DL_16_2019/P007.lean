import Law.Common

/-!
# DL 16/2019 (space law) — batch 007

Articles formalized (all DL 16/2019 [corpo]):
* art. 5 (prior qualification: which elements each operator type may qualify, renunciation with 90 days'
  notice, causes of extinction, hearing of at least 10 days, loss of certificate under n.º 4);
* art. 6 (licence types, classification, prior notification of at least 7 days for global / joint
  multiple licences, addressees of the AE's communication);
* art. 8 (90-day decision, timing of the documents for other authorisations, mandatory opinions,
  notification of the Regions, special regime situations, 30-day confirmation under n.º 8);
* art. 9-C (240-day decision; launch-centre licence needs prior Government approval);
* art. 9-D (prior approval of the launch centre: 5 / 80 / 160 / 210-day chain, binding regional opinion
  within 90 days, reduction by one third);
* art. 10 (licence duration; launch centre initial term at most 15 years, renewal condition);
* art. 11 (transfer: authorisation conditions, 60 / 120-day decision, Government approval, caducity);
* art. 14 (renunciation notice: 120 / 180 days unless a shorter term is authorised);
* art. 15 (mandatory revocation grounds; hearing of at least 10 days before the decision);
* art. 16 (registration duty, who promotes it, 2-day deadline);
* art. 19 (compulsory insurance, proof by 31 January, dispensation / reduction cases);
* art. 20 (incident reporting within 24 hours; immediate report of serious accidents and addressees;
  technical examination);
* art. 22 n.º 3 (reply to requests or complaints within six months);
* art. 24 (offences a)–o), coima frames, determinative / non-determinative split, halving for
  attempt or negligence);
* art. 25 (accessory sanctions and their periods);
* art. 26 (distribution of the coima proceeds).

Triaged: none (every article carries a decidable rule). Art. 22 n.ºs 1, 2, 4–6 and art. 26 n.ºs 1, 2, 6
are organisational and left out; art. 22 is formalized through its n.º 3.

## Modelling choices and readings
* Money in cents. Day periods are compared through `Date.toDays` (calendar days, as the text gives no
  "úteis"). Art. 20's 24-hour period is in hours (`Nat`) from the moment of knowledge.
* "Antecedência não inferior a N dias" / "antecedência mínima de N dias": the effective / operation date is
  at least N days after the notice date.
* Art. 15 n.º 2: the decision is read as not being issued before the hearing period fixed by the AE ends.
* Art. 24 n.º 7 halving: the only odd limit is 44 891,81 €; halved limits are rounded inward (minimum up,
  maximum down), so 4 489 181 cents → 2 244 590 cents. The statute gives no rounding.
* Art. 9-D n.º 5 "reduzidos em um terço": reduced period = `d - d / 3` (the reduction is rounded down).
* Judgment-laden conditions ("determinante", "impacto relevante", "reduzido risco", "prejuízos materiais
  relevantes", the portaria cases of art. 19 n.º 3) are `Bool` inputs. Capital minimum of the insurance
  (portaria) is a parameter.
* Art. 6 classification: one operator and one operation → unitária; one operator and a series → global;
  several operators → conjunta, integrada for one launcher operation, múltipla for a series.

## Theorems
* `qp_renuncia_monotona`, `qp_audiencia_iff` (art. 5).
* `notificacao_previa_so_global_multipla` (art. 6 n.º 3).
* `cadeia_9D_ordenada`, `cadeia_9D_reduzida_ordenada`, `governo_antes_da_licenca`,
  `parecer_regional_cabe_iff` (arts. 9-C / 9-D).
* `renuncia_licenca_mais_longa_que_qp` (arts. 5 n.º 5 b) / 14 n.º 2).
* `moldura_valida`, `moldura_reduzida_valida`, `todas_alineas_com_moldura` (art. 24).
* `reparticao_soma_100` (art. 26).
* Findings theorems below.

## Findings
1. Art. 9-D n.º 5: «podem ser reduzidos pela Agência Espacial Portuguesa em um terço nas situações
   previstas no n.º 6 do artigo 9.º-C». Art. 9-C (vigor 2024-02-03) has only n.ºs 1–5. Read literally the
   reduction power has no triggering situation: `reducao_9D_literal_nunca`; the readings differ exactly
   when the (unknown) intended situation holds: `reducao_9D_leituras_diferem_iff`.
2. Art. 24 n.º 5 for alínea i) («A transmissão de licença em violação das condições previstas no artigo
   11.º»): both frames are conditioned on «a informação falsa ou incorreta» being / not being
   determinative. A transfer in breach of art. 11 without any false information meets neither condition
   on a strict reading (no frame: `transmissao_sem_info_falsa_sem_moldura_estrita`); on a vacuous reading
   it falls in the lowest frame b) (`transmissao_sem_info_falsa_moldura_vacua`).
3. Art. 25 n.º 2: the periods of the accessory sanction for alíneas b), d), e), f), g) are given «no caso
   de falta de licença de operações espaciais» / «de operação de centro de lançamento», copied from n.º 1.
   Offences b), d), e), f) are committed by operators who hold a licence, so read literally no period
   applies (`periodo_n2_literal_licenciado_none`); reading «falta de licença» as the type of licence held
   gives the n.º 1 periods (`periodo_n2_proposital_some`).
4. Art. 26 n.ºs 4 and 5 overlap: an offence in the maritime territory of a Region (or on board a vessel
   there) is both «no território ... marítimo das Regiões Autónomas» (State 60 / Region 30 / AE 10) and
   «em espaço marítimo nacional ou a bordo de embarcações» (State 60 / AE 30 / Fundo Azul 10); no rule
   orders them: `reparticao_conflito`. Depends on reading «espaço marítimo nacional» as including the
   Regions' maritime zones (it does for the vessel case regardless); lex specialis may favour n.º 4.

## Notes (not findings)
* Art. 5 n.º 2 b) and art. 6 n.º 5 are revoked. Art. 10 n.º 3 sends renewal to the regulation «conforme o
  disposto no n.º 1 do artigo 9.º-C» and to «condições ali mencionadas»; 9-C n.º 1 mentions no conditions
  (they are in art. 9-B), a harmless slip: the renewal bar is modelled as a `Bool` "modification".
* Art. 24 n.º 2 frame for c) (no registration, 1 000–3 740,98 €) is higher than h) (false registration
  information, 500–1 500 €): a policy choice, not a finding.
* Art. 20 n.º 2 names «Gabinete de Investigação de Acidentes Marítimos e da Autoridade para a Meteorologia
  Aeronáutica» as one body (GAMA).
-/

namespace Law.Acts.DL_16_2019.P007

open Law

/-! ## Art. 5 — prior qualification -/

inductive Operador
  | centroLancamento | lancamentoRetorno | comandoControlo
  deriving DecidableEq, Repr

inductive ElementoQP
  | capacidade   -- n.º 2 a)
  | objeto       -- n.º 2 c)
  | sistemas     -- n.º 2 d)
  deriving DecidableEq, Repr

/-- Source: DL 16/2019 [corpo] art. 5 n.º 2 (vigor 2024-02-03). Which elements prior qualification can
attest for each operator type (a) capacity: all three; c) space object: launch/return and command and
control; d) systems: command and control only). -/
def elementoQualificavel : Operador → ElementoQP → Bool
  | _, .capacidade => true
  | .lancamentoRetorno, .objeto => true
  | .comandoControlo, .objeto => true
  | .comandoControlo, .sistemas => true
  | _, _ => false

/-- Source: DL 16/2019 [corpo] art. 5 n.º 2 (vigor 2024-02-03). Information covered by a prior
qualification certificate need not be submitted in licensing. -/
def dispensaSubmissao (temCertificado infoNoCertificado : Bool) : Bool :=
  temCertificado && infoNoCertificado

/-- Source: DL 16/2019 [corpo] art. 5 n.º 5 b) (vigor 2024-02-03). Renunciation of the certificate:
written declaration at least 90 days before the intended effective date, unless the AE expressly
consents to a shorter period. -/
def renunciaQPEficaz (declaracao efeito : Date) (consentePrazoMenor : Bool) : Bool :=
  consentePrazoMenor || decide (declaracao.toDays + 90 ≤ efeito.toDays)

inductive CausaExtincaoQP
  | cessacao              -- n.º 5 a)
  | renuncia              -- n.º 5 b)
  | alteracaoCondicoes    -- n.º 5 c)
  | incumprimento         -- n.º 5 d)
  | seguranca             -- n.º 5 e)
  | licencaExtinta        -- n.º 6
  deriving DecidableEq, Repr

/-- Source: DL 16/2019 [corpo] art. 5 n.ºs 5, 6 (vigor 2024-02-03). Whether the qualification is
extinguished: n.º 5 causes operate by law (renunciation only if effective); n.º 6 needs an AE decision,
the qualification having been given to a licence holder, and a relevant impact of that licence. -/
def qpExtingue (c : CausaExtincaoQP) (renunciaEficaz decisaoAE atribuidaATitular impactoRelevante : Bool) :
    Bool :=
  match c with
  | .renuncia => renunciaEficaz
  | .licencaExtinta => decisaoAE && atribuidaATitular && impactoRelevante
  | _ => true

/-- Source: DL 16/2019 [corpo] art. 5 n.º 7 (vigor 2024-02-03). Extinction under n.º 5 c), d), e) and
n.º 6 requires prior notification of the operator. -/
def qpExigeAudiencia : CausaExtincaoQP → Bool
  | .cessacao | .renuncia => false
  | _ => true

/-- Source: DL 16/2019 [corpo] art. 5 n.º 7 (vigor 2024-02-03). The period fixed by the AE for the
operator's written reply is not less than 10 days. -/
def prazoAudienciaQPValido (dias : Nat) : Bool := decide (10 ≤ dias)

/-- Source: DL 16/2019 [corpo] art. 5 n.º 4 (vigor 2024-02-03). When an update changes the conditions
of the qualification, the operator, once notified, loses the certificate if it does not state whether it
wants a new qualification procedure. -/
def perdeCertificadoN4 (alteraCondicoes notificado pronunciou : Bool) : Bool :=
  alteraCondicoes && notificado && !pronunciou

theorem qp_renuncia_monotona (d e e' : Date) (h : e.toDays ≤ e'.toDays) :
    renunciaQPEficaz d e false = true → renunciaQPEficaz d e' false = true := by
  simp [renunciaQPEficaz]; omega

theorem qp_audiencia_iff (c : CausaExtincaoQP) :
    qpExigeAudiencia c = false ↔ (c = .cessacao ∨ c = .renuncia) := by
  cases c <;> simp [qpExigeAudiencia]

/-! ## Art. 6 — licence types -/

inductive TipoLicenca
  | unitaria | global | conjuntaIntegrada | conjuntaMultipla
  deriving DecidableEq, Repr

/-- Source: DL 16/2019 [corpo] art. 6 n.ºs 1, 2 (vigor 1900-01-01). Licence type from the number of
operators and whether a series of operations (of launches, for joint licences) is covered. -/
def classificarLicenca (nOperadores : Nat) (serie : Bool) : TipoLicenca :=
  if nOperadores ≤ 1 then (if serie then .global else .unitaria)
  else (if serie then .conjuntaMultipla else .conjuntaIntegrada)

/-- Source: DL 16/2019 [corpo] art. 6 n.º 3 (vigor 1900-01-01). Prior notification of the licensed
operations is owed by holders of a global or joint multiple licence. -/
def exigeNotificacaoPrevia : TipoLicenca → Bool
  | .global | .conjuntaMultipla => true
  | _ => false

/-- Source: DL 16/2019 [corpo] art. 6 n.º 3 (vigor 1900-01-01). Notification at least seven days before
the scheduled date of the operation (always compliant when no notification is owed). -/
def notificacaoPreviaConforme (t : TipoLicenca) (notificacao : Option Date) (operacao : Date) : Bool :=
  if exigeNotificacaoPrevia t then
    match notificacao with
    | some n => decide (n.toDays + 7 ≤ operacao.toDays)
    | none => false
  else true

inductive Entidade
  | DGRM | RegiaoAutonoma | AEP | ANEPC | GPIAAF | GAMA | AutoridadeEspacial
  deriving DecidableEq, Repr

/-- Source: DL 16/2019 [corpo] art. 6 n.º 4 (vigor 1900-01-01). Bodies the AE informs immediately of a
prior notification: DGRM for launch/return in the national maritime space, the Region for launch/return
from its land or sea territory, and always the Agência Espacial Portuguesa. -/
def destinatariosNotificacao (lancRetornoMaritimo lancRetornoRegiao : Bool) : List Entidade :=
  (if lancRetornoMaritimo then [.DGRM] else []) ++ (if lancRetornoRegiao then [.RegiaoAutonoma] else [])
    ++ [.AEP]

theorem notificacao_previa_so_global_multipla (n : Nat) (s : Bool) (d : Option Date) (op : Date) :
    exigeNotificacaoPrevia (classificarLicenca n s) = s ∧
    (s = false → notificacaoPreviaConforme (classificarLicenca n s) d op = true) := by
  cases s <;> by_cases h : n ≤ 1 <;> simp [classificarLicenca, exigeNotificacaoPrevia,
    notificacaoPreviaConforme, h]

/-! ## Art. 8 — licensing of space operations -/

/-- Source: DL 16/2019 [corpo] art. 8 n.º 1 (vigor 2024-02-03). Decision on a space-operations licence
within 90 days of receipt of the application. -/
def decisaoLicencaTempestiva (rececao decisao : Date) : Bool :=
  decide (decisao.toDays ≤ rececao.toDays + 90)

inductive MomentoSubmissao
  | comPedido | antesDeCadaOperacao
  deriving DecidableEq, Repr

/-- Source: DL 16/2019 [corpo] art. 8 n.º 3 (vigor 2024-02-03). When documents for other authorisations
are submitted: with the application for unitary and joint integrated licences; before each operation for
global and joint multiple licences if the AE so indicates (otherwise with the application). -/
def momentoSubmissao (t : TipoLicenca) (indicacaoAE : Bool) : MomentoSubmissao :=
  match t with
  | .global | .conjuntaMultipla => if indicacaoAE then .antesDeCadaOperacao else .comPedido
  | _ => .comPedido

/-- Source: DL 16/2019 [corpo] art. 8 n.º 3 b) (vigor 2024-02-03). Under per-operation submission the
operation may not proceed without the other authorisations. -/
def operacaoPermitidaN3 (m : MomentoSubmissao) (autorizacoesObtidas : Bool) : Bool :=
  match m with
  | .antesDeCadaOperacao => autorizacoesObtidas
  | .comPedido => true

/-- Source: DL 16/2019 [corpo] art. 8 n.º 5 (vigor 2024-02-03). Mandatory opinions: DGRM for
launch/return in the national maritime space; Agência Espacial Portuguesa always. -/
def pareceresObrigatorios (lancRetornoMaritimo : Bool) : List Entidade :=
  (if lancRetornoMaritimo then [.DGRM] else []) ++ [.AEP]

/-- Source: DL 16/2019 [corpo] art. 8 n.º 6 (vigor 2024-02-03). The Regions are notified of licences for
launch/return from their land or sea territory. -/
def notificaRegioesLicenca (lancRetornoRegiao : Bool) : Bool := lancRetornoRegiao

/-- Source: DL 16/2019 [corpo] art. 8 n.º 7 (vigor 2024-02-03). Situations in which the regulation may
set a special (shorter / simpler) licensing regime: a) public entity or international organisation under
an agreement with Portugal; b) exclusively scientific/R&D/education purposes or experimental activity of
proven reduced risk; c) operation outside national territory by Portuguese or established operators;
d) authorisation by another State whose regime ensures the international obligations. -/
def regimeEspecialAdmissivel (a b c d : Bool) : Bool := a || b || c || d

/-- Source: DL 16/2019 [corpo] art. 8 n.º 8 (vigor 2024-02-03). If the AE requires the information of an
extinct prior qualification certificate from a global / joint multiple licence holder, the operation may
proceed only after written confirmation of conformity. -/
def operacaoPermitidaN8 (t : TipoLicenca) (exigido confirmacaoEscrita : Bool) : Bool :=
  match t with
  | .global | .conjuntaMultipla => !exigido || confirmacaoEscrita
  | _ => true

/-- Source: DL 16/2019 [corpo] art. 8 n.º 8 (vigor 2024-02-03). The confirmation is issued within 30
days of the complete submission. -/
def confirmacaoN8Tempestiva (submissaoCompleta confirmacao : Date) : Bool :=
  decide (confirmacao.toDays ≤ submissaoCompleta.toDays + 30)

/-! ## Arts. 9-C, 9-D — launch-centre licence and prior Government approval -/

/-- Source: DL 16/2019 [corpo] art. 9-C n.º 1 (vigor 2024-02-03). Decision on a launch-centre licence
within 240 days of receipt. -/
def prazoDecisaoCentro : Nat := 240

/-- Source: DL 16/2019 [corpo] art. 9-C n.º 3 (vigor 2024-02-03). A launch-centre licence requires,
besides the AE's verification, the Government's prior approval under art. 9-D. -/
def licencaCentroAtribuivel (verificacaoAE aprovacaoPreviaGoverno : Bool) : Bool :=
  verificacaoAE && aprovacaoPreviaGoverno

/-- Source: DL 16/2019 [corpo] art. 9-C n.º 4 (vigor 2024-02-03). Documents for other authorisations of
a launch centre are submitted with the licence application. -/
def momentoSubmissaoCentro : MomentoSubmissao := .comPedido

/-- The 9-D deadlines, in days after receipt of the application by the AE. -/
structure Prazos9D where
  remessaPedido : Nat     -- n.º 3 a)
  projetoDecisao : Nat    -- n.º 3 b)
  propostaAEP : Nat       -- n.º 4 e)
  aprovacaoGoverno : Nat  -- n.º 1
  parecerRegioes : Nat    -- n.º 4 b), from the hearing
  deriving DecidableEq, Repr

/-- Source: DL 16/2019 [corpo] art. 9-D n.ºs 1, 3, 4 (vigor 2024-02-03). AE forwards the application in 5
days and its draft decision in 80; AEP proposes in 160; Government approves in 210; Regions give their
binding opinion within at most 90 days. -/
def prazos9D : Prazos9D := ⟨5, 80, 160, 210, 90⟩

/-- Reduction "em um terço" (reduction rounded down). -/
def reduzTerco (d : Nat) : Nat := d - d / 3

/-- Source: DL 16/2019 [corpo] art. 9-D n.º 5 (vigor 2024-02-03). All 9-D periods reduced by one third. -/
def prazos9DReduzidos : Prazos9D :=
  ⟨reduzTerco 5, reduzTerco 80, reduzTerco 160, reduzTerco 210, reduzTerco 90⟩

/-- Paragraphs of art. 9-C in the DB text (vigor 2024-02-03). -/
def numerosArt9C : List Nat := [1, 2, 3, 4, 5]

/-- Source: DL 16/2019 [corpo] art. 9-D n.º 5 (vigor 2024-02-03). Literal reading: reduction allowed only
in "situações previstas no n.º 6 do artigo 9.º-C", which requires that paragraph to exist. -/
def reducao9DLiteral (situacaoN6 decisaoAEP : Bool) : Bool :=
  numerosArt9C.contains 6 && situacaoN6 && decisaoAEP

/-- Source: DL 16/2019 [corpo] art. 9-D n.º 5 (vigor 2024-02-03). Purposive reading: the intended
situation is an input. -/
def reducao9DProposital (situacaoPretendida decisaoAEP : Bool) : Bool :=
  situacaoPretendida && decisaoAEP

/-- Source: DL 16/2019 [corpo] art. 9-D n.ºs 1, 5 (vigor 2024-02-03). Applicable 9-D periods. -/
def prazos9DAplicaveis (reduzido : Bool) : Prazos9D := if reduzido then prazos9DReduzidos else prazos9D

/-- Source: DL 16/2019 [corpo] art. 9-D n.º 4 b) (vigor 2024-02-03). Prior approval can be issued only if
the Regions' binding opinion is favourable when the centre is located in their territory. -/
def aprovacaoPreviaPossivel (localizacaoRegiao parecerRegiaoFavoravel : Bool) : Bool :=
  !localizacaoRegiao || parecerRegiaoFavoravel

/-- Source: DL 16/2019 [corpo] art. 9-D n.º 1 (vigor 2024-02-03). Ministers who issue the approval: defence
and science/technology, plus the sea when the centre is in the national maritime space. -/
def ministerios (espacoMaritimo : Bool) : List String :=
  ["defesa"] ++ (if espacoMaritimo then ["mar"] else []) ++ ["ciência e tecnologia"]

abbrev cadeiaOrdenada (p : Prazos9D) : Prop :=
  p.remessaPedido < p.projetoDecisao ∧ p.projetoDecisao < p.propostaAEP ∧
  p.propostaAEP < p.aprovacaoGoverno

theorem cadeia_9D_ordenada : cadeiaOrdenada prazos9D := by decide

theorem cadeia_9D_reduzida_ordenada : cadeiaOrdenada prazos9DReduzidos := by decide

/-- The Government's (possibly reduced) deadline always falls before the 240-day licence decision. -/
theorem governo_antes_da_licenca (r : Bool) :
    (prazos9DAplicaveis r).aprovacaoGoverno < prazoDecisaoCentro := by
  cases r <;> decide

/-- A regional hearing started on day `s` (after receipt) ends within the AEP's 160-day proposal deadline
iff it starts by day 70. -/
theorem parecer_regional_cabe_iff (s : Nat) :
    s + prazos9D.parecerRegioes ≤ prazos9D.propostaAEP ↔ s ≤ 70 := by
  simp [prazos9D]

/-- Finding 1: read literally, the reduction of art. 9-D n.º 5 never applies. -/
theorem reducao_9D_literal_nunca (s d : Bool) : reducao9DLiteral s d = false := by
  simp [reducao9DLiteral, numerosArt9C]

theorem reducao_9D_leituras_diferem_iff (s d : Bool) :
    reducao9DLiteral s d ≠ reducao9DProposital s d ↔ (s = true ∧ d = true) := by
  cases s <;> cases d <;> simp [reducao9DLiteral, reducao9DProposital, numerosArt9C]

/-! ## Art. 10 — duration -/

inductive LicencaGeral
  | operacoes (t : TipoLicenca)
  | centro
  deriving DecidableEq, Repr

inductive Duracao
  | operacoesLicenciadas          -- n.º 1
  | numeroOperacoes (n : Nat)     -- n.º 2
  | periodoAnos (anos : Nat)      -- n.º 2 / n.º 3
  deriving DecidableEq, Repr

/-- Source: DL 16/2019 [corpo] art. 10 n.ºs 1–3 (vigor 2024-02-03). Admissible durations: unitary and
joint integrated licences last for the licensed operations; global and joint multiple licences for a
number of operations or a period; launch-centre licences for an initial period of at most 15 years. -/
def duracaoAdmissivel : LicencaGeral → Duracao → Bool
  | .operacoes .unitaria, .operacoesLicenciadas => true
  | .operacoes .conjuntaIntegrada, .operacoesLicenciadas => true
  | .operacoes .global, .numeroOperacoes _ => true
  | .operacoes .global, .periodoAnos _ => true
  | .operacoes .conjuntaMultipla, .numeroOperacoes _ => true
  | .operacoes .conjuntaMultipla, .periodoAnos _ => true
  | .centro, .periodoAnos a => decide (a ≤ 15)
  | _, _ => false

/-- Source: DL 16/2019 [corpo] art. 10 n.º 3 (vigor 2024-02-03). Renewal of a launch-centre licence only
if no legal, regulatory, strategic or other modification affected the conditions. -/
def renovacaoCentroPossivel (modificacaoAfetaCondicoes : Bool) : Bool := !modificacaoAfetaCondicoes

/-! ## Art. 11 — transfer -/

/-- Source: DL 16/2019 [corpo] art. 11 n.ºs 1, 2, 4 (vigor 2024-02-03). Transfer may be authorised only if
the licensing conditions are met and the transferee declared acceptance; launch-centre licences also
need prior Government approval (delegable to the AEP). -/
def transmissaoAutorizavel (l : LicencaGeral) (condicoesObservadas aceitacaoTransmissario
    aprovacaoGovernoOuDelegado : Bool) : Bool :=
  condicoesObservadas && aceitacaoTransmissario &&
    (match l with | .centro => aprovacaoGovernoOuDelegado | _ => true)

/-- Source: DL 16/2019 [corpo] art. 11 n.º 3 (vigor 2024-02-03). Decision on transfer: 60 days for
space-operations licences, 120 days for launch-centre licences. -/
def prazoDecisaoTransmissao : LicencaGeral → Nat
  | .centro => 120
  | _ => 60

/-- Source: DL 16/2019 [corpo] art. 11 n.º 5 (vigor 2024-02-03). Regions notified of transfers of
launch/return licences from their territory and of launch centres located there. -/
def notificaRegioesTransmissao (l : LicencaGeral) (lancRetornoRegiao centroRegiao : Bool) : Bool :=
  match l with
  | .centro => centroRegiao
  | _ => lancRetornoRegiao

/-- Source: DL 16/2019 [corpo] art. 11 n.º 7 (vigor 2024-02-03). The authorisation lapses if the transfer
deal is not concluded within the period it fixes. -/
def autorizacaoCaduca (limite : Date) (celebracao : Option Date) : Bool :=
  match celebracao with
  | some c => decide (limite < c)
  | none => true

/-! ## Art. 14 — renunciation of the licence -/

/-- Source: DL 16/2019 [corpo] art. 14 n.º 2 (vigor 2024-02-03). Minimum notice: 120 days for
space-operations licences, 180 days for launch-centre licences. -/
def antecedenciaRenuncia : LicencaGeral → Nat
  | .centro => 180
  | _ => 120

/-- Source: DL 16/2019 [corpo] art. 14 n.ºs 1, 2 (vigor 2024-02-03). Renunciation is effective if made
before the licence term, in writing, with the minimum notice, unless the AE expressly authorises a
shorter period. -/
def renunciaLicencaEficaz (l : LicencaGeral) (aviso efeito termo : Date) (autorizaPrazoMenor : Bool) :
    Bool :=
  decide (efeito < termo) &&
    (autorizaPrazoMenor || decide (aviso.toDays + antecedenciaRenuncia l ≤ efeito.toDays))

theorem renuncia_licenca_mais_longa_que_qp (l : LicencaGeral) (aviso efeito termo : Date) :
    renunciaLicencaEficaz l aviso efeito termo false = true →
    renunciaQPEficaz aviso efeito false = true := by
  cases l <;> simp [renunciaLicencaEficaz, renunciaQPEficaz, antecedenciaRenuncia] <;> omega

/-! ## Art. 15 — revocation -/

/-- Source: DL 16/2019 [corpo] art. 15 n.º 1 (vigor 2024-02-03). The licence must be revoked on any of:
a) breach of duties (incl. lapse of other authorisations or of the insurance); b) non-compliance with AE
determinations; c) repeated failure to send art. 23 information; d) safety imperatives; e) strategic
interests. -/
def revogacaoDevida (a b c d e : Bool) : Bool := a || b || c || d || e

/-- Source: DL 16/2019 [corpo] art. 15 n.º 2 (vigor 2024-02-03). Revocation decision is lawful only after
notification, with a reply period of at least 10 days which has run out. -/
def revogacaoProcedimentoValido (notificacao : Option Date) (prazoDias : Nat) (decisao : Date) : Bool :=
  match notificacao with
  | some n => decide (10 ≤ prazoDias) && decide (n.toDays + prazoDias ≤ decisao.toDays)
  | none => false

/-! ## Art. 16 — registration -/

inductive FactoRegisto
  | estadoLancamento     -- n.º 1
  | licenciadoPT         -- n.º 3 a)
  | transferencia        -- n.º 3 b)
  | fimVidaUtil          -- n.º 3 c)
  deriving DecidableEq, Repr

inductive Responsavel
  | operadorLancamento | operador | transmitente | operadorComandoControlo
  deriving DecidableEq, Repr

/-- Source: DL 16/2019 [corpo] art. 16 n.ºs 1, 3 (vigor 2024-02-03). Registration is due unless the
object / fact is already registered under the other heading (n.º 3 applies "sempre que o mesmo não tenha
sido efetuado"). -/
def registoDevido (f : FactoRegisto) (jaRegistado : Bool) : Bool :=
  match f with
  | .estadoLancamento => true
  | _ => !jaRegistado

/-- Source: DL 16/2019 [corpo] art. 16 n.ºs 2 a), 3 (vigor 2024-02-03). Who promotes the registration. -/
def responsavelRegisto : FactoRegisto → Responsavel
  | .estadoLancamento => .operadorLancamento
  | .licenciadoPT => .operador
  | .transferencia => .transmitente
  | .fimVidaUtil => .operadorComandoControlo

/-- Source: DL 16/2019 [corpo] art. 16 n.ºs 5, 6 (vigor 2024-02-03). Information (and any update) is
submitted within two days of the launch or relevant fact. -/
def registoTempestivo (facto submissao : Date) : Bool :=
  decide (submissao.toDays ≤ facto.toDays + 2)

/-! ## Art. 19 — compulsory insurance -/

/-- Source: DL 16/2019 [corpo] art. 19 n.º 3 (vigor 2024-02-03). Cases in which a portaria may waive or
reduce the insurance: a) small objects; b) exclusively scientific / R&D / education purposes; c) other
accepted financial guarantee; d) proven reduced risk. -/
def casoDispensaReducao (a b c d : Bool) : Bool := a || b || c || d

/-- Source: DL 16/2019 [corpo] art. 19 n.ºs 1, 3 (vigor 2024-02-03). Insurance compliant: capital at
least the portaria minimum, or the reduced amount / waiver the portaria grants in a n.º 3 case. -/
def seguroConforme (capital minimo : Cents) (caso : Bool) (regimePortaria : Option Cents) : Bool :=
  match caso, regimePortaria with
  | true, some reduzido => decide (reduzido ≤ capital)   -- `reduzido = 0` is a waiver
  | _, _ => decide (minimo ≤ capital)

/-- Source: DL 16/2019 [corpo] art. 19 n.º 2 (vigor 2024-02-03). Proof of the policy for year `ano` by
31 January of that year. -/
def provaAnualTempestiva (ano : Nat) (prova : Date) : Bool := decide (prova ≤ ⟨ano, 1, 31⟩)

/-! ## Art. 20 — incidents and accidents -/

/-- Source: DL 16/2019 [corpo] art. 20 n.º 1 (vigor 2024-02-03). Incidents (or events from which a
serious incident or accident may result) are reported within 24 hours of knowledge. -/
def participacaoIncidenteTempestiva (horaConhecimento horaParticipacao : Nat) : Bool :=
  decide (horaParticipacao ≤ horaConhecimento + 24)

/-- Source: DL 16/2019 [corpo] art. 20 n.º 2 (vigor 2024-02-03). Serious accidents with external
consequences: immediate report to the AE, ANEPC and GPIAAF, plus GAMA for maritime activities. -/
def destinatariosAcidenteGrave (maritimo : Bool) : List Entidade :=
  [.AutoridadeEspacial, .ANEPC, .GPIAAF] ++ (if maritimo then [.GAMA] else [])

/-- Source: DL 16/2019 [corpo] art. 20 n.º 5 (vigor 2024-02-03). The AE must examine and report when the
event caused deaths, serious injuries or relevant material damage. -/
def exameTecnicoDevido (mortes feridosGraves prejuizosRelevantes : Bool) : Bool :=
  mortes || feridosGraves || prejuizosRelevantes

/-! ## Art. 22 n.º 3 — reply to requests and complaints -/

def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  let y := t.y + m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Source: DL 16/2019 [corpo] art. 22 n.º 3 (vigor 2024-02-03). The reasoned reply is notified within at
most six months of the request or complaint (month-end clamped). -/
def respostaTempestiva (apresentacao notificacao : Date) : Bool :=
  decide (notificacao ≤ addMonths apresentacao 6)

example : addMonths ⟨2025, 8, 31⟩ 6 = ⟨2026, 2, 28⟩ := by decide

/-! ## Art. 24 — offences and coimas -/

inductive Alinea
  | a | b | c | d | e | f | g | h | i | j | k | l | m | n | o
  deriving DecidableEq, Repr

def todasAlineas : List Alinea := [.a, .b, .c, .d, .e, .f, .g, .h, .i, .j, .k, .l, .m, .n, .o]

structure Moldura where
  min : Cents
  max : Cents
  deriving DecidableEq, Repr

/-- Source: DL 16/2019 [corpo] art. 24 n.º 2 (vigor 2024-02-03). Frame for a)–f), n), o). -/
def molduraN2 (coletiva : Bool) : Moldura :=
  if coletiva then ⟨1000000, 4489181⟩ else ⟨100000, 374098⟩

/-- Source: DL 16/2019 [corpo] art. 24 n.ºs 3, 5 a) (vigor 2024-02-03). Frame for h) and for
determinative g), i), k). -/
def molduraN3 (coletiva : Bool) : Moldura :=
  if coletiva then ⟨500000, 2500000⟩ else ⟨50000, 150000⟩

/-- Source: DL 16/2019 [corpo] art. 24 n.ºs 4, 5 b) (vigor 2024-02-03). Frame for j), l), m) and for
non-determinative g), i), k). -/
def molduraN4 (coletiva : Bool) : Moldura :=
  if coletiva then ⟨250000, 1500000⟩ else ⟨25000, 75000⟩

/-- Source: DL 16/2019 [corpo] art. 24 n.ºs 2–5 (vigor 2024-02-03). Coima frame for each offence of n.º 1.
For g), i), k) `determinante` says whether the false/incorrect information (g, i) or the missing update
(k) was determinative for the licence, qualification or transfer authorisation. -/
def moldura (x : Alinea) (coletiva determinante : Bool) : Moldura :=
  match x with
  | .a | .b | .c | .d | .e | .f | .n | .o => molduraN2 coletiva
  | .h => molduraN3 coletiva
  | .j | .l | .m => molduraN4 coletiva
  | .g | .i | .k => if determinante then molduraN3 coletiva else molduraN4 coletiva

/-- Source: DL 16/2019 [corpo] art. 24 n.ºs 6, 7 (vigor 2024-02-03). Attempt and negligence are punishable,
with both limits halved (rounded inward). -/
def molduraAplicavel (x : Alinea) (coletiva determinante tentativaOuNegligencia : Bool) : Moldura :=
  let mo := moldura x coletiva determinante
  if tentativaOuNegligencia then ⟨(mo.min + 1) / 2, mo.max / 2⟩ else mo

theorem moldura_valida : ∀ x ∈ todasAlineas, ∀ c d : Bool,
    0 < (moldura x c d).min ∧ (moldura x c d).min < (moldura x c d).max := by
  decide

theorem moldura_reduzida_valida : ∀ x ∈ todasAlineas, ∀ c d : Bool,
    (molduraAplicavel x c d true).min < (molduraAplicavel x c d true).max := by
  decide

theorem todas_alineas_com_moldura (x : Alinea) : x ∈ todasAlineas := by
  cases x <;> decide

/-- Strict reading of n.º 5 for alínea i): the frame exists only if false/incorrect information was
submitted (`infoFalsa = some determinante`). -/
def molduraTransmissaoEstrita (coletiva : Bool) (infoFalsa : Option Bool) : Option Moldura :=
  infoFalsa.map (fun det => moldura .i coletiva det)

/-- Vacuous reading: absence of false information counts as "not determinative" (n.º 5 b)). -/
def molduraTransmissaoVacua (coletiva : Bool) (infoFalsa : Option Bool) : Moldura :=
  moldura .i coletiva (infoFalsa.getD false)

/-- Finding 2 (strict reading): a transfer in breach of art. 11 without false information has no frame. -/
theorem transmissao_sem_info_falsa_sem_moldura_estrita (c : Bool) :
    molduraTransmissaoEstrita c none = none := rfl

/-- Finding 2 (vacuous reading): it gets the lowest frame of the article. -/
theorem transmissao_sem_info_falsa_moldura_vacua (c : Bool) :
    molduraTransmissaoVacua c none = molduraN4 c ∧
    ∀ x ∈ todasAlineas, ∀ d : Bool, (molduraN4 c).max ≤ (moldura x c d).max := by
  constructor
  · rfl
  · cases c <;> decide

/-! ## Art. 25 — accessory sanctions -/

/-- Period range in months. -/
structure Periodo where
  minMeses : Nat
  maxMeses : Nat
  deriving DecidableEq, Repr

/-- Source: DL 16/2019 [corpo] art. 25 n.º 1 (vigor 2024-02-03). Offence a): ban of 6 months to 2 years
when a space-operations licence is missing, 2 to 4 years when a launch-centre licence is missing. -/
def periodoN1 (faltaLicencaCentro : Bool) : Periodo :=
  if faltaLicencaCentro then ⟨24, 48⟩ else ⟨6, 24⟩

/-- Source: DL 16/2019 [corpo] art. 25 n.º 2 (vigor 2024-02-03). Offences b), d), e), f), g) admit
suspension or ban when: e) the incident/accident is proven attributable (wholly or partly) to the
operator; g) the false information was determinative for the licence or qualification. -/
def sancaoN2Admissivel (x : Alinea) (imputavel determinante : Bool) : Bool :=
  match x with
  | .b | .d | .f => true
  | .e => imputavel
  | .g => determinante
  | _ => false

/-- Kind of licence situation of the offender. -/
inductive SituacaoLicenca
  | faltaOperacoes | faltaCentro | titularOperacoes | titularCentro
  deriving DecidableEq, Repr

/-- Source: DL 16/2019 [corpo] art. 25 n.º 2 (vigor 2024-02-03). Literal reading: the periods apply only
«no caso de falta de licença» of each kind. -/
def periodoN2Literal : SituacaoLicenca → Option Periodo
  | .faltaOperacoes => some (periodoN1 false)
  | .faltaCentro => some (periodoN1 true)
  | _ => none

/-- Source: DL 16/2019 [corpo] art. 25 n.º 2 (vigor 2024-02-03). Purposive reading: the period follows the
kind of licence concerned, held or missing. -/
def periodoN2Proposital : SituacaoLicenca → Periodo
  | .faltaOperacoes | .titularOperacoes => periodoN1 false
  | .faltaCentro | .titularCentro => periodoN1 true

/-- Finding 3: a licensee committing b), d), e), f) gets no period under the literal reading. -/
theorem periodo_n2_literal_licenciado_none (s : SituacaoLicenca)
    (h : s = .titularOperacoes ∨ s = .titularCentro) : periodoN2Literal s = none := by
  rcases h with rfl | rfl <;> rfl

theorem periodo_n2_proposital_some (s : SituacaoLicenca) :
    (periodoN2Proposital s).minMeses ≥ 6 ∧ (periodoN2Proposital s).maxMeses ≤ 48 := by
  cases s <;> decide

/-! ## Art. 26 — distribution of proceeds -/

/-- Shares in percent: State, AE, Region, Fundo Azul. -/
structure Reparticao where
  estado : Nat
  autoridade : Nat
  regiao : Nat
  fundoAzul : Nat
  deriving DecidableEq, Repr

def Reparticao.total (r : Reparticao) : Nat := r.estado + r.autoridade + r.regiao + r.fundoAzul

/-- Source: DL 16/2019 [corpo] art. 26 n.º 3 (vigor 2024-02-03). General rule: State 60 %, AE 40 %. -/
def reparticaoGeral : Reparticao := ⟨60, 40, 0, 0⟩

/-- Source: DL 16/2019 [corpo] art. 26 n.º 4 (vigor 2024-02-03). Regions' land or sea territory, incl.
adjacent maritime zones: State 60 %, Region 30 %, AE 10 %. -/
def reparticaoRegiao : Reparticao := ⟨60, 10, 30, 0⟩

/-- Source: DL 16/2019 [corpo] art. 26 n.º 5 (vigor 2024-02-03). National maritime space or on board
vessels: State 60 %, AE 30 %, Fundo Azul 10 %. -/
def reparticaoMar : Reparticao := ⟨60, 30, 0, 10⟩

/-- Source: DL 16/2019 [corpo] art. 26 n.ºs 3–5 (vigor 2024-02-03). The splits that the text makes
applicable to an offence (several = unresolved conflict). -/
def reparticoesAplicaveis (territorioRegiao maritimoNacionalOuEmbarcacao : Bool) : List Reparticao :=
  let esp := (if territorioRegiao then [reparticaoRegiao] else []) ++
    (if maritimoNacionalOuEmbarcacao then [reparticaoMar] else [])
  if esp.isEmpty then [reparticaoGeral] else esp

theorem reparticao_soma_100 :
    reparticaoGeral.total = 100 ∧ reparticaoRegiao.total = 100 ∧ reparticaoMar.total = 100 := by decide

/-- Finding 4: an offence in a Region's maritime zone (or on a vessel there) meets n.ºs 4 and 5, which
give different shares to the AE (10 vs 30) and to the Region / Fundo Azul. -/
theorem reparticao_conflito :
    reparticoesAplicaveis true true = [reparticaoRegiao, reparticaoMar] ∧
    reparticaoRegiao.autoridade ≠ reparticaoMar.autoridade := by decide

end Law.Acts.DL_16_2019.P007
