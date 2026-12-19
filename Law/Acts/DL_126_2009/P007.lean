import Law.Common

/-!
# DL 126/2009 (qualification of professional drivers, CAM / code 95 / CQM): titles, initial and continuous
# qualification, certification of training bodies, administrative sanctions, fines, deposit, split of the fines,
# transitional exemption

## Articles formalized
4 (driver qualification: which title, CQM conditioned on licence and CAM, five-year validity, third-country
certificate); 5 (CAM: issue, five-year validity, ages for licence during initial training); 7 (common initial
qualification: ages per category); 8 (accelerated initial qualification: ages per category, 50 km regular-line
exception); 9 (continuous training every five years, renewal within five years after expiry); 14-A (15-day decision,
tacit approval, non-transferable certificate); 17-A (publication within 20 days); 20 (10-day communication of changes);
21 (60 days to remedy, suspension, caducidade); 22 (duties of training bodies, notice of five / three working days,
five-year records); 25 (administrative sanctions, one-year maximum, three-year bar); 27 (fine frames, five-day reduced
frame, negligence); 29 (deposit equal to the minimum fine, seizure of documents and vehicle); 32 (split 20/20/60);
33 (exemption from initial qualification for older licences, continuous-training schedule by age).

## Units and conventions
* Money is `Cents` (`eur 500 = 50000`); shares are `Rate` in milli-percent applied with `Law.scaled`.
* "no prazo de N dias" is calendar days: the limit is `inicio.addDays N` (day of the event not counted, last day
  inclusive). No other counting rule is applied; a reader who applies one substitutes the limit date.
* "N anos contados de D": the anniversary date `addYears D N` (day kept; 29 February is compared by `Date.key`).
  A title "válido por cinco anos" is valid on days strictly before that anniversary.
* Working days ("dias úteis", "primeiro dia útil"): Monday to Friday, minus a `feriado : Date → Bool` parameter.
* Facts left to judgment (exemptions of artigo 3, "idónea", "a falta condiciona a qualidade", "situação superveniente e
  não previsível", "gravidade", "reabilitada") are `Bool` inputs.

## Modelling choices and readings
* 4 n.º 1: art. 2 n.º 2 lists the eight categories C1, C1E, C, CE, D1, D1E, D, DE (encoded as `Cat`); the exemptions of
  artigo 3 are one `isento` input. A non-resident who does not do continuous training in Portugal is given no title by
  n.º 1 (`tituloExigido = none`); this article is silent there.
* 4 n.º 4: the five years of code 95 / CQM count from the averbamento / issue date (the text does not say from when).
* 14-A n.º 1: an express refusal given after the 15 days does not undo the tacit approval (`recusa_tardia_ineficaz`).
* 22 h): "antecedência mínima de N dias úteis" counts the working days strictly between notice and action;
  "imediatamente antes" is a notice given no later than the start of the module.
* 27 n.º 1 a): the reduced frame needs the document to be shown within five days of the inspection. The text does not
  require the document to have existed at the time of the inspection; it is taken as given (note, not a finding).
* 27 n.º 3: negligence halves both limits; every limit is an even number of euros, so halving is exact.
* 29 n.º 1: the deposit is the minimum of the frame for intentional conduct (negligence is not known at the roadside).
  For the art. 4 n.º 1 offence this is 500 €, above the 150 € maximum of the reduced frame that applies if the driver
  then shows the document (`deposito_excede_moldura_reduzida`): the deposit only guarantees, so this is a note.
* 29 n.º 5: a driver who declared he would pay, had his documents seized and did not pay by the end of the
  substitute guide's validity has his vehicle seized.
* 33: ages are whole years, so "não superior a 30" / "entre 31 e 40" / "entre 41 e 50" / "superior a 50" leave no gap.

## Notes (not findings)
* Art. 7 (common qualification) lists only C, CE, D, DE; art. 8 (accelerated) also lists C1, C1E, D1, D1E. Read
  literally, the common CAM gives code 95 for no sub-category (`comum_sem_subcategorias`). Whether a C / D licence
  category covers C1 / D1 is a matter of the licence rules outside this act, not read here, so this is not claimed as a
  finding.
* Art. 5 n.º 4 lets an 18-year-old in initial training hold a C / CE licence, but the accelerated CAM gives code 95 for
  C / CE only from 21 (`habilitacao_formacao_antecede_codigo95`); consistent with art. 7 (common CAM: 18).
* Art. 5 n.º 3 counts the new CAM's validity from the end of continuous training, so training early (as art. 9 n.º 1
  requires, "antes do fim") forfeits the remaining validity (`renovacao_antecipada_encurta`).
* Art. 20 n.º 2 and art. 22 i) state the same 10-day duty; encoded once (`comunicacaoAlteracaoNoPrazo`).
* Art. 32 still names the "IMTT, I. P." (old name). Art. 33 n.os 2 and 3 speak of the "carta de qualificação de
  motorista" for everyone, although art. 4 now gives residents code 95; the schedule (2011-2016) is spent but the
  exemption of n.º 1 still operates.
* Art. 22 duties map onto exactly one frame of art. 27 n.º 2 b) / c) (`dever22_moldura_total`).

## Findings
None.

## Left out
4 n.os 3, 5, 6; 5 n.os 1, 5, 6; 9 n.os 3 to 5 (content of training); 14-A n.os 2, 3; 22 a) to f) beyond being duties;
25 n.º 2 (publication); 29 n.º 6; 33 n.º 4 (competences, models, content, portarias).
-/

namespace Law.Acts.DL_126_2009.P007

open Law

/-- `n` euros in cents. -/
def eur (n : Nat) : Cents := (n : Int) * 100

/-- `d` plus `n` years, day and month kept. -/
def addYears (d : Date) (n : Nat) : Date := ⟨d.y + n, d.m, d.d⟩

/-- Monday to Friday and not a holiday. -/
def diaUtil (feriado : Date → Bool) (d : Date) : Bool := d.weekday < 5 && !feriado d

/-- Working days strictly between `a` and `b`. -/
def diasUteisEntre (feriado : Date → Bool) (a b : Date) : Nat :=
  ((List.range (b.toDays - a.toDays)).filter
    (fun k => k ≥ 1 && diaUtil feriado (Date.ofDays (a.toDays + k)))).length

/-- First working day after `d` (searched within a year; a year of holidays falls back to the next day). -/
def primeiroDiaUtilApos (feriado : Date → Bool) (d : Date) : Date :=
  match (List.range 366).find? (fun k => k ≥ 1 && diaUtil feriado (d.addDays k)) with
  | some k => d.addDays k
  | none => d.addDays 1

/-! ## Categories (art. 2 n.º 2) -/

/-- Source: DL 126/2009 [decreto] art. 2 n.º 2 (vigor 2021-01-09). The licence categories whose drivers the act covers. -/
inductive Cat | C1 | C1E | C | CE | D1 | D1E | D | DE
  deriving DecidableEq, Repr

/-! ## Art. 4 — title of the qualification -/

inductive Titulo | codigo95 | cqm
  deriving DecidableEq, Repr

/-- Source: DL 126/2009 [decreto] art. 4 n.º 1 (vigor 2021-01-09). Title required: code 95 for residents; CQM for
non-residents working in Portugal who do continuous training here; otherwise art. 4 assigns none. -/
def tituloExigido (residente trabalhaEmPT formacaoContinuaEmPT : Bool) : Option Titulo :=
  if residente then some .codigo95
  else if trabalhaEmPT && formacaoContinuaEmPT then some .cqm
  else none

/-- Source: DL 126/2009 [decreto] art. 4 n.º 4 (vigor 2021-01-09). Code 95 / CQM is valid for five years from its
averbamento / issue, and only while the driver holds a CAM. -/
def tituloValido (emissao hoje : Date) (temCAM : Bool) : Bool :=
  temCAM && decide (emissao ≤ hoje) && decide (hoje < addYears emissao 5)

/-- Source: DL 126/2009 [decreto] art. 4 n.º 2 (vigor 2021-01-09). A CQM covers a category only if that category is
valid on the driving licence and on the CAM. -/
def cqmCobre (cqmValida categoriaNaCarta categoriaNoCAM : Bool) : Bool :=
  cqmValida && categoriaNaCarta && categoriaNoCAM

/-- Source: DL 126/2009 [decreto] art. 4 n.º 1 (vigor 2021-01-09). Driving a vehicle of a category of art. 2 n.º 2 is
lawful as to qualification if the driver is exempt (art. 3) or holds the valid title required for that category. -/
def qualificacaoCumprida (isento : Bool) (titulo : Option Titulo) (tituloValidoParaCat : Titulo → Bool) : Bool :=
  isento || match titulo with
    | some t => tituloValidoParaCat t
    | none => false

/-- Source: DL 126/2009 [decreto] art. 4 n.º 7 (vigor 2021-01-09). A third-country goods driver proves qualification by
the Reg. 1072/2009 driver attestation only if it shows code 95 and the act's requirements were met. -/
def certificadoPaisTerceiro (transporteMercadorias certificadoComCodigo95 requisitosCumpridos : Bool) : Bool :=
  transporteMercadorias && certificadoComCodigo95 && requisitosCumpridos

theorem isento_dispensa (t : Option Titulo) (f : Titulo → Bool) : qualificacaoCumprida true t f = true := rfl

/-! ## Art. 5 — CAM -/

/-- Source: DL 126/2009 [decreto] art. 5 n.º 2 (vigor 2021-01-09). The CAM is issued only after passing the exam that
follows initial training, or after succeeding in continuous training. -/
def podeEmitirCAM (frequentouFormacaoInicial aprovadoExame aproveitamentoFormacaoContinua : Bool) : Bool :=
  (frequentouFormacaoInicial && aprovadoExame) || aproveitamentoFormacaoContinua

/-- Source: DL 126/2009 [decreto] art. 5 n.º 3 (vigor 2021-01-09). The CAM is valid for five years from the exam date or
the end of continuous training. -/
def camValido (inicio hoje : Date) : Bool := decide (inicio ≤ hoje) && decide (hoje < addYears inicio 5)

/-- Source: DL 126/2009 [decreto] art. 5 n.º 4 (vigor 2021-01-09). During initial training, a licence for C1, C1E, C, CE
may be obtained from 18 and for D1, D1E, D, DE from 21. -/
def idadeHabilitacaoEmFormacao : Cat → Nat
  | .C1 | .C1E | .C | .CE => 18
  | .D1 | .D1E | .D | .DE => 21

/-! ## Arts. 7 and 8 — code 95 by type of initial qualification -/

/-- Source: DL 126/2009 [decreto] art. 7 (vigor 2021-01-09). Common initial qualification: code 95 for C, CE from 18 and
D, DE from 21; no other category is listed. -/
def comum (c : Cat) (idade : Nat) : Bool :=
  match c with
  | .C | .CE => decide (18 ≤ idade)
  | .D | .DE => decide (21 ≤ idade)
  | _ => false

/-- Source: DL 126/2009 [decreto] art. 8 (vigor 2021-01-09). Accelerated initial qualification: C1, C1E from 18; C, CE,
D1, D1E from 21; D, DE from 23, or from 21 on a regular passenger line whose route does not exceed 50 km. -/
def acelerada (c : Cat) (idade : Nat) (servicoRegular : Bool) (percursoKm : Nat) : Bool :=
  match c with
  | .C1 | .C1E => decide (18 ≤ idade)
  | .C | .CE | .D1 | .D1E => decide (21 ≤ idade)
  | .D | .DE => decide (23 ≤ idade) || (decide (21 ≤ idade) && servicoRegular && decide (percursoKm ≤ 50))

/-- Source: DL 126/2009 [decreto] art. 8 b) (vigor 2021-01-09). Driving in breach of the final part of b): an
accelerated-CAM holder aged 21 or 22 driving D / DE outside a regular line of at most 50 km (art. 27 n.º 1 b)). -/
def violaParteFinal8b (c : Cat) (idade : Nat) (servicoRegular : Bool) (percursoKm : Nat) : Bool :=
  (c == .D || c == .DE) && decide (21 ≤ idade) && decide (idade < 23) &&
    !(servicoRegular && decide (percursoKm ≤ 50))

/-- On the categories art. 7 lists, the common qualification is never stricter than the accelerated one. -/
theorem acelerada_implica_comum (c : Cat) (i : Nat) (s : Bool) (k : Nat)
    (hc : c = .C ∨ c = .CE ∨ c = .D ∨ c = .DE) (h : acelerada c i s k = true) : comum c i = true := by
  rcases hc with rfl | rfl | rfl | rfl <;> simp [acelerada, comum] at * <;> omega

/-- Common qualification at 21 drives D; accelerated at 21 or 22 only on a regular line of at most 50 km. -/
theorem acelerada_D_depende_linha :
    comum .D 21 = true ∧ acelerada .D 22 true 50 = true ∧ acelerada .D 22 true 51 = false ∧
    acelerada .D 22 false 10 = false ∧ acelerada .D 23 false 500 = true := by decide

/-- Note: read literally, the common CAM gives code 95 for no sub-category, while the accelerated one does. -/
theorem comum_sem_subcategorias (i : Nat) :
    comum .C1 i = false ∧ comum .C1E i = false ∧ comum .D1 i = false ∧ comum .D1E i = false ∧
    acelerada .C1 18 false 0 = true ∧ acelerada .D1 21 false 0 = true := by
  simp [comum, acelerada]

/-- Note: in initial training a C licence is allowed at 18, but accelerated code 95 for C only from 21. -/
theorem habilitacao_formacao_antecede_codigo95 :
    idadeHabilitacaoEmFormacao .C = 18 ∧ acelerada .C 18 false 0 = false ∧ comum .C 18 = true := by decide

/-- The art. 27 n.º 1 b) breach is exactly the D / DE case at 21-22 that art. 8 does not authorise. -/
theorem viola8b_iff (c : Cat) (i : Nat) (s : Bool) (k : Nat) (hc : c = .D ∨ c = .DE) (hi : 21 ≤ i) :
    violaParteFinal8b c i s k = !acelerada c i s k := by
  rcases hc with rfl | rfl <;> by_cases h23 : 23 ≤ i <;> cases s <;> by_cases hk : k ≤ 50 <;>
    simp [violaParteFinal8b, acelerada, h23, hk, hi] <;> omega

/-! ## Art. 9 — continuous training -/

/-- Source: DL 126/2009 [decreto] art. 9 n.º 1 (vigor 2021-01-09). Continuous training is done in time if it ends
before the CAM's validity ends (five years after its start, art. 5 n.º 3). -/
def formacaoContinuaATempo (inicioCAM conclusao : Date) : Bool := decide (conclusao < addYears inicioCAM 5)

/-- Source: DL 126/2009 [decreto] art. 9 n.º 2 (vigor 2021-01-09). After expiry, the CAM can still be renewed by
continuous training completed within five years of the end of validity of code 95 / CQM. -/
def renovavelAposCaducidade (fimValidadeCodigo95 conclusao : Date) : Bool :=
  decide (fimValidadeCodigo95 ≤ conclusao) && decide (conclusao ≤ addYears fimValidadeCodigo95 5)

/-- Note: the new validity counts from the end of training (art. 5 n.º 3), so training a year early ends the new
CAM a year earlier than training on the last year. -/
theorem renovacao_antecipada_encurta (a b : Date) (h : a.y < b.y) :
    (addYears a 5).y < (addYears b 5).y := by simp [addYears]; omega

/-! ## Arts. 14-A, 17-A, 20, 21 — certification of training bodies -/

/-- Source: DL 126/2009 [decreto] art. 14-A n.º 1 (vigor 1900-01-01). The application is decided within 15 days; with no
decision in that period it is tacitly granted. Result: certified or not. -/
def certificacaoDeferida (requerimento : Date) (decisao : Option (Date × Bool)) : Bool :=
  match decisao with
  | some (d, deferida) => if d ≤ requerimento.addDays 15 then deferida else true
  | none => true

/-- Source: DL 126/2009 [decreto] art. 14-A n.º 4 (vigor 1900-01-01). The certificate cannot be transferred, by any title
or for any purpose: it is valid only for the body to which it was issued. -/
def certificadoValidoPara (titular entidade : Nat) : Bool := titular == entidade

theorem recusa_tardia_ineficaz (r d : Date) (h : ¬ d ≤ r.addDays 15) :
    certificacaoDeferida r (some (d, false)) = true := by simp [certificacaoDeferida, h]

/-- Source: DL 126/2009 [decreto] art. 17-A (vigor 2021-01-09). The list is published on the IMT site and sent to the
vocational-training service within 20 days of the certificate's issue. -/
def publicitacaoNoPrazo (emissao publicacao comunicacao : Date) : Bool :=
  decide (publicacao ≤ emissao.addDays 20) && decide (comunicacao ≤ emissao.addDays 20)

/-- Source: DL 126/2009 [decreto] art. 20 n.º 2 (vigor 2021-01-09). Source: DL 126/2009 [decreto] art. 22 i)
(vigor 2021-01-09). Any change to the certification requirements is reported to IMT within 10 days. -/
def comunicacaoAlteracaoNoPrazo (alteracao comunicacao : Date) : Bool := decide (comunicacao ≤ alteracao.addDays 10)

/-- Source: DL 126/2009 [decreto] art. 20 n.º 1 (vigor 2021-01-09). Requirements are checked permanently: the body is
compliant only if it proves them whenever IMT asks. -/
def comprovouQuandoSolicitado (solicitado comprovou : Bool) : Bool := !solicitado || comprovou

/-- Source: DL 126/2009 [decreto] art. 21 n.º 3 (vigor 2021-01-09). A supervening lack of a requirement not remedied
within 60 days of its occurrence makes the certification lapse (from the day after the 60th). -/
def certificacaoCaduca (ocorrencia hoje : Date) (suprida : Option Date) : Bool :=
  decide (ocorrencia.addDays 60 < hoje) &&
    match suprida with
    | some s => !decide (s ≤ ocorrencia.addDays 60)
    | none => true

/-- Source: DL 126/2009 [decreto] art. 21 n.º 2 (vigor 2021-01-09). During the 60 days IMT may suspend the training
activity only if the lack affects the quality of the training. -/
def podeSuspender21 (ocorrencia hoje : Date) (condicionaQualidade jaSuprida : Bool) : Bool :=
  condicionaQualidade && !jaSuprida && decide (ocorrencia ≤ hoje) && decide (hoje ≤ ocorrencia.addDays 60)

theorem suprida_no_prazo_nao_caduca (o h s : Date) (hs : s ≤ o.addDays 60) :
    certificacaoCaduca o h (some s) = false := by simp [certificacaoCaduca, hs]

/-! ## Art. 22 — duties of training bodies -/

/-- Source: DL 126/2009 [decreto] art. 22 (vigor 2021-01-09). The duties a) to i) of certified training bodies. -/
inductive Dever22 | a | b | c | d | e | f | g | h | i
  deriving DecidableEq, Repr

/-- Source: DL 126/2009 [decreto] art. 22 g) (vigor 2021-01-09). Training records and trainee files are kept for five
years after the action. -/
def registoAindaObrigatorio (acao hoje : Date) : Bool := decide (hoje < addYears acao 5)

/-- Source: DL 126/2009 [decreto] art. 22 h) (vigor 2021-01-09). Prior notice to IMT: a new action at least five working
days before, a change at least three; or, in a supervening unforeseeable and justified situation, no later than the
start of the module. -/
def comunicacaoPreviaOk (feriado : Date → Bool) (alteracao : Bool) (aviso inicio : Date)
    (supervenienteImprevisivel justificada : Bool) : Bool :=
  decide ((if alteracao then 3 else 5) ≤ diasUteisEntre feriado aviso inicio) ||
    (supervenienteImprevisivel && justificada && decide (aviso ≤ inicio))

/-- Notice on Monday 7 Dec 2026 for an action on Monday 14 Dec (no holidays): only four working days between, so
too late for a new action, enough for a change. -/
example : comunicacaoPreviaOk (fun _ => false) false ⟨2026, 12, 7⟩ ⟨2026, 12, 14⟩ false false = false ∧
    comunicacaoPreviaOk (fun _ => false) true ⟨2026, 12, 7⟩ ⟨2026, 12, 14⟩ false false = true := by decide

/-! ## Art. 25 — administrative sanctions -/

/-- Source: DL 126/2009 [decreto] art. 25 n.º 1 (vigor 2021-01-09). The administrative sanctions a) to h); the
suspensions d) and f) carry their length in months. -/
inductive Sancao25
  | advertencia | naoReconhecimentoAcao | naoReconhecimentoFormacao
  | suspensaoCentro (meses : Nat) | cancelamentoCentro
  | suspensaoAtividade (meses : Nat) | cancelamentoCurso | cancelamentoCertificacao
  deriving DecidableEq, Repr

/-- Source: DL 126/2009 [decreto] art. 25 n.º 1 d) f) (vigor 2021-01-09). Suspensions may last at most one year. -/
def sancaoAdmissivel : Sancao25 → Bool
  | .suspensaoCentro m | .suspensaoAtividade m => decide (m ≤ 12)
  | _ => true

/-- Source: DL 126/2009 [decreto] art. 25 n.º 3 (vigor 2021-01-09). After cancellation of the certification the body may
not apply again for three years from the cancellation, unless rehabilitated under general law. -/
def podeRequererNovaCertificacao (cancelamento hoje : Date) (reabilitada : Bool) : Bool :=
  reabilitada || decide (addYears cancelamento 3 ≤ hoje)

/-! ## Art. 27 — fines -/

structure Moldura where
  min : Cents
  max : Cents
  deriving DecidableEq, Repr

/-- Art. 27 n.º 3: limits halved. -/
def metade (m : Moldura) : Moldura := ⟨m.min / 2, m.max / 2⟩

inductive Infracao
  /-- art. 4 n.º 1, with whether the document was shown within five days. -/
  | semQualificacao (apresentouEm5Dias : Bool)
  | violacao8b
  | semCertificacao13A
  | dever (dv : Dever22)
  deriving DecidableEq, Repr

/-- Source: DL 126/2009 [decreto] art. 27 n.º 1 a) (vigor 2021-01-09). The document of art. 4 n.º 1 counts as shown in
time if shown within five days of the inspection. -/
def apresentouNoPrazo (fiscalizacao : Date) (apresentacao : Option Date) : Bool :=
  match apresentacao with
  | some a => decide (a ≤ fiscalizacao.addDays 5)
  | none => false

/-- Source: DL 126/2009 [decreto] art. 27 n.º 1 (vigor 2021-01-09). Source: DL 126/2009 [decreto] art. 27 n.º 2
(vigor 2021-01-09). Fine frames for intentional conduct. -/
def molduraDolo : Infracao → Moldura
  | .semQualificacao true => ⟨eur 50, eur 150⟩
  | .semQualificacao false => ⟨eur 500, eur 1500⟩
  | .violacao8b => ⟨eur 500, eur 1500⟩
  | .semCertificacao13A => ⟨eur 10000, eur 30000⟩
  | .dever .e | .dever .h | .dever .i => ⟨eur 100, eur 300⟩
  | .dever _ => ⟨eur 500, eur 1500⟩

/-- Source: DL 126/2009 [decreto] art. 27 n.º 3 (vigor 2021-01-09). Negligence is punishable with both limits halved. -/
def moldura (i : Infracao) (negligente : Bool) : Moldura :=
  if negligente then metade (molduraDolo i) else molduraDolo i

/-- Art. 27 n.º 2 b) / c): which frame each duty of art. 22 falls under (`true` = 500-1500, `false` = 100-300). -/
def dever22Grave : Dever22 → Bool
  | .e | .h | .i => false
  | _ => true

/-- Every duty of art. 22 falls in exactly one frame of art. 27 n.º 2 b) / c). -/
theorem dever22_moldura_total (dv : Dever22) :
    molduraDolo (.dever dv) = (if dever22Grave dv then ⟨eur 500, eur 1500⟩ else ⟨eur 100, eur 300⟩) := by
  cases dv <;> rfl

/-- Halving is exact on every frame (all limits are even). -/
theorem metade_exata (i : Infracao) :
    2 * (moldura i true).min = (moldura i false).min ∧ 2 * (moldura i true).max = (moldura i false).max := by
  cases i with
  | semQualificacao b => cases b <;> decide
  | dever dv => cases dv <;> decide
  | _ => decide

/-- Showing the document within five days lowers even the maximum below the normal minimum, and the reduced
frame stays below it under negligence too. -/
theorem reducao_5_dias (n : Bool) :
    (moldura (.semQualificacao true) n).max < (moldura (.semQualificacao false) n).min := by
  cases n <;> decide

/-! ## Art. 29 — deposit and seizure -/

/-- Source: DL 126/2009 [decreto] art. 29 n.º 1 (vigor 2021-01-09). An offender not paying voluntarily deposits the
minimum of the fine for the offence (frame for intentional conduct). -/
def deposito (i : Infracao) : Cents := (molduraDolo i).min

/-- Note: at the roadside the art. 4 n.º 1 deposit is 500 €, more than the 150 € maximum that applies if the driver
then shows the document within five days. -/
theorem deposito_excede_moldura_reduzida :
    deposito (.semQualificacao false) > (moldura (.semQualificacao true) false).max := by decide

inductive Desfecho29 | regularizado | documentosApreendidosDepoisRegularizado | veiculoApreendido
  deriving DecidableEq, Repr

/-- Source: DL 126/2009 [decreto] art. 29 n.º 2 (vigor 2021-01-09). Source: DL 126/2009 [decreto] art. 29 n.º 3
(vigor 2021-01-09). Source: DL 126/2009 [decreto] art. 29 n.º 4 (vigor 2021-01-09). Source: DL 126/2009 [decreto]
art. 29 n.º 5 (vigor 2021-01-09). Payment or deposit on the spot; otherwise, if the offender declares he will pay, the
documents are seized under a guide valid to the first working day after the offence; failing payment by then, or
with no declaration, the vehicle is seized. -/
def desfecho29 (feriado : Date → Bool) (infracao : Date) (pagouNoAto declaraQuePaga : Bool)
    (pagamentoPosterior : Option Date) : Desfecho29 :=
  if pagouNoAto then .regularizado
  else if declaraQuePaga then
    match pagamentoPosterior with
    | some p => if p ≤ primeiroDiaUtilApos feriado infracao then .documentosApreendidosDepoisRegularizado
                else .veiculoApreendido
    | none => .veiculoApreendido
  else .veiculoApreendido

/-- A Friday offence with no holidays: the guide runs to Monday. -/
example : primeiroDiaUtilApos (fun _ => false) ⟨2026, 12, 11⟩ = ⟨2026, 12, 14⟩ := by decide

/-! ## Art. 32 — split of the fines -/

/-- Source: DL 126/2009 [decreto] art. 32 (vigor 1900-01-01). Shares of the fines: IMT 20 %, inspecting body 20 %,
State 60 %. -/
def quotaIMT : Rate := 20000
/-- Source: DL 126/2009 [decreto] art. 32 b) (vigor 1900-01-01). Inspecting body's share. -/
def quotaFiscalizadora : Rate := 20000
/-- Source: DL 126/2009 [decreto] art. 32 c) (vigor 1900-01-01). State's share. -/
def quotaEstado : Rate := 60000

/-- The three shares exhaust the proceeds exactly. -/
theorem quotas_somam (x : Cents) :
    scaled x quotaIMT + scaled x quotaFiscalizadora + scaled x quotaEstado = x * 100000 := by
  simp only [scaled, quotaIMT, quotaFiscalizadora, quotaEstado]; omega

/-! ## Art. 33 — transitional exemption -/

/-- Source: DL 126/2009 [decreto] art. 33 n.º 1 (vigor 1900-01-01). Exempt from initial qualification: D / DE / D1 /
D1E licences issued by 9 Sept 2008; C / CE / C1 / C1E licences issued by 9 Sept 2009. -/
def isentoQualificacaoInicial (c : Cat) (emissaoCarta : Date) : Bool :=
  match c with
  | .D | .DE | .D1 | .D1E => decide (emissaoCarta ≤ ⟨2008, 9, 9⟩)
  | .C | .CE | .C1 | .C1E => decide (emissaoCarta ≤ ⟨2009, 9, 9⟩)

/-- Source: DL 126/2009 [decreto] art. 33 n.º 2 (vigor 1900-01-01). Source: DL 126/2009 [decreto] art. 33 n.º 3
(vigor 1900-01-01). Year (10 September) by which exempt drivers had to obtain continuous training, CAM and CQM, by
age on that date: passenger drivers (n.º 2) and goods drivers (n.º 3). -/
def anoLimite33 (passageiros : Bool) (idade : Nat) : Nat :=
  let base := if idade ≤ 30 then 2011 else if idade ≤ 40 then 2012 else if idade ≤ 50 then 2013 else 2015
  if passageiros then base else base + 1

/-- The schedule is non-decreasing with age. -/
theorem anoLimite33_monotono (p : Bool) (a b : Nat) (h : a ≤ b) : anoLimite33 p a ≤ anoLimite33 p b := by
  unfold anoLimite33
  by_cases h1 : a ≤ 30 <;> by_cases h2 : a ≤ 40 <;> by_cases h3 : a ≤ 50 <;>
    by_cases h4 : b ≤ 30 <;> by_cases h5 : b ≤ 40 <;> by_cases h6 : b ≤ 50 <;>
    cases p <;> simp [h1, h2, h3, h4, h5, h6] <;> omega

/-- Goods drivers always got exactly one more year than passenger drivers of the same age. -/
theorem mercadorias_mais_um_ano (a : Nat) : anoLimite33 false a = anoLimite33 true a + 1 := by
  simp [anoLimite33]

end Law.Acts.DL_126_2009.P007
