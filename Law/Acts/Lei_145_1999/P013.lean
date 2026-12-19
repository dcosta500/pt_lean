import Law.Common

/-!
# Lei 145/1999 (Regulamento de Disciplina da GNR): penalties, circumstances, prescription, behaviour classes, procedure

## Articles formalized (source: `Lei 145/1999`, consolidated text in `data/dre.sqlite3`)
* [decreto] art. 4 (correspondence RDM penalties -> RD penalties, with the minimum of n.º 2);
* [anexo] art. 21 (very serious infractions: the four cumulative elements of n.º 1; the 3-year threshold of n.º 2 e));
* art. 25 (licença por mérito: at most 30 days, to be taken within one year, interruption);
* art. 30 / 31 (suspensão 5-120 days, suspensão agravada 121-240 days, one third of pay, promotion bar, transfer caps);
* art. 34 (penalties for retired militares; n.º 5 conversion into loss of two thirds of the pension);
* art. 35 (accessory compulsory transfer: 1-4 years, start of the period, discount of preventive transfer);
* art. 38 (mitigating circumstances: good previous behaviour = 1st/2nd class, short service = 2 years, 10-day report);
* art. 40 (aggravating circumstances: premeditation 24 h, bad behaviour = 4th class, accumulation, recidivism 6 months);
* art. 44 (suspension of execution 1-3 years; which penalties; revocation);
* art. 44-A (annulment after 1 / 3 / 5 years without new punishment; accessory follows the principal);
* art. 46 (prescription of the procedure: 3 years / longer criminal period, 3 months from knowledge, interruption,
  suspension capped at 3 years, absolute limit normal + half);
* art. 47 (prescription of penalties: 5 years / 3 years / 6 months);
* art. 48 (when penalties are executed; 15 days after the DR aviso; deferral for trainees; discount of preventive
  suspension);
* art. 53 (classification factors; reductions by rewards; ordinary classification in January and July);
* art. 54 / 55 / 56 (placement in the 1st, 2nd and 3rd behaviour classes);
* art. 76 (lawyer's custody of the file: 5 days extendable to at most 20; 5 days after notice);
* art. 86 (grounds for the instructor's escusa / suspeição; 5-day decision);
* art. 88 (provisional measures: preventive transfer <= 50 km, preventive suspension <= 90 days + equal extension);
* art. 92 (start of instruction within 5 days, 45 days to finish, extendable);
* art. 97 (5-day arquivamento report; 10-day accusation);
* art. 98 (accusation: content, single accusation for joined cases, 5-day notification, DR aviso).

## Modelling choices and readings
* Short periods are whole days elapsed from the trigger (in time iff `elapsed ≤ period`); multi-year periods are whole
  months (1 year = 12 months). No calendar is applied: the regulation does not say how days are counted.
* Behaviour-class transitions on punishment use arts. 55 b), 56 a)-b) and 57 a)-b) (art. 57 read from the DB for
  completeness, cited on its own definition). Penalties not listed (e.g. repreensão escrita in any class) leave the
  class unchanged. The rules never assign two different classes to one case (`transicao_total`).
* Art. 53 n.º 2 "verificação, não cumulativa": only one reward counts, the most favourable (largest reduction) is
  taken; the alternative (summing) is not modelled.
* Art. 46 n.º 7 "desde o seu início": read as from the date of the infraction (start of the n.º 1 period).
  The criminal prescription period is a parameter (months). Half of the period is rounded down (the 36-month base is
  even).
* Art. 48 n.º 1 and art. 124 n.º 2 (read from the DB): an appeal does not suspend repreensão escrita / agravada, so
  those are executed when the appeal period runs out or on the decision itself; the model gives the earliest day.
* Art. 76 n.º 2 "5 dias, prorrogáveis até ao limite máximo de 20" is read as a total cap of 20 days.
* Art. 86 n.º 1: degree of kinship and the other grounds are inputs; "inimizade grave ou grande intimidade" is a judgment
  input.

## Notes (not findings)
* Decreto art. 4 n.º 1 c) converts one day of faxinas / detenção / proibição de saída into one day of suspensão, but the
  floor of n.º 2 covers only alíneas d), e) and f): 1-4 days of faxinas give a suspensão below the 5-day minimum of
  art. 30 (`faxinas_abaixo_minimo`). The conversion serves classification purposes and the exclusion of c) looks
  deliberate, so this is only noted. Art. 30's limits are those in force since 2014; the decreto dates from 1999.
* Decreto art. 4 has no ceiling: more than 60 days of prisão disciplinar yield more than 120 days of "suspensão"
  (`prisao_acima_maximo`). The RDM limits were not read, so whether this case can arise is not established.
* Decreto art. 4 g) still mentions "reforma compulsiva", which art. 27 n.º 2 (read from the DB) no longer lists among
  the principal penalties (art. 32 is revoked in the DB).
* Art. 31 n.º 2 d) (transfer when the art. 35 conditions hold) and n.º 3 (accessory transfer up to four years) overlap;
  both lead to art. 35. Art. 30 n.º 2 d) caps the transfer at two years, art. 31 n.º 3 at four (art. 35: 1 to 4 years).
* Art. 38 n.º 2 / art. 40 n.º 3: a militar in the 3rd class has neither good nor bad previous behaviour
  (`terceiraClasse_neutra`).
* Art. 47 n.º 1 "a)a)" is a DB artefact.

## Findings
None.

## Left out
Art. 21 n.º 2 a)-d), f)-n) (examples turning on judgment, kept as a single input); art. 38 n.º 1 a), d)-i) and
art. 40 n.º 1 a)-b), e)-g), j)-l) (judgment facts, kept as inputs); art. 53 n.º 5 (publication); art. 88 n.ºs 2-3
(definitions without a decidable condition); art. 98 n.º 1 content beyond a checklist; art. 48 n.º 6.
-/

namespace Law.Acts.Lei_145_1999.P013

open Law

/-! ## Penalties of the RD (art. 27, art. 30, art. 31) -/

/-- Principal penalties of the Regulation (art. 27 n.º 2, read from the DB) with their duration in days where relevant. -/
inductive Pena
  | repreensaoEscrita
  | repreensaoEscritaAgravada
  | suspensao (dias : Nat)
  | suspensaoAgravada (dias : Nat)
  | separacaoServico
  deriving DecidableEq, Repr

/-- Source: Lei 145/1999 [anexo] art. 30 n.º 1 (vigor 2014-09-27). Suspensão lasts between 5 and 120 days. -/
def suspensaoValida (d : Nat) : Bool := 5 ≤ d && d ≤ 120

/-- Source: Lei 145/1999 [anexo] art. 31 n.º 1 (vigor 2014-09-27). Suspensão agravada lasts between 121 and 240 days. -/
def suspensaoAgravadaValida (d : Nat) : Bool := 121 ≤ d && d ≤ 240

/-- Source: Lei 145/1999 [anexo] art. 30 n.º 1 (vigor 2014-09-27). During suspensão (and, art. 31 n.º 1, suspensão
agravada) the militar keeps only one third of the pay earned at the date of execution. -/
def vencimentoMantido (vencimento : Cents) : Cents := vencimento / 3

/-- Source: Lei 145/1999 [anexo] art. 30 n.º 2 (vigor 2014-09-27). Effects of suspensão: loss of equal service time,
of supplements, no promotion during execution, and an optional accessory transfer of up to two years (24 months). -/
structure EfeitosSuspensao where
  perdaTempoServicoDias : Nat
  promocaoVedadaDias : Nat     -- days counted from the start of execution
  transferenciaMaxMeses : Nat

def efeitosSuspensao (d : Nat) : EfeitosSuspensao :=
  { perdaTempoServicoDias := d, promocaoVedadaDias := d, transferenciaMaxMeses := 24 }

/-- Source: Lei 145/1999 [anexo] art. 31 n.º 2 (vigor 2014-09-27). Effects of suspensão agravada: loss of equal service
time, no promotion during execution and the following year (365 days), accessory transfer up to four years (n.º 3). -/
def efeitosSuspensaoAgravada (d : Nat) : EfeitosSuspensao :=
  { perdaTempoServicoDias := d, promocaoVedadaDias := d + 365, transferenciaMaxMeses := 48 }

/-- The two suspension frames are disjoint and adjacent: every day count from 5 to 240 belongs to exactly one. -/
theorem suspensoes_particao (d : Nat) (h1 : 5 ≤ d) (h2 : d ≤ 240) :
    (suspensaoValida d = true ∧ suspensaoAgravadaValida d = false) ∨
    (suspensaoValida d = false ∧ suspensaoAgravadaValida d = true) := by
  unfold suspensaoValida suspensaoAgravadaValida
  by_cases h : d ≤ 120
  · left; simp only [Bool.and_eq_true, decide_eq_true_eq, Bool.and_eq_false_iff, decide_eq_false_iff_not]; omega
  · right; simp only [Bool.and_eq_true, decide_eq_true_eq, Bool.and_eq_false_iff, decide_eq_false_iff_not]; omega

/-! ## Decreto art. 4 — Correspondence with the Regulamento de Disciplina Militar -/

/-- Penalties of the Regulamento de Disciplina Militar named in decreto art. 4 n.º 1. -/
inductive PenaRDM
  | repreensao
  | repreensaoAgravada
  | faxinas (dias : Nat)
  | detencao (dias : Nat)
  | proibicaoSaida (dias : Nat)
  | prisaoDisciplinar (dias : Nat)
  | prisaoDisciplinarAgravada (dias : Nat)
  | inactividade (dias : Nat)
  | reformaCompulsiva
  | separacaoServico
  deriving DecidableEq, Repr

/-- Target of the correspondence (decreto art. 4 n.º 1 g) still names reforma compulsiva). -/
inductive PenaCorrespondente
  | rd (p : Pena)
  | reformaCompulsiva
  deriving DecidableEq, Repr

/-- Source: Lei 145/1999 [decreto] art. 4 n.º 1 (vigor 1900-01-01). Correspondence of penalties; n.º 2: results of
alíneas d), e), f) below the RD minimum (5 days for suspensão, 121 for suspensão agravada) are raised to it. In e),
four days per day go to suspensão or suspensão agravada according to the resulting number of days. -/
def correspondencia : PenaRDM → PenaCorrespondente
  | .repreensao => .rd .repreensaoEscrita
  | .repreensaoAgravada => .rd .repreensaoEscritaAgravada
  | .faxinas n => .rd (.suspensao n)
  | .detencao n => .rd (.suspensao n)
  | .proibicaoSaida n => .rd (.suspensao n)
  | .prisaoDisciplinar n => .rd (.suspensao (max (2 * n) 5))
  | .prisaoDisciplinarAgravada n =>
      if 4 * n ≤ 120 then .rd (.suspensao (max (4 * n) 5)) else .rd (.suspensaoAgravada (4 * n))
  | .inactividade n => .rd (.suspensaoAgravada (max n 121))
  | .reformaCompulsiva => .reformaCompulsiva
  | .separacaoServico => .rd .separacaoServico

/-- Alínea c) has no floor: one day of faxinas gives a one-day suspensão, below the art. 30 minimum. -/
theorem faxinas_abaixo_minimo :
    correspondencia (.faxinas 1) = .rd (.suspensao 1) ∧ suspensaoValida 1 = false := by decide

/-- No ceiling either: 61 days of prisão disciplinar give 122 days of suspensão, above the art. 30 maximum. -/
theorem prisao_acima_maximo :
    correspondencia (.prisaoDisciplinar 61) = .rd (.suspensao 122) ∧ suspensaoValida 122 = false := by decide

/-- For alínea e) the split respects both minimums: up to 30 days of prisão agravada give a valid suspensão, from 31
to 60 days a valid suspensão agravada. -/
theorem prisaoAgravada_valida (n : Nat) (h1 : 1 ≤ n) (h2 : n ≤ 60) :
    (∃ d, correspondencia (.prisaoDisciplinarAgravada n) = .rd (.suspensao d) ∧ suspensaoValida d = true) ∨
    (∃ d, correspondencia (.prisaoDisciplinarAgravada n) = .rd (.suspensaoAgravada d) ∧
      suspensaoAgravadaValida d = true) := by
  unfold correspondencia
  by_cases h : 4 * n ≤ 120
  · left; refine ⟨max (4 * n) 5, by simp [h], ?_⟩
    simp only [suspensaoValida, Bool.and_eq_true, decide_eq_true_eq]; omega
  · right; refine ⟨4 * n, by simp [h], ?_⟩
    simp only [suspensaoAgravadaValida, Bool.and_eq_true, decide_eq_true_eq]; omega

/-! ## Art. 21 — Very serious infractions -/

/-- Elements of art. 21 n.º 1 (judgment inputs). -/
structure FactosInfracao where
  violaDeveres : Bool
  dolo : Bool
  danosAvultados : Bool              -- "avultados danos ou prejuízos para o serviço ou para terceiros"
  prestigioGravementeAtingido : Bool -- "ponham gravemente em causa o prestígio e o bom nome da instituição"

/-- Source: Lei 145/1999 [anexo] art. 21 n.º 1 (vigor 2014-09-27). A very serious infraction requires all four
elements together (breach of duty, intent, heavy damage, grave harm to the institution's standing). -/
def muitoGrave (f : FactosInfracao) : Bool :=
  f.violaDeveres && f.dolo && f.danosAvultados && f.prestigioGravementeAtingido

/-- Source: Lei 145/1999 [anexo] art. 21 n.º 2 e) (vigor 2014-09-27). Example of conduct capable of making the
functional relationship untenable: an intentional crime punishable with imprisonment above three years (36 months)
that shows the militar unfit for the function. -/
def crimeInviabilizante (doloso : Bool) (penaMaximaMeses : Nat) (revelaIndignidade : Bool) : Bool :=
  doloso && penaMaximaMeses > 36 && revelaIndignidade

/-- Without intent there is no very serious infraction, whatever the damage. -/
theorem muitoGrave_exige_dolo (f : FactosInfracao) (h : f.dolo = false) : muitoGrave f = false := by
  simp [muitoGrave, h]

/-! ## Art. 25 — Licença por mérito -/

/-- Source: Lei 145/1999 [anexo] art. 25 n.º 2 (vigor 1900-01-01). At most 30 days, without loss of pay; to be taken
(continuously or in parts) within one year (12 months) of the granting order. -/
def licencaMeritoValida (dias : Nat) : Bool := dias ≤ 30

def gozoLicencaTempestivo (mesesDesdeDespacho : Nat) : Bool := mesesDesdeDespacho < 12

/-- Source: Lei 145/1999 [anexo] art. 25 n.º 3 (vigor 1900-01-01). Interruption only by the granting entity and on
grounds of imperative service need. -/
def interrupcaoLicencaValida (pelaEntidadeConcedente imperiosaNecessidade : Bool) : Bool :=
  pelaEntidadeConcedente && imperiosaNecessidade

/-! ## Art. 34 — Retired militares -/

/-- Situations in which a retired militar may be punished (art. 34). -/
inductive SituacaoReformado
  | violaAprumoUniformizado              -- n.º 2
  | crimeDolosoGraveContraInstituicao    -- n.º 3
  | factosAnterioresReforma (p : Pena)   -- n.º 4
  deriving DecidableEq, Repr

/-- What a retired militar actually suffers. -/
inductive SancaoReformado
  | repreensoes                                -- repreensão escrita or repreensão escrita agravada
  | separacao
  | perdaDoisTercosPensao (dias : Nat)         -- for the period of the suspension
  | perdaDoisTercosPensaoMeses (meses : Nat)
  | igual (p : Pena)
  deriving DecidableEq, Repr

/-- Source: Lei 145/1999 [anexo] art. 34 n.º 5 (vigor 2014-09-27). n.º 2: breach of aprumo in uniform -> repreensões;
n.º 3: serious intentional crime -> separação; n.ºs 4-5: for facts before retirement, suspensão / suspensão agravada
become loss of two thirds of the pension for the same period (a), separação becomes that loss for four years (b);
other penalties apply as such. -/
def sancaoReformado : SituacaoReformado → SancaoReformado
  | .violaAprumoUniformizado => .repreensoes
  | .crimeDolosoGraveContraInstituicao => .separacao
  | .factosAnterioresReforma (.suspensao d) => .perdaDoisTercosPensao d
  | .factosAnterioresReforma (.suspensaoAgravada d) => .perdaDoisTercosPensao d
  | .factosAnterioresReforma .separacaoServico => .perdaDoisTercosPensaoMeses 48
  | .factosAnterioresReforma p => .igual p

/-- Source: Lei 145/1999 [anexo] art. 34 n.º 5 a) (vigor 2014-09-27). Pension kept while the loss lasts: one third. -/
def pensaoMantida (pensao : Cents) : Cents := pensao - (2 * pensao) / 3

/-! ## Art. 35 — Compulsory transfer -/

/-- Source: Lei 145/1999 [anexo] art. 35 n.º 1 (vigor 2014-09-27). Accessory transfer lasts one to four years
(12-48 months), within the cap of the principal penalty (art. 30 n.º 2 d): 24 months; art. 31 n.º 3: 48 months). -/
def transferenciaValida (meses capPrincipal : Nat) : Bool := 12 ≤ meses && meses ≤ 48 && meses ≤ capPrincipal

/-- Source: Lei 145/1999 [anexo] art. 35 n.º 2 (vigor 2014-09-27). The period starts at the end of the principal
penalty (n.º 3: at publication when its execution is suspended); the time of preventive transfer is discounted.
Returns (start day, months still to serve). -/
def inicioTransferencia (fimPenaPrincipal publicacao : Nat) (execucaoSuspensa : Bool) : Nat :=
  if execucaoSuspensa then publicacao else fimPenaPrincipal

def mesesTransferenciaACumprir (meses mesesTransferenciaPreventiva : Nat) : Nat :=
  meses - mesesTransferenciaPreventiva

/-- After a suspensão the transfer is between one and two years. -/
theorem transferencia_apos_suspensao (m : Nat) (h : transferenciaValida m (efeitosSuspensao 0).transferenciaMaxMeses = true) :
    12 ≤ m ∧ m ≤ 24 := by
  simp only [transferenciaValida, efeitosSuspensao, Bool.and_eq_true, decide_eq_true_eq] at h; omega

/-! ## Behaviour classes (art. 38 n.º 2, art. 40 n.º 3, arts. 54-57) -/

/-- The four behaviour classes (art. 52, read from the DB). -/
inductive Classe | primeira | segunda | terceira | quarta deriving DecidableEq, Repr

/-- Source: Lei 145/1999 [anexo] art. 38 n.º 2 (vigor 2014-09-27). Good previous behaviour: 1st or 2nd class. -/
def bomComportamento : Classe → Bool
  | .primeira | .segunda => true
  | _ => false

/-- Source: Lei 145/1999 [anexo] art. 40 n.º 3 (vigor 1900-01-01). Bad behaviour: 4th class. -/
def mauComportamento (c : Classe) : Bool := c == .quarta

theorem terceiraClasse_neutra : bomComportamento .terceira = false ∧ mauComportamento .terceira = false := by decide

/-- Source: Lei 145/1999 [anexo] art. 57 (vigor 2014-09-27). 4th class: suspensão while in the 3rd class (a), or
suspensão agravada in any earlier class (b). Used to complete the transition function. -/
def desceQuarta (c : Classe) (p : Pena) : Bool :=
  match c, p with
  | .terceira, .suspensao _ => true
  | .quarta, _ => false
  | _, .suspensaoAgravada _ => true
  | _, _ => false

/-- Source: Lei 145/1999 [anexo] art. 56 (vigor 2014-09-27). 3rd class on punishment: from the 1st class with
suspensão above 30 days (a); from the 2nd class with any suspensão (b). -/
def desceTerceira (c : Classe) (p : Pena) : Bool :=
  match c, p with
  | .primeira, .suspensao d => d > 30
  | .segunda, .suspensao _ => true
  | _, _ => false

/-- Source: Lei 145/1999 [anexo] art. 55 b) (vigor 2014-09-27). 2nd class on punishment: from the 1st class with
repreensão escrita agravada or suspensão of at most 30 days. -/
def desceSegunda (c : Classe) (p : Pena) : Bool :=
  match c, p with
  | .primeira, .repreensaoEscritaAgravada => true
  | .primeira, .suspensao d => d ≤ 30
  | _, _ => false

/-- Class after a punishment (separação ends the relationship; its class is irrelevant and left unchanged). -/
def classeAposPunicao (c : Classe) (p : Pena) : Classe :=
  if desceQuarta c p then .quarta
  else if desceTerceira c p then .terceira
  else if desceSegunda c p then .segunda
  else c

/-- The three punishment rules never overlap: at most one of them applies to any case. -/
theorem transicao_total (c : Classe) (p : Pena) :
    ¬ (desceQuarta c p = true ∧ desceTerceira c p = true) ∧
    ¬ (desceQuarta c p = true ∧ desceSegunda c p = true) ∧
    ¬ (desceTerceira c p = true ∧ desceSegunda c p = true) := by
  cases c <;> cases p <;> simp [desceQuarta, desceTerceira, desceSegunda] <;> omega

/-- A punishment never improves the class. -/
def ordem : Classe → Nat
  | .primeira => 1 | .segunda => 2 | .terceira => 3 | .quarta => 4

theorem punicao_nao_melhora (c : Classe) (p : Pena) : ordem c ≤ ordem (classeAposPunicao c p) := by
  cases c <;> cases p <;> simp [classeAposPunicao, desceQuarta, desceTerceira, desceSegunda, ordem] <;> split <;> simp

/-- Source: Lei 145/1999 [anexo] art. 54 (vigor 2014-09-27). Rise to the 1st class: 3 years (36 months) after joining
without punishment or strictly-military crime (a); 3 years after the annulment (or end of suspended execution) of the
penalty that lowered him to the 2nd class (b); 3 years after placement in the 2nd class coming from the 3rd (c). -/
inductive ViaPrimeira
  | ingressoSemPunicoes (mesesDesdeIngresso : Nat) (semPunicoes semCrimeMilitar : Bool)
  | anulacaoPenaQueBaixouASegunda (mesesDesdeAnulacao : Nat)
  | segundaVindaDaTerceira (mesesNaSegunda : Nat)

def sobePrimeira : ViaPrimeira → Bool
  | .ingressoSemPunicoes m s c => m ≥ 36 && s && c
  | .anulacaoPenaQueBaixouASegunda m => m ≥ 36
  | .segundaVindaDaTerceira m => m ≥ 36

/-- Source: Lei 145/1999 [anexo] art. 55 a) (vigor 2014-09-27). Rise to the 2nd class: on joining (a); 2 years after
annulment / end of suspended execution of the penalty that lowered him to the 3rd class (c); 3 years for the 4th (d). -/
def mesesParaSegunda : Classe → Option Nat
  | .terceira => some 24
  | .quarta => some 36
  | _ => none

def classeIngresso : Classe := .segunda

/-- Source: Lei 145/1999 [anexo] art. 56 c) (vigor 2014-09-27). From the 4th to the 3rd class after one year
(12 months) in the 4th class without punishment. -/
def sobeTerceira (mesesNaQuarta : Nat) (punidoNoPeriodo : Bool) : Bool :=
  mesesNaQuarta ≥ 12 && !punidoNoPeriodo

/-! ## Art. 38 — Mitigating circumstances -/

/-- Source: Lei 145/1999 [anexo] art. 38 n.º 3 (vigor 2014-09-27). Short service: the first two years (24 months)
after joining the Guarda (n.º 1 c)). -/
def poucoTempoServico (mesesDesdeIngresso : Nat) : Bool := mesesDesdeIngresso ≤ 24

/-- Source: Lei 145/1999 [anexo] art. 38 n.º 4 (vigor 2014-09-27). The superior's service report (n.º 1 i)) is
requested before the end of the instruction and due within 10 days. -/
def prazoInformacaoServico : Nat := 10

/-- Judgment-type mitigating facts of art. 38 n.º 1 (a, d-i). -/
structure OutrasAtenuantes where
  (servicosRelevantes desafronta confissao reparacao provocacao louvor boaInformacao : Bool)

/-- Source: Lei 145/1999 [anexo] art. 38 n.º 1 (vigor 2014-09-27). Some mitigating circumstance exists (the list is
open, "nomeadamente": `outra` covers unlisted ones). -/
def haAtenuante (c : Classe) (mesesServico : Nat) (o : OutrasAtenuantes) (outra : Bool) : Bool :=
  bomComportamento c || poucoTempoServico mesesServico || o.servicosRelevantes || o.desafronta || o.confissao ||
    o.reparacao || o.provocacao || o.louvor || o.boaInformacao || outra

/-! ## Art. 40 — Aggravating circumstances -/

/-- Source: Lei 145/1999 [anexo] art. 40 n.º 2 (vigor 1900-01-01). Premeditation: intent formed at least 24 hours
before the infraction. -/
def premeditacao (horasAntes : Nat) : Bool := horasAntes ≥ 24

/-- Source: Lei 145/1999 [anexo] art. 40 n.º 4 (vigor 1900-01-01). Accumulation: two or more infractions on the same
occasion, or a new one before the previous was punished. -/
def acumulacao (mesmaOcasiao anteriorAindaNaoPunida : Bool) : Bool := mesmaOcasiao || anteriorAindaNaoPunida

/-- Source: Lei 145/1999 [anexo] art. 40 n.º 5 (vigor 1900-01-01). Recidivism: new infraction committed before six
months have elapsed since the day the penalty for a previous infraction was fully served. -/
def reincidencia (mesesDesdeFimPena : Nat) (penaAnteriorCumprida : Bool) : Bool :=
  penaAnteriorCumprida && mesesDesdeFimPena < 6

/-- Judgment-type aggravating facts of art. 40 n.º 1 (a, b, e, f, g, j, l). -/
structure OutrasAgravantes where
  (ordemPublica missaoEstrangeiro emServico conluio persistencia vontadePrejudicar duranteCumprimento : Bool)

/-- Source: Lei 145/1999 [anexo] art. 40 n.º 1 (vigor 1900-01-01). Closed list of aggravating circumstances. -/
def haAgravante (horasAntes : Nat) (c : Classe) (mesmaOcasiao anteriorNaoPunida : Bool) (mesesDesdeFimPena : Nat)
    (penaAnteriorCumprida : Bool) (o : OutrasAgravantes) : Bool :=
  premeditacao horasAntes || mauComportamento c || acumulacao mesmaOcasiao anteriorNaoPunida ||
    reincidencia mesesDesdeFimPena penaAnteriorCumprida || o.ordemPublica || o.missaoEstrangeiro || o.emServico ||
    o.conluio || o.persistencia || o.vontadePrejudicar || o.duranteCumprimento

/-! ## Art. 44 / 44-A — Suspension of execution and annulment -/

/-- Penalty or accessory whose execution may be suspended. -/
inductive Sancao | principal (p : Pena) | transferenciaCompulsiva deriving DecidableEq, Repr

/-- Source: Lei 145/1999 [anexo] art. 44 n.º 1 (vigor 2014-09-27). Execution may be suspended for penalties equal to or
lighter than suspensão agravada, and for compulsory transfer, for one to three years (12-36 months). -/
def suspensivel : Sancao → Bool
  | .principal .separacaoServico => false
  | _ => true

def suspensaoExecucaoValida (s : Sancao) (meses : Nat) : Bool :=
  suspensivel s && 12 ≤ meses && meses ≤ 36

/-- Source: Lei 145/1999 [anexo] art. 44 n.º 2 (vigor 2014-09-27). Revoked if the militar is punished again in
disciplinary proceedings during the period; the suspended penalties must then be served. -/
def suspensaoRevogada (novamentePunidoNoPeriodo : Bool) : Bool := novamentePunidoNoPeriodo

/-- Source: Lei 145/1999 [anexo] art. 53 n.º 2 (vigor 2014-09-27). Rewards shorten the time for annulment or for rising
in class: referência elogiosa 6 months, licença por mérito above 10 days 1 year, louvor (not for blood donation) 1 year;
not cumulative (the largest single reduction is taken). -/
inductive Recompensa
  | referenciaElogiosa
  | licencaMerito (dias : Nat)
  | louvor (porDoacaoSangue : Bool)
  deriving DecidableEq, Repr

def reducaoMeses : Recompensa → Nat
  | .referenciaElogiosa => 6
  | .licencaMerito d => if d > 10 then 12 else 0
  | .louvor dador => if dador then 0 else 12

def reducaoTotal (rs : List Recompensa) : Nat := rs.foldl (fun acc r => max acc (reducaoMeses r)) 0

/-- Source: Lei 145/1999 [anexo] art. 44-A n.º 1 (vigor 2014-09-27). Months after notification of the final decision
for annulment without new disciplinary or criminal punishment: repreensões 1 year, suspensão 3, suspensão agravada 5.
Separação is not annulled. -/
def mesesAnulacao : Pena → Option Nat
  | .repreensaoEscrita | .repreensaoEscritaAgravada => some 12
  | .suspensao _ => some 36
  | .suspensaoAgravada _ => some 60
  | .separacaoServico => none

/-- Source: Lei 145/1999 [anexo] art. 44-A n.º 1 (vigor 2014-09-27). The penalty is annulled (effects already produced
remain) once the period, shortened by rewards (art. 53 n.º 2), has run without new punishment; n.º 2: the accessory
penalty is annulled together with its principal penalty. -/
def anulada (p : Pena) (mesesDesdeNotificacao : Nat) (novamentePunido : Bool) (rs : List Recompensa) : Bool :=
  match mesesAnulacao p with
  | some m => !novamentePunido && mesesDesdeNotificacao + reducaoTotal rs ≥ m
  | none => false

def acessoriaAnulada (principal : Pena) (meses : Nat) (novamentePunido : Bool) (rs : List Recompensa) : Bool :=
  anulada principal meses novamentePunido rs

theorem reducaoTotal_le (rs : List Recompensa) : reducaoTotal rs ≤ 12 := by
  unfold reducaoTotal
  suffices h : ∀ a, a ≤ 12 → rs.foldl (fun acc r => max acc (reducaoMeses r)) a ≤ 12 from h 0 (by omega)
  induction rs with
  | nil => intro a h; simpa using h
  | cons r rs ih =>
    intro a ha
    apply ih
    have : reducaoMeses r ≤ 12 := by cases r <;> simp [reducaoMeses] <;> split <;> omega
    show max a (reducaoMeses r) ≤ 12
    omega

/-- A louvor makes a repreensão annulled at once (period of one year fully offset), if no new punishment. -/
theorem repreensao_anulada_com_louvor :
    anulada .repreensaoEscrita 0 false [.louvor false] = true := by decide

/-- No reward combination can annul a suspensão agravada before four years. -/
theorem agravada_minimo_48 (d m : Nat) (rs : List Recompensa) (h : anulada (.suspensaoAgravada d) m false rs = true) :
    m ≥ 48 := by
  have := reducaoTotal_le rs
  simp only [anulada, mesesAnulacao, Bool.not_false, Bool.true_and, decide_eq_true_eq] at h
  omega

/-! ## Art. 46 — Prescription of the disciplinary procedure -/

/-- Source: Lei 145/1999 [anexo] art. 46 n.º 2 (vigor 2014-09-27). Normal period: 3 years (36 months) from the
infraction (n.º 1); for infractions that are also crimes, the criminal period when it is longer. -/
def prazoPrescricaoProcedimento (crime : Option Nat) : Nat :=
  match crime with
  | some p => max 36 p
  | none => 36

/-- Facts relevant to prescription, in months. -/
structure EstadoPrescricao where
  mesesDesdeInfracao : Nat
  mesesDesdeUltimaInterrupcao : Nat   -- = mesesDesdeInfracao when no accusation was notified (n.º 4)
  suspensaoProcessosPendentes : Nat    -- n.º 5 a)
  suspensaoQuestaoJudicial : Nat       -- n.º 5 b)

/-- Source: Lei 145/1999 [anexo] art. 46 n.º 6 (vigor 2014-09-27). Suspension time counted: n.º 5 a) at most 3 years
(36 months), n.º 5 b) in full. -/
def suspensaoContada (e : EstadoPrescricao) : Nat :=
  min e.suspensaoProcessosPendentes 36 + e.suspensaoQuestaoJudicial

/-- Source: Lei 145/1999 [anexo] art. 46 n.º 7 (vigor 2014-09-27). Prescribed when the normal period has run since the
last interruption (n.º 4, notification of the accusation) net of suspension (n.º 5), or, in any case, when the normal
period plus half has run since the start, net of suspension. -/
def procedimentoPrescrito (crime : Option Nat) (e : EstadoPrescricao) : Bool :=
  let p := prazoPrescricaoProcedimento crime
  e.mesesDesdeUltimaInterrupcao - suspensaoContada e ≥ p ||
    e.mesesDesdeInfracao - suspensaoContada e ≥ p + p / 2

/-- Source: Lei 145/1999 [anexo] art. 46 n.º 3 (vigor 2014-09-27). The right to open proceedings also lapses when the
competent entity, knowing of the fault, does not open them within three months. -/
def direitoInstaurarCaduco (mesesDesdeConhecimento : Nat) (instaurado : Bool) : Bool :=
  !instaurado && mesesDesdeConhecimento ≥ 3

/-- Absolute limit for a non-criminal infraction: whatever the interruptions, with only pending-process suspension
(n.º 5 a)), the procedure is prescribed 54 + 36 = 90 months after the infraction. -/
theorem limite_absoluto (e : EstadoPrescricao) (hb : e.suspensaoQuestaoJudicial = 0)
    (h : e.mesesDesdeInfracao ≥ 90) : procedimentoPrescrito none e = true := by
  simp only [procedimentoPrescrito, prazoPrescricaoProcedimento, suspensaoContada, hb, Bool.or_eq_true,
    decide_eq_true_eq]
  right; omega

/-- A longer criminal period never shortens prescription. -/
theorem prazo_crime_ge (p : Nat) : prazoPrescricaoProcedimento none ≤ prazoPrescricaoProcedimento (some p) := by
  simp [prazoPrescricaoProcedimento]; omega

/-! ## Art. 47 — Prescription of penalties -/

/-- Source: Lei 145/1999 [anexo] art. 47 n.º 1 (vigor 2014-09-27). Separação 5 years, suspensão and suspensão agravada
3 years, the others (repreensões, compulsory transfer) 6 months. -/
def mesesPrescricaoPena : Sancao → Nat
  | .principal .separacaoServico => 60
  | .principal (.suspensao _) | .principal (.suspensaoAgravada _) => 36
  | _ => 6

/-- Source: Lei 145/1999 [anexo] art. 47 n.º 4 (vigor 2014-09-27). Counted from the day the decision becomes final
(n.º 2), suspended while execution cannot start or continue; prescription removes all effects not yet produced (n.º 3). -/
def penaPrescrita (s : Sancao) (mesesDesdeDefinitividade mesesExecucaoImpossivel : Nat) : Bool :=
  mesesDesdeDefinitividade - mesesExecucaoImpossivel ≥ mesesPrescricaoPena s

/-! ## Art. 48 — Execution of penalties -/

/-- Source: Lei 145/1999 [anexo] art. 124 n.º 2 (vigor 2014-09-27). An appeal does not suspend repreensão escrita or
repreensão escrita agravada (the exception referred to by art. 48 n.º 1). -/
def recursoSuspende : Pena → Bool
  | .repreensaoEscrita | .repreensaoEscritaAgravada => false
  | _ => true

/-- Outcome of the hierarchical appeal stage. -/
inductive Recurso
  | naoInterposto
  | negadoProvimento (dia : Nat)  -- day of the decision denying it
  deriving DecidableEq, Repr

/-- Source: Lei 145/1999 [anexo] art. 48 n.º 1 (vigor 2014-09-27). Day execution starts (days from notification):
when the appeal period runs out without appeal, or when the appeal is dismissed; for repreensões the appeal has no
suspensive effect (art. 124 n.º 2), so the end of the appeal period is the latest start. n.º 2: absent arguido
(art. 106 n.º 3), effects start 15 days after the DR aviso. -/
def inicioCumprimento (p : Pena) (prazoRecurso : Nat) (r : Recurso) (diaAvisoDR : Option Nat) : Nat :=
  match diaAvisoDR with
  | some a => a + 15
  | none =>
    match r with
    | .naoInterposto => prazoRecurso
    | .negadoProvimento d => if recursoSuspende p then d else prazoRecurso

/-- Source: Lei 145/1999 [anexo] art. 48 n.º 5 (vigor 2014-09-27). Suspensões imposed on militares in, or appointed
to, courses or traineeships start the day after the course ends, unless discipline requires immediate execution or it
can take place earlier without harm to the course. -/
def inicioSuspensaoFormando (diaPrevisto fimCurso : Nat) (disciplinaExigeImediato semPrejuizoAntes : Bool) : Nat :=
  if disciplinaExigeImediato || semPrejuizoAntes then diaPrevisto else fimCurso + 1

/-- Source: Lei 145/1999 [anexo] art. 48 n.º 7 (vigor 2014-09-27). Days of suspensão still to serve after discounting
preventive suspension from duty; once started, hospitalisation or sick leave do not interrupt it (n.º 4). -/
def diasSuspensaoACumprir (dias diasSuspensaoPreventiva : Nat) : Nat := dias - diasSuspensaoPreventiva

/-! ## Art. 53 — Ordinary classification -/

/-- Source: Lei 145/1999 [anexo] art. 53 n.º 4 (vigor 2014-09-27). Ordinary classification in January (by reference to
31 December) and July (by reference to 30 June); extraordinary at any time on a punishment that changes the class. -/
def dataReferencia (mes ano : Nat) : Option Date :=
  if mes == 1 then some ⟨ano - 1, 12, 31⟩
  else if mes == 7 then some ⟨ano, 6, 30⟩
  else none

def classificacaoNoMes (mes : Nat) (punicaoMudaClasse : Bool) : Bool :=
  (dataReferencia mes 2000).isSome || punicaoMudaClasse

/-! ## Art. 76 — Custody of the file by the lawyer -/

/-- Source: Lei 145/1999 [anexo] art. 76 n.º 2 (vigor 1900-01-01). Custody for 5 days, extendable up to a maximum of
20 days in total. -/
def prazoConfiancaValido (dias : Nat) (prorrogado : Bool) : Bool :=
  if prorrogado then dias ≤ 20 else dias ≤ 5

/-- Source: Lei 145/1999 [anexo] art. 76 n.º 4 (vigor 1900-01-01). If, after notice to return it (n.º 3, after the
period ran out without return or justification), the lawyer does not return the file within five days: report to the
Ministério Público and to the Ordem dos Advogados. -/
def participacaoMP (notificado devolvido : Bool) (diasDesdeNotificacao : Nat) : Bool :=
  notificado && !devolvido && diasDesdeNotificacao > 5

/-! ## Art. 86 — Instructor's escusa and suspeição -/

/-- Grounds of art. 86 n.º 1 a)-e). Kinship degree: `linhaRecta` or collateral degree. -/
structure RelacaoInstrutor where
  atingidoPelaInfracao : Bool
  parenteLinhaRecta : Bool
  grauColateral : Option Nat
  processoJudicialPendente : Bool
  credorOuDevedor : Bool
  inimizadeOuIntimidade : Bool
  outraCircunstancia : Bool   -- residual: "possa razoavelmente suspeitar-se da sua isenção"

/-- Source: Lei 145/1999 [anexo] art. 86 n.º 1 (vigor 1900-01-01). The instructor must ask to be excused (and, n.º 2,
the arguido, participant or complainant may raise suspicion) on any listed ground: kinship in direct line or up to the
3rd collateral degree, among others. -/
def fundamentoEscusa (r : RelacaoInstrutor) : Bool :=
  r.atingidoPelaInfracao || r.parenteLinhaRecta ||
    (match r.grauColateral with | some g => g ≤ 3 | none => false) ||
    r.processoJudicialPendente || r.credorOuDevedor || r.inimizadeOuIntimidade || r.outraCircunstancia

/-- Source: Lei 145/1999 [anexo] art. 86 n.º 3 (vigor 1900-01-01). The appointing entity decides by reasoned order
within five days. -/
def prazoDecisaoEscusa : Nat := 5

/-! ## Art. 88 — Provisional measures -/

/-- Source: Lei 145/1999 [anexo] art. 88 n.º 4 (vigor 2014-09-27). Preventive transfer to a unit no more than 50 km
away. -/
def transferenciaPreventivaValida (km : Nat) : Bool := km ≤ 50

/-- Source: Lei 145/1999 [anexo] art. 88 n.º 5 (vigor 2014-09-27). Preventive suspension for at most 90 days, extendable
once by an equal period. -/
def suspensaoPreventivaValida (dias : Nat) (prorrogada : Bool) : Bool :=
  if prorrogada then dias ≤ 180 else dias ≤ 90

/-- The maximum preventive suspension (180 days) exceeds the maximum suspensão (120 days), so the discount of art. 48
n.º 7 can absorb a whole suspensão. -/
theorem preventiva_absorve (d : Nat) (h : suspensaoValida d = true) :
    suspensaoPreventivaValida d true = true ∧ diasSuspensaoACumprir d d = 0 := by
  simp only [suspensaoValida, Bool.and_eq_true, decide_eq_true_eq] at h
  simp [suspensaoPreventivaValida, diasSuspensaoACumprir]; omega

/-! ## Art. 92, 97, 98 — Instruction and accusation -/

/-- Source: Lei 145/1999 [anexo] art. 92 n.º 1 (vigor 2014-09-27). Instruction starts within 5 days of the notice of
the opening order to the instructor and ends within 45 days of the actual start; n.º 2: the 45 days may be extended
by the competent entity on the instructor's reasoned proposal (no cap is set). -/
def inicioInstrucaoTempestivo (diasDesdeComunicacao : Nat) : Bool := diasDesdeComunicacao ≤ 5

def conclusaoInstrucaoTempestiva (diasDesdeInicio prorrogacao : Nat) (prorrogacaoDeferida : Bool) : Bool :=
  diasDesdeInicio ≤ 45 + (if prorrogacaoDeferida then prorrogacao else 0)

/-- Source: Lei 145/1999 [anexo] art. 97 n.º 1 (vigor 2014-09-27). After instruction: report proposing arquivamento
within 5 days (no proof, no infraction, not the arguido, responsibility extinct, or exculpatory circumstance), or
accusation within 10 days (n.º 3). -/
structure ConclusaoInstrucao where
  (semProva naoInfracao naoFoiArguido responsabilidadeExtinta dirimente : Bool)

def propoeArquivamento (c : ConclusaoInstrucao) : Bool :=
  c.semProva || c.naoInfracao || c.naoFoiArguido || c.responsabilidadeExtinta || c.dirimente

def prazoPosInstrucao (c : ConclusaoInstrucao) : Nat := if propoeArquivamento c then 5 else 10

/-- How the accusation is notified (art. 98 n.ºs 3-4). -/
inductive ModoNotificacao | pessoal | cartaRegistada | avisoDR deriving DecidableEq, Repr

/-- Source: Lei 145/1999 [anexo] art. 98 n.º 3 (vigor 1900-01-01). Accusation notified within five days, personally,
else by registered letter with receipt; n.º 4: if neither is possible, by aviso in the DR 2nd series. -/
def modoNotificacao (pessoalPossivel cartaPossivel : Bool) : ModoNotificacao :=
  if pessoalPossivel then .pessoal else if cartaPossivel then .cartaRegistada else .avisoDR

def prazoNotificacaoAcusacao : Nat := 5

/-- Source: Lei 145/1999 [anexo] art. 98 n.º 1 (vigor 1900-01-01). The accusation must identify the arguido (a),
describe the facts (b) and refer to the legal provisions and penalties (c); n.º 2: one accusation for joined cases. -/
structure Acusacao where
  (identificaArguido descreveFactos refereNormasEPenas : Bool)

def acusacaoCompleta (a : Acusacao) : Bool := a.identificaArguido && a.descreveFactos && a.refereNormasEPenas

def numeroAcusacoes (processosApensados : Nat) : Nat := if processosApensados = 0 then 0 else 1

end Law.Acts.Lei_145_1999.P013
