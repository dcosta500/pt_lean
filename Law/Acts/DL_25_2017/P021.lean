import Law.Common

/-!
# Decreto-Lei n.º 25/2017 (execução do Orçamento do Estado para 2017), batch 021

Publication: Diário da República n.º 45/2017, Série I de 2017-03-03. Entry into force: art. 136, "no dia seguinte
ao da sua publicação" (read from the DB), hence 2017-03-04 (`entradaEmVigor`).

## Articles formalized
* 104: deadlines for the domestic-violence budget information (a) 60 days after entry into force; b) 2018-02-28).
* 106: short-duration use of public real estate (eligible owners, prior payment, transfer to DGTF by the 10th working
  day of the next semester, the 500 € de minimis, the > 50 % area scope rule, higher-education exemption, liability).
* 108 n.º 1: information on real-estate revenue due to DGTF by 2017-06-30 (n.º 2 and n.º 3 are competences).
* 109: onerosidade payments for 2014-2016 still unpaid at 2016-12-31 (n.º 1), consequences of non-payment (n.º 3),
  MNE exemption for the CPLP / Centro Norte-Sul rent (n.º 4).
* 111: DGTF opinion on renewing 1990-2005 leases (n.º 1), 90-day prior submission (n.º 2), authorization for new
  leases (n.º 3), 2017 dispensation for termination (n.º 4).
* 113: AMA prior favourable opinion (20 days) and prior communication to DGTF for leases of service counters; nullity.
* 120: 2017 recruitment control (n.º 1 cumulative requirements, n.º 4 six-month re-authorization, n.º 6 research
  institutions, n.º 7 Camões, n.º 8 nullity, n.º 10 local subsector excluded).
* 123: hiring by public-law persons and SEE companies (n.º 1 requirements, n.º 2 10-day SIRIEF submission, n.º 4
  headcount increase over 2016-12-31, n.º 5 link to art. 124 n.º 4 a), n.º 6 nullity, n.º 9 contracts ≤ 6 months).
* 124: operating-cost targets of public companies (n.º 1 ratio reduction, n.º 3 EBITDA, n.º 4 personnel and travel
  costs, n.º 5 and n.º 6 exceptions, n.º 8 transport companies + 2 p.p., n.º 9 Metro ≤ 30).
* 132: interpretive rules (n.º 1 per-entity limit in centralized procurement, n.º 2 objective subsidies, n.º 3 ANAC
  2017, n.º 5/6 fiscal-único pay cap 20 % + 7 % per extra organic unit).
* 133: multi-year commitments needing the finance minister: file by 2017-11-15; may stop if DGO database outdated.

## Modelling choices and readings
* Money in cents, rates in milli-percent (1 % = 1000); ratios and growth rates are compared by cross-multiplying,
  so nothing is rounded. Judgment facts, despachos, pareceres and authorizations are `Bool` inputs.
* Day counting: "60 dias após", "90 dias de antecedência", "10 dias após" are counted as calendar days with
  `Date.addDays` (the counting rules of the Código Civil / CPA are outside the text). The "10.º dia útil" of art. 106
  n.º 3 uses a holiday predicate as parameter. "Seis meses" (art. 120 n.º 4) uses `addMonths`, which clamps to the
  last day of the month (also a modelling choice).
* Art. 106: the amount to transfer (the share of the LOE art. 6 n.º 6 b)-e) allocations) is an input; the LOE
  percentages are not restated here. N.º 5 "mais de 50 %": exactly 50 % falls outside the scope (the word
  "exclusivamente" settles it; `area_50_fora_ambito`), so the "área inferior" clause is only a restatement.
* Art. 106 n.º 6: for higher-education institutions both n.º 3 and n.º 4 are lifted, so the n.º 3 duty never arises
  for them whatever the amount (`ensinoSuperior_sem_transferencia`). Whether LOE art. 6 n.º 6 still binds them is a
  question for the LOE, not formalized.
* Art. 113 n.º 1: the 20-day term binds AMA; the text gives no effect to silence (no tacit approval), so a late or
  missing opinion leaves the act without the required favourable opinion (`semParecer_nulo`).
* Art. 120 n.º 3 lists the opinion of n.º 1 e) as covering "nomeadamente" three topics: not formalized (open list).
* Art. 124 inputs are already "corrigidos" as the text requires (salary reinstatement, severance, LOE arts. 20-21).
  N.º 7 (SNS EPEs, adapted by ACSS) is a flag that removes n.º 1 and n.º 4 from this model.
* Art. 132 n.º 6: read as cap = 20 % + 7 % × (number of autonomous organic units other than the Serviços Centrais and
  the Serviços de Ação Social), when the institution has three or more autonomous organic units.
* Year-limited parts (109 n.º 1, 111 n.º 4, 120 n.º 1 and n.º 5, 132 n.º 3, and the dated deadlines) are formalized
  with the year as a condition; none of these articles is limited to 2017 as a whole.

## Findings
* Art. 120 n.º 4: «a contar da data da emissão da autorização prevista no número anterior». Only the
  wrong reference is claimed: n.º 3 has no authorization, only the content of the parecer of n.º 1
  e). That the six months have no start, or run from the parecer, is not claimed: the only
  authorization that the article has before is that of n.º 1, by the «membros do Governo
  responsáveis pelas áreas das finanças e da Administração Pública», and it is also they who receive
  the new request. `prazo120_leituras_diferem` only shows what counting from the parecer would
  change.

## Notes (not findings)
* Art. 120 n.º 7 waives the finance/AP opinion but still requires n.º 1 a)-e), which includes e), the opinion of the
  sector member; consistent (different members).
* Art. 123 n.º 5 says a headcount increase that raises personnel costs must come with a request for dispensation of
  art. 124 n.º 4 a); under art. 124 n.º 5 that dispensation exists only in the cases a)-c), and for restructuring
  (n.º 6) only with a headcount increase. `aumentoGastos_sem_caso_n5_viola` shows that outside those cases a cost
  increase breaches art. 124 n.º 4 a) whatever is requested.
* Art. 124 n.º 8 is a genuine relaxation of n.º 1: every company meeting n.º 1 meets the n.º 8 bound
  (`n1_implica_n8`), and n.º 8 admits cost growth above turnover growth (`n8_mais_largo`).

## Left out
* 108 n.º 2-3, 111 n.º 3 grounds, 113 n.º 3 list beyond a predicate, 120 n.º 3 content, 123 n.º 3 adaptations,
  124 n.º 7 and n.º 10, 132 n.º 4: competences and open-textured content without a decidable condition.
-/

namespace Law.Acts.DL_25_2017.P021

open Law

/-! ## Shared date helpers -/

/-- Source: DL 25/2017 [decreto] art. 104 a) (vigor 1900-01-01). Entry into force of the DL (art. 136: the day after
publication on 2017-03-03), the trigger of the 60-day term. -/
def entradaEmVigor : Date := ⟨2017, 3, 4⟩

/-- Adds `k` months, clamping the day to the month's length (modelling choice). -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  let y := t.y + m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- `a` is on or before `b`, by day number. -/
def onOrBefore (a b : Date) : Prop := a.toDays ≤ b.toDays

instance (a b : Date) : Decidable (onOrBefore a b) := inferInstanceAs (Decidable (_ ≤ _))

/-! ## Art. 104 -/

/-- Source: DL 25/2017 [decreto] art. 104 a) (vigor 1900-01-01). Deadline for the information on the amounts
inscribed in the budget: 60 days after entry into force. -/
def prazo104a : Date := entradaEmVigor.addDays 60

/-- Source: DL 25/2017 [decreto] art. 104 b) (vigor 1900-01-01). Deadline for the execution information and the
estimate of exemptions granted to victims: 28 February 2018. -/
def prazo104b : Date := ⟨2018, 2, 28⟩

/-- Source: DL 25/2017 [decreto] art. 104 (vigor 1900-01-01). Each coordinating entity complies when it sends the
information to both CIG and DGO by the relevant deadline. -/
def cumpre104 (sentCIG sentDGO : Option Date) (deadline : Date) : Bool :=
  match sentCIG, sentDGO with
  | some a, some b => decide (onOrBefore a deadline) && decide (onOrBefore b deadline)
  | _, _ => false

/-- The a) deadline falls on 3 May 2017, well before the b) deadline. -/
theorem prazo104a_valor : prazo104a = ⟨2017, 5, 3⟩ ∧ prazo104a < prazo104b := by decide +kernel

/-! ## Art. 106 — short-duration use -/

/-- Kind of owner of a public property. -/
inductive Titular
  | estado
  | organismoPublico   -- public body with legal personality, with or without financial autonomy
  | empresa | fundacao | associacaoPublica
  deriving DecidableEq, Repr

/-- Source: DL 25/2017 [decreto] art. 106 n.º 1 (vigor 1900-01-01). Properties of the State or of public bodies that
are not companies, foundations or public associations may be used for short periods by third parties. -/
def titularElegivel : Titular → Bool
  | .estado | .organismoPublico => true
  | _ => false

/-- The regulation required by n.º 1 a)-d). -/
structure Regulamento where
  contrapartidaMinimaM2Hora : Bool  -- a) minimum price per m²/hour
  periodoDisponivel : Bool          -- b)
  responsabilidadeDespesas : Bool   -- c)
  procedimentoPropostas : Bool      -- d)

/-- Source: DL 25/2017 [decreto] art. 106 n.º 5 (vigor 1900-01-01). The conditions of n.º 1 to 4 and 7 apply only
when the use involves more than 50 % of the useful area (area in m², as two naturals). -/
def noAmbito106 (areaUsada areaUtil : Nat) : Bool := decide (2 * areaUsada > areaUtil)

/-- Source: DL 25/2017 [decreto] art. 106 n.º 1 (vigor 1900-01-01). A short-duration use within the n.º 5 scope is
lawful only on an eligible property and under a regulation fixing at least a)-d); out of scope, none is required. -/
def usoPermitido106 (t : Titular) (r : Regulamento) (areaUsada areaUtil : Nat) : Bool :=
  !noAmbito106 areaUsada areaUtil ||
    (titularElegivel t && r.contrapartidaMinimaM2Hora && r.periodoDisponivel &&
      r.responsabilidadeDespesas && r.procedimentoPropostas)

/-- Source: DL 25/2017 [decreto] art. 106 n.º 2 (vigor 1900-01-01). Payment must precede the start of the use and be
supported by an accounting document (in scope only, by n.º 5). -/
def pagamentoRegular106 (inScope : Bool) (pagamento inicio : Date) (documento : Bool) : Bool :=
  !inScope || (decide (pagamento.toDays < inicio.toDays) && documento)

/-- Start of the semester following the one in which the use took place (`h = 1` or `2`). -/
def inicioSemestreSeguinte (y h : Nat) : Date := if h = 1 then ⟨y, 7, 1⟩ else ⟨y + 1, 1, 1⟩

/-- Working days among the `n` days starting at day number `start` (weekends and the given holidays excluded). -/
def diasUteis (feriado : Date → Bool) (start : Nat) : Nat → Nat
  | 0 => 0
  | n + 1 =>
    let t := Date.ofDays (start + n)
    diasUteis feriado start n + (if (t.toDays + 2) % 7 < 5 && !feriado t then 1 else 0)

theorem diasUteis_le (f : Date → Bool) (s : Nat) : ∀ n, diasUteis f s n ≤ n
  | 0 => by simp [diasUteis]
  | n + 1 => by
    have := diasUteis_le f s n
    simp only [diasUteis]; split <;> omega

/-- Source: DL 25/2017 [decreto] art. 106 n.º 3 (vigor 1900-01-01). A transfer made on `t` is on time when fewer
than ten working days of the following semester have elapsed before `t` (i.e. `t` is at most the 10th working day). -/
def transferenciaATempo (feriado : Date → Bool) (y h : Nat) (t : Date) : Bool :=
  let s := (inicioSemestreSeguinte y h).toDays
  decide (diasUteis feriado s (t.toDays - s) < 10)

/-- Situation of one semester of short-duration uses of one property. -/
structure Semestre106 where
  inScope : Bool            -- n.º 5: the uses involve > 50 % of the area
  ensinoSuperior : Bool     -- n.º 6
  montanteAfetacao : Cents  -- total contrapartidas allocated to LOE art. 6 n.º 6 b)-e) in the semester

/-- Source: DL 25/2017 [decreto] art. 106 n.º 4 (vigor 1900-01-01). De minimis: no transfer when the semester's
allocated amount is at most 500 €. -/
def deMinimis106 (montante : Cents) : Bool := decide (montante ≤ 50000)

/-- Source: DL 25/2017 [decreto] art. 106 n.º 3 (vigor 1900-01-01). The service must transfer the allocated amount to
DGTF, unless out of scope (n.º 5), a higher-education institution (n.º 6) or within the 500 € de minimis (n.º 4). -/
def deveTransferir106 (s : Semestre106) : Bool :=
  s.inScope && !s.ensinoSuperior && !deMinimis106 s.montanteAfetacao

/-- Source: DL 25/2017 [decreto] art. 106 n.º 7 (vigor 1900-01-01). Breach of n.º 3 (no timely transfer when due)
makes the head of the service civilly, financially and disciplinarily liable. -/
def responsabilidadeDirigente106 (feriado : Date → Bool) (s : Semestre106) (y h : Nat)
    (transferencia : Option Date) : Bool :=
  deveTransferir106 s &&
    match transferencia with
    | none => true
    | some t => !transferenciaATempo feriado y h t

/-- A transfer within the first ten calendar days of the next semester is on time whatever the holidays. -/
theorem primeiros_10_dias_a_tempo (f : Date → Bool) (y h : Nat) (t : Date)
    (ht : t.toDays < (inicioSemestreSeguinte y h).toDays + 10) : transferenciaATempo f y h t = true := by
  unfold transferenciaATempo
  have := diasUteis_le f (inicioSemestreSeguinte y h).toDays (t.toDays - (inicioSemestreSeguinte y h).toDays)
  simp only [decide_eq_true_eq]; omega

/-- Exactly half of the area is outside the n.º 5 scope. -/
theorem area_50_fora_ambito (a : Nat) : noAmbito106 a (2 * a) = false := by
  simp [noAmbito106]

/-- Higher-education institutions never owe the n.º 3 transfer, whatever the amount. -/
theorem ensinoSuperior_sem_transferencia (s : Semestre106) (h : s.ensinoSuperior = true) :
    deveTransferir106 s = false := by
  simp [deveTransferir106, h]

/-- The 500 € threshold is a cliff: at 500 € nothing is transferred, at 500,01 € the whole amount is. -/
theorem cliff_500 :
    deveTransferir106 ⟨true, false, 50000⟩ = false ∧ deveTransferir106 ⟨true, false, 50001⟩ = true := by decide

/-! ## Art. 108 -/

/-- Source: DL 25/2017 [decreto] art. 108 n.º 1 (vigor 1900-01-01). Content of the information on lease and lasting
use revenue: matrix entry, registration, location and occupation title. -/
structure Info108 where
  inscricaoMatricial : Bool
  registo : Bool
  localizacao : Bool
  tituloOcupacao : Bool

/-- Source: DL 25/2017 [decreto] art. 108 n.º 1 (vigor 1900-01-01). State services and non-business public bodies
comply when the complete information reaches DGTF by 30 June 2017. -/
def cumpre108 (t : Titular) (i : Info108) (envio : Option Date) : Bool :=
  !titularElegivel t ||
    (i.inscricaoMatricial && i.registo && i.localizacao && i.tituloOcupacao &&
      match envio with
      | some d => decide (onOrBefore d ⟨2017, 6, 30⟩)
      | none => false)

/-! ## Art. 109 — princípio da onerosidade -/

/-- An onerosidade counterpart owed by a service. -/
structure Contrapartida where
  anoDevida : Nat
  liquidada : Bool
  comunicada : Bool
  pagamento : Option Date

/-- Source: DL 25/2017 [decreto] art. 109 n.º 1 (vigor 1900-01-01). In 2017 DGTF notifies payment of counterparts
liquidated, communicated and due in 2014-2016 that were not paid by 31 December 2016. -/
def notificavel109 (anoNotificacao : Nat) (c : Contrapartida) : Bool :=
  anoNotificacao == 2017 && c.liquidada && c.comunicada &&
    2014 ≤ c.anoDevida && c.anoDevida ≤ 2016 &&
    match c.pagamento with
    | none => true
    | some d => !decide (onOrBefore d ⟨2016, 12, 31⟩)

/-- Consequences of non-payment under n.º 3. -/
structure Consequencias109 where
  art113A6 : Bool                   -- DL 280/2007 art. 113.º-A n.º 6 applies (mandatory)
  suspensaoContratosServico : Bool  -- may be suspended (FRCP-funded contracts of the service)
  suspensaoContratosMinisterio : Bool  -- only with a despacho of the finance minister

/-- Source: DL 25/2017 [decreto] art. 109 n.º 3 (vigor 1900-01-01). Non-payment triggers DL 280/2007 art. 113.º-A
n.º 6; suspension of the service's FRCP contracts is optional; ministry-wide suspension needs a finance despacho. -/
def consequencias109 (incumpriu decideSuspender despachoFinancas : Bool) : Consequencias109 :=
  ⟨incumpriu, incumpriu && decideSuspender, incumpriu && decideSuspender && despachoFinancas⟩

/-- Source: DL 25/2017 [decreto] art. 109 n.º 4 (vigor 1900-01-01). The MNE is exempt from onerosidade for the rent
of the property ceded for the CPLP and Centro Norte-Sul headquarters. -/
def isentoMNE109 (entidadeMNE rendaSedeCPLP : Bool) : Bool := entidadeMNE && rendaSedeCPLP

/-- Paid on 31-12-2016 is not notifiable; paid on 1-1-2017 still is. -/
theorem notificavel109_fronteira :
    notificavel109 2017 ⟨2015, true, true, some ⟨2016, 12, 31⟩⟩ = false ∧
    notificavel109 2017 ⟨2015, true, true, some ⟨2017, 1, 1⟩⟩ = true := by decide

/-! ## Art. 111 — leases for public services -/

/-- Source: DL 25/2017 [decreto] art. 111 n.º 1 (vigor 1900-01-01). Renewal of leases concluded by the State or
public institutes between 1990 and 2005 is subject to a DGTF opinion. -/
def renovacaoSujeitaParecer111 (porEstadoOuInstituto : Bool) (anoCelebracao : Nat) : Bool :=
  porEstadoOuInstituto && 1990 ≤ anoCelebracao && anoCelebracao ≤ 2005

/-- Source: DL 25/2017 [decreto] art. 111 n.º 2 (vigor 1900-01-01). Such leases must reach DGTF 90 days before the
start of the period for opposing renewal. -/
def envioATempo111 (envio inicioOposicao : Date) : Bool :=
  decide (envio.toDays + 90 ≤ inicioOposicao.toDays)

/-- Source: DL 25/2017 [decreto] art. 111 n.º 3 (vigor 1900-01-01). New leases under DL 280/2007 need the finance
minister's authorization, given after a favourable despacho of the sector minister on cost-benefit grounds. -/
def celebracaoAutorizada111 (despachoSetorFavoravel autorizacaoFinancas : Bool) : Bool :=
  despachoSetorFavoravel && autorizacaoFinancas

/-- Source: DL 25/2017 [decreto] art. 111 n.º 4 (vigor 1900-01-01). In 2017, revocation, denunciation or resolution
of a lease by the State or a public institute needs no prior finance authorization if it implies no indemnity and no
acquisition or new lease with a higher rent. -/
def cessacaoDispensada111 (ano : Nat) (indemnizacao aquisicao : Bool) (rendaAtual : Cents)
    (novaRenda : Option Cents) : Bool :=
  ano == 2017 && !indemnizacao && !aquisicao &&
    match novaRenda with
    | none => true
    | some r => decide (r ≤ rendaAtual)

/-! ## Art. 113 — service counters (postos de atendimento) -/

/-- Entities listed in n.º 3 ("designadamente", so the list is open: `outro`). -/
inductive EntidadePosto
  | apa | act | at | ccdr | drap | iapmei | icnf | imt | iss | iefp | irn | ipdj | sef | outro
  deriving DecidableEq, Repr

/-- Source: DL 25/2017 [decreto] art. 113 n.º 3 (vigor 1900-01-01). A counter is covered when it serves one of the
listed entities, or is otherwise a public service counter (open list). -/
def postoAbrangido113 (e : EntidadePosto) (outroPostoAtendimento : Bool) : Bool :=
  match e with
  | .outro => outroPostoAtendimento
  | _ => true

/-- Source: DL 25/2017 [decreto] art. 113 n.º 1 (vigor 1900-01-01). AMA must issue its opinion within 20 days of the
request (days elapsed as input). -/
def parecerNoPrazo113 (diasDecorridos : Nat) : Bool := decide (diasDecorridos ≤ 20)

/-- Source: DL 25/2017 [decreto] art. 113 n.º 4 (vigor 1900-01-01). Concluding, renewing or ending a covered lease
without prior communication to DGTF (n.º 2) and a prior favourable AMA opinion (n.º 1) is null and makes the authors
liable. -/
def atoNulo113 (abrangido comunicacaoDGTF parecerAMAFavoravel : Bool) : Bool :=
  abrangido && !(comunicacaoDGTF && parecerAMAFavoravel)

/-- No tacit approval: a covered act without an AMA opinion is null even if AMA missed its 20 days. -/
theorem semParecer_nulo (c : Bool) : atoNulo113 true c false = true := by cases c <;> rfl

/-! ## Art. 120 — recruitment control in 2017 -/

/-- Requirements of n.º 1 a)-e). -/
structure Requisitos120 where
  interessePublico : Bool        -- a)
  impossibilidadeMobilidade : Bool  -- b)
  cabimento : Bool               -- c)
  deveresInformacao : Bool       -- d) Lei 57/2011
  parecerTutela : Bool           -- e) favourable opinion of the sector member

def Requisitos120.todos (r : Requisitos120) : Bool :=
  r.interessePublico && r.impossibilidadeMobilidade && r.cabimento && r.deveresInformacao && r.parecerTutela

/-- Source: DL 25/2017 [decreto] art. 120 n.º 1 (vigor 1900-01-01). In 2017, the finance and Public Administration
members may authorize competitions for candidates without a prior indefinite public bond, in exceptional reasoned
situations, fixing a maximum number, if a)-e) all hold; n.º 10 excludes the local subsector. -/
def autorizavel120 (ano : Nat) (subsetorLocal excecionalFundamentado maximoFixado : Bool)
    (r : Requisitos120) : Bool :=
  !subsetorLocal && ano == 2017 && excecionalFundamentado && maximoFixado && r.todos

/-- Source: DL 25/2017 [decreto] art. 120 n.º 2 (vigor 1900-01-01). Direct and indirect State administration services
may open such competitions only with the n.º 1 authorization and requirements; n.º 8: otherwise the hiring is null. -/
def contratacaoNula120 (subsetorLocal autorizado requisitos : Bool) : Bool :=
  !subsetorLocal && !(autorizado && requisitos)

/-- Source: DL 25/2017 [decreto] art. 120 n.º 4 (vigor 1900-01-01). Six months after the triggering
date without a homologated final list, the service must, after the selection-methods phase, ask
leave to continue (n.º 9: also for competitions under way at entry into force). The trigger date is
an argument; it is that of the n.º 1 authorization (see Findings). -/
def precisaNovaAutorizacao120 (gatilho hoje : Date) (listaHomologada : Bool) : Bool :=
  !listaHomologada && decide (onOrBefore (addMonths gatilho 6) hoje)

/-- Finding (wrong reference only): on the same facts, the parecer that n.º 3 describes, which comes
first, and the n.º 1 authorization give different outcomes. That the six months run from the parecer
is not claimed. -/
theorem prazo120_leituras_diferem :
    let parecer : Date := ⟨2017, 4, 3⟩
    let autorizacao : Date := ⟨2017, 6, 1⟩
    let hoje : Date := ⟨2017, 10, 10⟩
    precisaNovaAutorizacao120 parecer hoje false = true ∧
    precisaNovaAutorizacao120 autorizacao hoje false = false := by decide

/-- Source: DL 25/2017 [decreto] art. 120 n.º 5 (vigor 1900-01-01). In 2017 competitions for the 3rd class of
conservador, current adjuntos de conservador have preference over other workers until integrated. -/
def preferenciaAdjunto120 (ano : Nat) (adjuntoNaoIntegrado concurso3aClasse : Bool) : Bool :=
  ano == 2017 && adjuntoNaoIntegrado && concurso3aClasse

/-- Source: DL 25/2017 [decreto] art. 120 n.º 6 (vigor 1900-01-01). Public R&D institutions may hire fixed-term
researchers without the finance/AP opinion if needed for programmes and paid exclusively from FCT transfers, own
programme revenue or EU-funded programmes. -/
def investigadorSemParecer120 (necessario : Bool) (fct proprias europeus outras : Cents) : Bool :=
  necessario && decide (outras = 0) && decide (0 < fct + proprias + europeus)

/-- Source: DL 25/2017 [decreto] art. 120 n.º 7 (vigor 1900-01-01). Camões may open fixed-term competitions in its
cooperation projects without the finance/AP opinion, if needed, within the project term, and with n.º 1 a)-e). -/
def camoesSemParecer120 (necessario dentroPrazoProjeto : Bool) (r : Requisitos120) : Bool :=
  necessario && dentroPrazoProjeto && r.todos

/-! ## Art. 124 — operating costs of public companies -/

/-- Accounting figures (corrected as the article requires), in cents. -/
structure Contas where
  volume15 : Cents
  volume16 : Cents
  volume17 : Cents
  volume17Previsto : Cents
  gastosOp16 : Cents
  gastosOp17 : Cents
  ebitda16 : Cents
  ebitda17 : Cents
  pessoal16 : Cents
  pessoal17 : Cents
  deslocacoes16 : Cents
  deslocacoes17 : Cents

/-- Source: DL 25/2017 [decreto] art. 124 n.º 1 (vigor 2017-06-06). The weight of operating costs in turnover must
fall relative to 2016-12-31: `g17/v17 < g16/v16`, cross-multiplied (positive turnover). -/
def reduzPeso124 (c : Contas) : Bool :=
  decide (c.gastosOp17 * c.volume16 < c.gastosOp16 * c.volume17)

/-- Source: DL 25/2017 [decreto] art. 124 n.º 8 (vigor 2017-06-06). Transport companies may let operating costs grow
up to 2 p.p. above turnover growth: `(g17-g16)/g16 ≤ (v17-v16)/v16 + 2 %`, cross-multiplied. -/
def limiteTransporte124 (c : Contas) : Bool :=
  decide (100 * ((c.gastosOp17 - c.gastosOp16) * c.volume16) ≤
          100 * ((c.volume17 - c.volume16) * c.gastosOp16) + 2 * (c.gastosOp16 * c.volume16))

/-- Source: DL 25/2017 [decreto] art. 124 n.º 8 (vigor 2017-06-06). Conditions for the transport relaxation:
sector despacho, reasoned, turnover grew 2015→2016, growth forecast for 2017, within the available budget. -/
def podeUsarN8 (transportePassageiros despachoSetor fundamentado noOrcamento : Bool) (c : Contas) : Bool :=
  transportePassageiros && despachoSetor && fundamentado && noOrcamento &&
    decide (c.volume16 > c.volume15) && decide (c.volume17Previsto > c.volume16)

/-- Source: DL 25/2017 [decreto] art. 124 n.º 3 (vigor 2017-06-06). Companies with EBITDA ≤ 0 in 2016 must also
increase their EBITDA. -/
def cumpreEbitda124 (c : Contas) : Bool := decide (c.ebitda16 > 0) || decide (c.ebitda17 > c.ebitda16)

/-- Source: DL 25/2017 [decreto] art. 124 n.º 5 (vigor 2017-06-06). Cases in which the finance minister, after a
favourable sector despacho, may except n.º 4 a) and/or b). -/
structure CasoN5 where
  reestruturacao : Bool       -- a) restructuring, merger or demerger
  aumentoAtividade : Bool     -- b) activity growth or internationalization
  aumentoOrcamentado : Bool   -- b) the cost increase is in the budget

/-- Source: DL 25/2017 [decreto] art. 124 n.º 5 (vigor 2017-06-06). Whether some n.º 5 case is open; c) requires
positive 2016 EBITDA, turnover growth 2015→2016 and forecast growth for 2017. -/
def casoN5 (k : CasoN5) (c : Contas) : Bool :=
  k.reestruturacao || (k.aumentoAtividade && k.aumentoOrcamentado) ||
    (decide (c.ebitda16 > 0) && decide (c.volume16 > c.volume15) && decide (c.volume17Previsto > c.volume16))

/-- Source: DL 25/2017 [decreto] art. 124 n.º 6 (vigor 2017-06-06). For n.º 4 a) the exception is available only in a
n.º 5 case and, for restructuring as the only ground, only if the process raises the headcount of the companies
involved. -/
def excecaoPessoalPossivel (k : CasoN5) (c : Contas) (aumentoTrabalhadoresReestruturacao : Bool) : Bool :=
  (k.reestruturacao && aumentoTrabalhadoresReestruturacao) || (k.aumentoAtividade && k.aumentoOrcamentado) ||
    (decide (c.ebitda16 > 0) && decide (c.volume16 > c.volume15) && decide (c.volume17Previsto > c.volume16))

/-- Decisions taken under n.º 2, n.º 5 and n.º 8. -/
structure Decisoes124 where
  dispensaN2 : Bool           -- n.º 2 dispensation with an alternative indicator
  usaN8 : Bool                -- n.º 8 conditions met (see `podeUsarN8`)
  excecaoPessoal : Bool       -- n.º 5 exception granted for n.º 4 a)
  excecaoDeslocacoes : Bool   -- n.º 5 exception granted for n.º 4 b)

/-- Source: DL 25/2017 [decreto] art. 124 n.º 4 (vigor 2017-06-06). Personnel costs (a) and communications, travel,
lodging and fleet costs (b) must not exceed 2016, unless excepted under n.º 5/6. -/
def cumpreN4 (k : CasoN5) (c : Contas) (aumentoTrab : Bool) (d : Decisoes124) : Bool :=
  (decide (c.pessoal17 ≤ c.pessoal16) || (d.excecaoPessoal && excecaoPessoalPossivel k c aumentoTrab)) &&
  (decide (c.deslocacoes17 ≤ c.deslocacoes16) || (d.excecaoDeslocacoes && casoN5 k c))

/-- Source: DL 25/2017 [decreto] art. 124 n.º 1 (vigor 2017-06-06). Overall compliance: n.º 1 (or n.º 2 dispensation,
or the n.º 8 bound), n.º 3 and n.º 4; SNS EPEs (n.º 7) follow ACSS rules instead of n.º 1 and n.º 4. -/
def cumpre124 (sns : Bool) (k : CasoN5) (c : Contas) (aumentoTrab : Bool) (d : Decisoes124) : Bool :=
  cumpreEbitda124 c &&
    (sns || ((reduzPeso124 c || d.dispensaN2 || (d.usaN8 && limiteTransporte124 c)) && cumpreN4 k c aumentoTrab d))

/-- Source: DL 25/2017 [decreto] art. 124 n.º 9 (vigor 2017-06-06). Metro de Lisboa may move up to 30 workers of other
categories to driver (maquinista), with sector authorization, justified and indispensable. -/
def integracaoMaquinistas124 (autorizacao justificado : Bool) (n : Nat) : Bool :=
  autorizacao && justificado && decide (n ≤ 30)

/-- With positive 2016 figures, meeting n.º 1 implies meeting the n.º 8 bound: n.º 8 only relaxes. -/
theorem n1_implica_n8 (c : Contas) (hg : 0 < c.gastosOp16) (hv : 0 < c.volume16)
    (h : reduzPeso124 c = true) : limiteTransporte124 c = true := by
  simp only [reduzPeso124, limiteTransporte124, decide_eq_true_eq] at *
  rw [Int.sub_mul, Int.sub_mul]
  have hp : 0 < c.gastosOp16 * c.volume16 := Int.mul_pos hg hv
  rw [Int.mul_comm c.volume17 c.gastosOp16, Int.mul_comm c.volume16 c.gastosOp16]
  generalize c.gastosOp17 * c.volume16 = a at *
  generalize c.gastosOp16 * c.volume17 = b at *
  generalize c.gastosOp16 * c.volume16 = p at *
  simp only [Cents] at *
  omega

/-- N.º 8 is strictly wider: costs growing 1 p.p. faster than turnover meet n.º 8 but not n.º 1. -/
theorem n8_mais_largo :
    let c : Contas := ⟨100, 100, 110, 110, 100, 111, 1, 1, 0, 0, 0, 0⟩
    limiteTransporte124 c = true ∧ reduzPeso124 c = false := by decide

/-- Art. 123 n.º 5 / art. 124: outside every n.º 5 case, a personnel-cost increase breaches n.º 4 a) whatever
exception is requested. -/
theorem aumentoGastos_sem_caso_n5_viola (k : CasoN5) (c : Contas) (aumentoTrab : Bool) (d : Decisoes124)
    (hk : casoN5 k c = false) (hp : c.pessoal16 < c.pessoal17) : cumpreN4 k c aumentoTrab d = false := by
  have hx : excecaoPessoalPossivel k c aumentoTrab = false := by
    revert hk; unfold casoN5 excecaoPessoalPossivel
    cases k.reestruturacao <;> cases aumentoTrab <;> simp
  have : decide (c.pessoal17 ≤ c.pessoal16) = false := by simp; omega
  simp [cumpreN4, hx, this]

/-! ## Art. 123 — hiring by public-law persons and SEE companies -/

/-- Requirements of n.º 1 a)-d) plus the public-interest ground. -/
structure Requisitos123 where
  interessePublico : Bool
  imprescindivel : Bool       -- a)
  semRequalificacao : Bool    -- b) no staff in requalification / mobility available
  encargosOrcamentados : Bool -- c)
  deveresInformacao : Bool    -- d)

/-- A recruitment request. -/
structure Recrutamento123 where
  entidadeLei73Art2 : Bool    -- n.º 8: other entities of Lei 73/2013 art. 2 (not the local business sector)
  curtaDuracaoLei4_2008 : Bool  -- n.º 9: up to six months incl. renewals, under Lei 4/2008
  autorizacaoSetor : Bool     -- n.º 1 (n.º 9: the entity's board instead)
  aumentaEfetivo : Bool       -- headcount above 2016-12-31
  aumentaGastosPessoal : Bool -- n.º 5
  despachoSetorFavoravel : Bool  -- n.º 4
  autorizacaoFinancas : Bool  -- n.º 4
  pedidoDispensa124 : Bool    -- n.º 5

/-- Source: DL 25/2017 [decreto] art. 123 n.º 6 (vigor 1900-01-01). A hiring is valid only if n.º 1 (b) waived for
short contracts by n.º 9), n.º 4 (waived by n.º 9) and n.º 5 hold; otherwise it is null. N.º 8 leaves the other
Lei 73/2013 entities outside. -/
def contratacaoValida123 (r : Requisitos123) (p : Recrutamento123) : Bool :=
  p.entidadeLei73Art2 ||
    (p.autorizacaoSetor && r.interessePublico && r.imprescindivel &&
      (p.curtaDuracaoLei4_2008 || r.semRequalificacao) && r.encargosOrcamentados && r.deveresInformacao &&
      (p.curtaDuracaoLei4_2008 || !p.aumentaEfetivo ||
        (p.despachoSetorFavoravel && p.autorizacaoFinancas &&
          (!p.aumentaGastosPessoal || p.pedidoDispensa124))))

/-- Source: DL 25/2017 [decreto] art. 123 n.º 2 (vigor 1900-01-01). SEE companies submit the supporting evidence in
SIRIEF (or to DGTF) within 10 days after the authorization. -/
def submissaoATempo123 (autorizacao submissao : Date) : Bool :=
  decide (submissao.toDays ≤ autorizacao.toDays + 10)

/-- Source: DL 25/2017 [decreto] art. 123 n.º 4 (vigor 1900-01-01). Headcount increase relative to 2016-12-31. -/
def aumentoEfetivo123 (trab20161231 trabDepois : Nat) : Bool := decide (trabDepois > trab20161231)

/-- Short Lei 4/2008 contracts escape n.º 4 even when they raise the headcount. -/
theorem curtaDuracao_dispensa_financas (r : Requisitos123) (p : Recrutamento123)
    (h1 : p.autorizacaoSetor = true) (hr : r.interessePublico && r.imprescindivel && r.encargosOrcamentados &&
      r.deveresInformacao = true) (hc : p.curtaDuracaoLei4_2008 = true) :
    contratacaoValida123 r p = true := by
  revert hr; simp only [contratacaoValida123, h1, hc]
  cases r.interessePublico <;> cases r.imprescindivel <;> cases r.encargosOrcamentados <;>
    cases r.deveresInformacao <;> simp

/-! ## Art. 132 — interpretive rules -/

/-- Source: DL 25/2017 [decreto] art. 132 n.º 1 (vigor 1900-01-01). In centralized procurement, the DL 197/99
arts. 17 and 22 thresholds are applied to each entity's own share of the expenditure, not to the total. -/
def excedeLimite132 (limite quotaEntidade : Cents) : Bool := decide (quotaEntidade > limite)

/-- Source: DL 25/2017 [decreto] art. 132 n.º 2 (vigor 1900-01-01). Support awarded by mere objective verification of
legal requirements falls under the Lei 64/2013 art. 2 n.º 4 b) regime. -/
def abrangidoLei64_132 (apoio verificacaoObjetiva : Bool) : Bool := apoio && verificacaoObjetiva

/-- Source: DL 25/2017 [decreto] art. 132 n.º 3 (vigor 1900-01-01). In 2017 ANAC may fund safety costs of the
aerodromes on the Bragança–Portimão PSO route, by board decision. -/
def despesaANAC132 (ano : Nat) (aerodromoRotaBragancaPortimao deliberacaoCA : Bool) : Bool :=
  ano == 2017 && aerodromoRotaBragancaPortimao && deliberacaoCA

/-- Source: DL 25/2017 [decreto] art. 132 n.º 5 (vigor 1900-01-01). Cap on the fiscal único's monthly pay: 20 % of
the Rector's / President's base monthly pay; n.º 6: institutions with 3 or more autonomous organic units may add 7 %
per unit beyond the Serviços Centrais and Serviços de Ação Social. Result in 10⁻⁵ cent (`Cents × Rate`). -/
def tetoFiscalUnico (vencimentoReitor : Cents) (unidadesAutonomas unidadesAlemSCSAS : Nat) : Int :=
  let taxa : Rate := if unidadesAutonomas ≥ 3 then 20000 + 7000 * unidadesAlemSCSAS else 20000
  scaled vencimentoReitor taxa

/-- Source: DL 25/2017 [decreto] art. 132 n.º 6 (vigor 1900-01-01). The fiscal único's monthly pay respects the cap. -/
def remuneracaoAdmissivel132 (remuneracao vencimentoReitor : Cents) (n extra : Nat) : Bool :=
  decide (remuneracao * 100000 ≤ tetoFiscalUnico vencimentoReitor n extra)

/-- The n.º 6 cap never falls below the n.º 5 cap, and grows with each extra unit. -/
theorem teto_monotono (v : Cents) (hv : 0 ≤ v) (n e : Nat) :
    scaled v 20000 ≤ tetoFiscalUnico v n e ∧ tetoFiscalUnico v n e ≤ tetoFiscalUnico v n (e + 1) := by
  unfold tetoFiscalUnico scaled
  split
  · constructor
    · exact Int.mul_le_mul_of_nonneg_left (by simp only [Rate] at *; omega) hv
    · exact Int.mul_le_mul_of_nonneg_left (by simp only [Rate] at *; omega) hv
  · exact ⟨Int.le_refl _, Int.le_refl _⟩

/-! ## Art. 133 — multi-year commitments -/

/-- Source: DL 25/2017 [decreto] art. 133 n.º 1 (vigor 1900-01-01). Processes for multi-year commitments with 2017
expenditure that need the finance minister's authorization (DL 127/2012 art. 11 n.º 1-2) must reach MF by
15 November 2017. -/
def remessaATempo133 (despesa2017 precisaAutorizacaoMF : Bool) (remessa : Date) : Bool :=
  !(despesa2017 && precisaAutorizacaoMF) || decide (onOrBefore remessa ⟨2017, 11, 15⟩)

/-- Source: DL 25/2017 [decreto] art. 133 n.º 2 (vigor 1900-01-01). Such a process may be stopped when the DGO central
database is not duly updated (a power, not a duty). -/
def podeNaoProsseguir133 (baseDadosAtualizada : Bool) : Bool := !baseDadosAtualizada

end Law.Acts.DL_25_2017.P021
