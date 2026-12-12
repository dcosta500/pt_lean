import Law.Common
import Law.Penal.Especial

/-!
# Código Penal (DL 48/1995): funeral offences, stamps and seals, weights, preparatory acts, crimes of common danger

## Articles formalized
CP 253, 254 (funerals, corpses), 255 (definitions: document, technical notation, identity document, currency),
268 (stamps of value), 269 (seals and dies), 270 (weights and measures), 271 (preparatory acts of forgery),
272 (fires, explosions), 273 (nuclear energy), 274 (forest fire), 274-A (sanctions for forest fire),
275 (preparatory acts of common danger), 276 (wire-tapping equipment), 277 (building rules, installations, services),
278 (damage to nature), 278-A (planning rules), 279 (pollution), 279-A (waste shipments, ozone), 280 (pollution with
common danger), 281 (danger to animals and plants), 282 (food and medicines), 283 (disease, analyses, prescriptions),
284 (refusal by a doctor), 285 (aggravation by the result). Nothing in the batch is triaged.

## Modelling choices and readings
* Each `pena…` function maps the facts to `some` penalty frame, or to `none` when that article does not punish them.
  Frames are those of `Law.Penal.Especial` (prison in ticks of 1/60 month, fines in days); `Pena` adds the fine-only
  frames. "Pena de multa" with no figure takes the 10 to 360 days of CP 47 n.º 1, and "até N" the minimum of 1 month
  of CP 41 n.º 1. Concurrence with other crimes, justification, guilt and participation are outside the functions.
* Fault is an input: `dolo` or `negligencia`. Conduct with neither is not a crime (CP 13) and must not be passed in.
  An article that does not mention negligence punishes only `dolo` (CP 13).
* Facts left to judgment ("incêndio de relevo", "valor elevado", "número significativo") are `Bool` inputs.
* In CP 272, 277, 281, 282 and 283 the last number ("se a conduta referida no n.º 1 for praticada por negligência")
  is read as still requiring the danger, because the conduct of n.º 1 includes "e criar deste modo perigo".
* CP 271 n.º 3: a) and b) are cumulative (final "e"). Inside a) the text is read as (abandon the act, and avert the
  danger or seriously try to) or (prevent the consummation).
* CP 268 n.º 4: "o agente" may be only the one who erases the cancellation mark, or any agent of n.ºs 1 to 3 dealing
  with such stamps. Both readings are kept (`LeituraN4`); `n4_leituras` gives the exact cases where they differ.
* CP 278 n.º 1 b): the losses of species are required only for unprotected habitats ("causando a este").
* CP 278 n.º 4 excludes possession in insignificant quantity and impact; since the conduct is then not punishable, it is
  not punishable when negligent either (n.º 6).
* CP 278 n.º 3 speaks only of the specimen, "vivo ou morto"; parts and products appear only in n.º 2 (trade), so holding
  them without a trade purpose is read as outside n.º 3.
* CP 279 n.º 3 lists air, water, soil, fauna and flora, so conduct only liable to cause other harm (such as noise to
  people) is read as outside it. CP 279 n.º 7 (ships), unlike n.ºs 1 to 3, does not mention a breach of rules, and none is
  required here.
* CP 274-A n.ºs 1 and 3 do not name the crime; the epigraph and n.º 2 tie them to the crimes of CP 274.
* CP 274-A n.º 5 with CP 86 n.º 2: whether the conviction is the "primeira condenação" is an input.
* CP 285: the result must be attributable at least to negligence (CP 18). Fractions of a fine day are dropped.

## Findings
* CP 268 n.º 4 with CP 271 n.º 1 (`preparar_pior_que_apagar`): erasing the cancellation mark of a stamp is punished only
  with a fine of up to 60 days, and the attempt is not punishable, but preparing that same act (e.g. acquiring the
  instruments) is punished with prison up to 1 year or a fine of up to 120 days. Depends on reading the erasure of
  n.º 4 as a form of the "falsificação" of n.º 1, which is what CP 271 refers to.
* CP 279 n.ºs 1 and 3 with CP 90-B n.ºs 1 to 3 (`poluicao_pessoa_coletiva`): for a legal person, polluting with
  substantial damage and conduct merely liable to cause it have the same frame, 10 to 600 fine days, although for
  natural persons the first is up to 5 years' prison and the second up to 3 years or a fine. Reason: n.º 3 sets 600 days
  for 3 years, while CP 90-B n.º 2 converts 5 years into 600 days. It depends only on
  the liability of legal persons for CP 279 (CP 11 n.º 2, "262.º a 283.º") and
  applying CP 90-B n.º 3 to alternative fines ("exclusiva ou alternativamente em multa").

## Other results (not findings)
* `negligencia_grosseira_vs_137`: the aggravated frame for negligent conduct followed by death (CP 285 on 277 n.º 3,
  282 n.º 3, 283 n.º 3) stops at 4 years, below the 5 years of CP 137 n.º 2, so it cannot displace the latter.
* `poluicao_negligente_sem_agravacao`: negligent pollution is outside CP 280 and so outside CP 285, unlike the
  negligent conduct of CP 272, 277, 282 and 283.
* `pri_limite_25_inerte`: the 25-year ceiling never matters for the indeterminate penalty of CP 274-A.

## Left out
CP 86 n.º 1 and the content of the programme under CP 87 (purpose of execution); CP 286 (removal of the danger), which is
another article; the scope of Regulation (CE) 1013/2006, which is an input of CP 279-A.
-/

namespace Law.Acts.DL_48_1995.P005

open Law.Penal.Especial

/-! ## Penalties and fault -/

/-- A penalty frame: prison (with or without an alternative fine), or only a fine between two numbers of days. -/
inductive Pena
  | prisao (f : Frame)
  | multa (lo hi : Nat)
  deriving DecidableEq, Repr

/-- "pena de prisão de a a b anos". -/
def deAnos (a b : Nat) : Pena := .prisao (rng (yr a) (yr b))
/-- "pena de prisão até h anos", with no fine. -/
def ateAnos (h : Nat) : Pena := .prisao (upTo (yr h))
/-- "pena de prisão até h anos ou com pena de multa", the fine having no stated limit. -/
def ateAnosOuMulta (h : Nat) : Pena := .prisao (upToM (yr h))
/-- "pena de prisão até h anos ou com pena de multa até d dias". -/
def ateAnosOuDias (h d : Nat) : Pena := .prisao (upToF (yr h) d)
/-- "pena de prisão até m meses ou com pena de multa até d dias". -/
def ateMesesOuDias (m d : Nat) : Pena := .prisao (upToF (mo m) d)
/-- "pena de multa até d dias". -/
def multaAte (d : Nat) : Pena := .multa fineMin d

/-- Fault with which an act is done, or a danger created. Negligence is punished only where the law says so. -/
inductive Culpa
  | dolo
  | negligencia
  deriving DecidableEq, Repr

/-- The penalty of a crime that exists only with intent. -/
def soDolo (tipico : Bool) (c : Culpa) (p : Pena) : Option Pena :=
  if tipico && c == .dolo then some p else none

/-- Maximum prison of a penalty (ticks); 0 for a fine-only penalty. -/
def Pena.maxPrisao : Pena → Nat
  | .prisao f => f.hi
  | .multa _ _ => 0

/-- Maximum fine days available under a penalty; `none` if no fine is possible. -/
def Pena.maxMulta : Pena → Option Nat
  | .prisao f => f.fine.map (·.2)
  | .multa _ hi => some hi

/-- Source: DL 48/1995 [corpo] art. 23 n.º 1 (vigor 1900-01-01). The attempt is punishable if the article says so
(`clausula`) or if the consummated crime carries more than 3 years of prison. -/
def tentativaPunivel (clausula : Bool) (p : Pena) : Bool := clausula || decide (attemptThreshold < p.maxPrisao)

/-! ## CP 253 and 254 — funerals and corpses -/

/-- Source: DL 48/1995 [corpo] art. 253 (vigor 1900-01-01). By violence or by threat of a serious harm, preventing or
disturbing a funeral procession or ceremony: up to 1 year or up to 120 days of fine. -/
def pena253 (violencia ameacaMalImportante impediuOuPerturbou cortejoOuCerimoniaFunebre : Bool) (c : Culpa) :
    Option Pena :=
  soDolo ((violencia || ameacaMalImportante) && impediuOuPerturbou && cortejoOuCerimoniaFunebre) c
    (ateAnosOuDias 1 120)

/-- Source: DL 48/1995 [corpo] art. 254 n.º 1 (vigor 1900-01-01). The three acts: a) taking, destroying or hiding a
corpse, part of it or ashes; b) profaning them; c) profaning a resting place or a monument raised there. -/
inductive Acto254
  | subtrairDestruirOcultar (autorizacaoDeQuemDeDireito : Bool)
  | profanarCadaverOuCinzas (actosOfensivosDoRespeito : Bool)
  | profanarLugarOuMonumento (actosOfensivosDoRespeito : Bool)

/-- Source: DL 48/1995 [corpo] art. 254 n.º 1 (vigor 1900-01-01). When the act fits: a) only without authorization, b)
and c) only through acts offensive to the respect due to the dead. -/
def Acto254.tipico : Acto254 → Bool
  | .subtrairDestruirOcultar aut => !aut
  | .profanarCadaverOuCinzas of => of
  | .profanarLugarOuMonumento of => of

/-- Source: DL 48/1995 [corpo] art. 254 n.º 1 (vigor 1900-01-01). Up to 2 years or up to 240 days of fine. -/
def pena254 (a : Acto254) (c : Culpa) : Option Pena := soDolo a.tipico c (ateAnosOuDias 2 240)

/-- Source: DL 48/1995 [corpo] art. 254 n.º 2 (vigor 1900-01-01). "A tentativa é punível." -/
def tentativa254 : Bool := tentativaPunivel true (ateAnosOuDias 2 240)

/-! ## CP 255 — definitions for the forgery chapter (CP 255 to 271) -/

/-- Source: DL 48/1995 [corpo] art. 255 a) (vigor 2017-05-01). Facts about a candidate "documento": the declaration
(first part) or the sign placed on a thing or animal (second part). -/
structure FactosDocumento where
  /-- declaration embodied in writing -/
  declaracaoEmEscrito : Bool
  /-- declaration recorded on disc, tape or any other technical means -/
  declaracaoEmMeioTecnico : Bool
  /-- intelligible to people in general or to a certain circle -/
  inteligivel : Bool
  /-- allows the issuer to be recognized -/
  permiteReconhecerEmitente : Bool
  /-- suitable to prove a legally relevant fact, whether so intended when issued or later -/
  idoneaParaProva : Bool
  /-- sign materially made, given or placed on a thing or animal to prove a legally relevant fact -/
  sinalEmCoisaOuAnimalParaProva : Bool
  /-- the sign lets people in general, or a certain circle, recognize its purpose and what it proves -/
  sinalReconhecivel : Bool

/-- Source: DL 48/1995 [corpo] art. 255 a) (vigor 2017-05-01). A document is such a declaration or such a sign. -/
def ehDocumento (f : FactosDocumento) : Bool :=
  ((f.declaracaoEmEscrito || f.declaracaoEmMeioTecnico) && f.inteligivel && f.permiteReconhecerEmitente
    && f.idoneaParaProva)
  || (f.sinalEmCoisaOuAnimalParaProva && f.sinalReconhecivel)

/-- Source: DL 48/1995 [corpo] art. 255 b) (vigor 2017-05-01). Technical notation: of a value, weight, measure, state or
course of an event, made by a device acting wholly or partly automatically, with recognizable results, and meant (then or
later) to prove a legally relevant fact. -/
def ehNotacaoTecnica (deValorPesoMedidaEstadoOuAcontecimento aparelhoAutomaticoTotalOuParcial resultadosReconheciveis
    destinadaAProva : Bool) : Bool :=
  deValorPesoMedidaEstadoOuAcontecimento && aparelhoAutomaticoTotalOuParcial && resultadosReconheciveis && destinadaAProva

/-- Source: DL 48/1995 [corpo] art. 255 c) (vigor 2017-05-01). The listed papers, and the open class of other
certificates or attestations. -/
inductive Papel
  | cartaoCidadao | bilheteIdentidade | passaporte | visto | autorizacaoOuTituloResidencia | cartaConducao
  | boletimNascimento | cedula
  | outroCertificadoOuAtestado (leiAtribuiForcaDeIdentificacao podemResultarDireitosOuVantagens : Bool)

/-- Source: DL 48/1995 [corpo] art. 255 c) (vigor 2017-05-01). Identity or travel document: the listed ones always; others
when the law gives them force to identify persons, their status or professional situation, and rights or advantages may
result (the last two conditions are read as qualifying only the open class). -/
def ehDocumentoIdentificacao : Papel → Bool
  | .outroCertificadoOuAtestado lei dir => lei && dir
  | _ => true

/-- Source: DL 48/1995 [corpo] art. 255 d) (vigor 2017-05-01). Situation of a banknote or coin as to legal tender, in
Portugal or abroad. -/
inductive CursoLegal
  | tem
  | legalmentePrevisto
  /-- legal tender ended; the date is the last day on which it had it -/
  | terminou (ultimoDia : Date)
  | nunca

/-- Source: DL 48/1995 [corpo] art. 255 d) (vigor 2017-05-01). Currency on day `t`: paper money or metal coin that has legal
tender, is legally due to have it, or had it within the 20 years ending on `t` (first and last day included). -/
def ehMoeda (papelMoedaOuMoedaMetalica : Bool) (s : CursoLegal) (t : Date) : Bool :=
  papelMoedaOuMoedaMetalica && match s with
    | .tem | .legalmentePrevisto => true
    | .terminou d => decide (t ≤ ⟨d.y + 20, d.m, d.d⟩)
    | .nunca => false

/-! ## CP 268 — stamps of value -/

/-- Source: DL 48/1995 [corpo] art. 268 n.ºs 1 to 3 (vigor 1900-01-01). What the agent does with stamps or stamped values
supplied exclusively by the Portuguese State. `intencao`: to use them, or put them in circulation, as genuine or intact. -/
inductive Acto268
  /-- n.º 1: counterfeits or falsifies them -/
  | contrafazerOuFalsificar (intencao : Bool)
  /-- n.º 2 a): uses them as genuine or intact; n.º 3: having learned that they were false only after receiving them -/
  | empregar (soSoubeDepoisDeReceber : Bool)
  /-- n.º 2 b): acquires, receives in deposit, imports or otherwise brings them into Portuguese territory -/
  | adquirirOuIntroduzir (intencao : Bool)

/-- Whom n.º 4 calls "o agente": only the one who makes the mark disappear, or any agent of n.ºs 1 to 3. -/
inductive LeituraN4
  | soQuemApaga
  | qualquerAgente
  deriving DecidableEq

/-- Source: DL 48/1995 [corpo] art. 268 n.ºs 1 to 3 (vigor 1900-01-01). n.º 1: 1 to 5 years; n.º 2: up to 3 years or fine;
n.º 3 (use, knowing only after receipt): fine up to 90 days. -/
def base268 : Acto268 → Option Pena
  | .contrafazerOuFalsificar i => if i then some (deAnos 1 5) else none
  | .empregar depois => some (if depois then multaAte 90 else ateAnosOuMulta 3)
  | .adquirirOuIntroduzir i => if i then some (ateAnosOuMulta 3) else none

/-- Whether n.º 4 reaches the act, under each reading. -/
def n4Abrange : LeituraN4 → Acto268 → Bool
  | .qualquerAgente, _ => true
  | .soQuemApaga, .contrafazerOuFalsificar _ => true
  | .soQuemApaga, _ => false

/-- Source: DL 48/1995 [corpo] art. 268 n.ºs 1 to 4 (vigor 1900-01-01). Penalty for the stamps crime, done with intent. If the
falsification consists in making the sign of previous use disappear (`apagouSinal`), n.º 4 replaces the frame by a fine up
to 60 days. `exclusivoEstado`: supply of the stamps is exclusive to the Portuguese State. -/
def pena268 (l : LeituraN4) (exclusivoEstado apagouSinal : Bool) (a : Acto268) (c : Culpa) : Option Pena :=
  if exclusivoEstado && c == .dolo then
    (base268 a).map fun p => if apagouSinal && n4Abrange l a then multaAte 60 else p
  else none

/-- The two readings of n.º 4 differ exactly when the cancellation mark was erased and the agent is a punishable user or
acquirer of the stamps, not the one who erased it. -/
theorem n4_leituras (e ap : Bool) (a : Acto268) (c : Culpa) :
    pena268 .soQuemApaga e ap a c ≠ pena268 .qualquerAgente e ap a c ↔
      e = true ∧ ap = true ∧ c = .dolo ∧ ((∃ d, a = .empregar d) ∨ a = .adquirirOuIntroduzir true) := by
  cases e <;> cases ap <;> cases c <;> rcases a with ⟨_ | _⟩ | ⟨_ | _⟩ | ⟨_ | _⟩ <;>
    simp [pena268, base268, n4Abrange, multaAte, ateAnosOuMulta, upToM, upToF, fineMin]

/-- If n.º 4 covers only the one who erases the mark, whoever merely uses the cleaned stamp risks 3 years of prison
while the one who cleaned it risks at most 60 days of fine. -/
theorem n4_leitura_restrita_inverte :
    pena268 .soQuemApaga true true (.contrafazerOuFalsificar true) .dolo = some (.multa 10 60) ∧
    pena268 .soQuemApaga true true (.empregar false) .dolo = some (ateAnosOuMulta 3) := by decide

/-! ## CP 269 and 270 — seals, weights and measures -/

/-- Source: DL 48/1995 [corpo] art. 269 (vigor 1900-01-01). Acts on seals, dies, marks or signets of a public authority or
office. -/
inductive Acto269
  /-- n.º 1: counterfeits or falsifies them, intending to use them as authentic or intact -/
  | contrafazerOuFalsificar (intencaoDeEmpregar : Bool)
  /-- n.º 2: acquires, receives in deposit, imports or brings into Portugal false ones, with the same intention -/
  | adquirirOuIntroduzirFalsos (intencaoDeEmpregar : Bool)
  /-- n.º 3: uses the objects of n.º 1 without authorization, intending to harm another person or the State -/
  | utilizar (intencaoDeCausarPrejuizo autorizacaoDeQuemDeDireito : Bool)

/-- Source: DL 48/1995 [corpo] art. 269 n.ºs 1 to 3 (vigor 1900-01-01). n.º 1: 1 to 5 years; n.º 2: up to 3 years or fine;
n.º 3: up to 2 years or up to 240 days of fine. -/
def pena269 (a : Acto269) (c : Culpa) : Option Pena :=
  match a with
  | .contrafazerOuFalsificar i => soDolo i c (deAnos 1 5)
  | .adquirirOuIntroduzirFalsos i => soDolo i c (ateAnosOuMulta 3)
  | .utilizar i aut => soDolo (i && !aut) c (ateAnosOuDias 2 240)

/-- Source: DL 48/1995 [corpo] art. 270 n.º 1 (vigor 1900-01-01). Acts on weights, measures, scales or other measuring
instruments. -/
inductive Acto270
  /-- a): puts a false punch on them, or falsifies the existing one -/
  | puncaoFalsaOuFalsificada
  /-- b): alters them in any way, if they are legally subject to a punch -/
  | alterar (sujeitoLegalmenteAPuncao : Bool)
  /-- c): uses false or falsified ones -/
  | utilizarFalsos

/-- Source: DL 48/1995 [corpo] art. 270 n.º 1 (vigor 1900-01-01). With intent to harm another person or the State: up to 2
years or up to 240 days of fine. -/
def pena270 (intencaoDeCausarPrejuizo : Bool) (a : Acto270) (c : Culpa) : Option Pena :=
  soDolo (intencaoDeCausarPrejuizo && match a with | .alterar s => s | _ => true) c (ateAnosOuDias 2 240)

/-- Source: DL 48/1995 [corpo] art. 270 n.º 2 (vigor 1900-01-01). "A tentativa é punível." -/
def tentativa270 : Bool := tentativaPunivel true (ateAnosOuDias 2 240)

/-- The express attempt clauses of CP 254 and 270 are needed: without them the general rule would leave every attempt
at those crimes unpunished. -/
theorem clausulas_tentativa_necessarias :
    (∀ a c p, pena254 a c = some p → tentativaPunivel false p = false) ∧
    (∀ i a c p, pena270 i a c = some p → tentativaPunivel false p = false) := by
  constructor
  · intro a c p h
    simp only [pena254, soDolo] at h
    split at h <;> simp at h
    subst h; decide
  · intro i a c p h
    simp only [pena270, soDolo] at h
    generalize (i && _ && c == Culpa.dolo) = t at h
    cases t <;> simp at h
    subst h; decide

/-! ## CP 271 — preparatory acts of forgery -/

/-- Source: DL 48/1995 [corpo] art. 271 n.ºs 1 and 2 (vigor 2007-09-15). The crime being prepared: only those listed in n.º 1,
and by n.º 2 the falsification of the credit titles equated to currency. -/
inductive CrimePreparado
  | falsificacaoDocumento256 | contrafaccaoMoeda262 | depreciacaoMoeda263 | valoresSelados268n1 | selosCunhos269n1
  | pesosMedidas270 | titulosEquiparados267 | outro
  deriving DecidableEq

/-- Source: DL 48/1995 [corpo] art. 271 n.º 1 a) and b) (vigor 2007-09-15). The object prepared with. -/
inductive Objeto271
  /-- a): forms, dies, plates, presses, punches, negatives, photographs or other instruments -/
  | instrumento (pelaSuaNaturezaUtilizavelParaCrimes : Bool)
  /-- b): paper, hologram or other element, equal to or confusable with those made specially to prevent imitation or used
  for an authentic document or one of equal value, currency, credit title or stamped value -/
  | papelHologramaOuElemento (igualOuConfundivel : Bool)

/-- Source: DL 48/1995 [corpo] art. 271 n.º 3 (vigor 2007-09-15). What the agent does, voluntarily, after the preparation. -/
structure Desistencia where
  voluntaria : Bool
  /-- abandons the execution of the act prepared -/
  abandonouExecucao : Bool
  /-- averts the danger, caused by the agent, that someone else goes on preparing or executes the act -/
  preveniuPerigo : Bool
  /-- seriously tries to avert it -/
  esforcouSeriamente : Bool
  impediuConsumacao : Bool
  /-- destroys the means or objects or makes them useless -/
  destruiuOuInutilizouMeios : Bool
  /-- informs the public authority of them or hands them over -/
  deuConhecimentoOuEntregou : Bool

/-- Source: DL 48/1995 [corpo] art. 271 n.º 3 (vigor 2007-09-15). Not punishable: a) and b) together, both voluntary. -/
def Desistencia.isenta (d : Desistencia) : Bool :=
  d.voluntaria
    && ((d.abandonouExecucao && (d.preveniuPerigo || d.esforcouSeriamente)) || d.impediuConsumacao)
    && (d.destruiuOuInutilizouMeios || d.deuConhecimentoOuEntregou)

/-- Source: DL 48/1995 [corpo] art. 271 (vigor 2007-09-15). Preparing a listed crime by making, importing, acquiring (for
oneself or another), supplying, offering for sale or keeping (`actoEnumerado`) such an object: up to 1 year or up to 120
days of fine, unless the agent desists under n.º 3. -/
def pena271 (crime : CrimePreparado) (actoEnumerado : Bool) (o : Objeto271) (d : Desistencia) (c : Culpa) :
    Option Pena :=
  soDolo (crime != .outro && actoEnumerado
      && (match o with | .instrumento u => u | .papelHologramaOuElemento i => i) && !d.isenta) c
    (ateAnosOuDias 1 120)

/-- Finding (CP 268 n.º 4 with 271 n.º 1), under either reading of n.º 4. Whoever erases the cancellation mark of a stamp
risks only a fine of up to 60 days, and an attempt at it is not punishable; whoever only prepared the act (and did not
desist) risks up to 1 year of prison or double the fine. -/
theorem preparar_pior_que_apagar (l : LeituraN4) (d : Desistencia) (h : d.isenta = false) :
    ∃ consumado preparado,
      pena268 l true true (.contrafazerOuFalsificar true) .dolo = some consumado ∧
      pena271 .valoresSelados268n1 true (.instrumento true) d .dolo = some preparado ∧
      tentativaPunivel false consumado = false ∧
      consumado.maxPrisao = 0 ∧ preparado.maxPrisao = yr 1 ∧
      consumado.maxMulta = some 60 ∧ preparado.maxMulta = some 120 := by
  refine ⟨multaAte 60, ateAnosOuDias 1 120, ?_, ?_, ?_⟩
  · cases l <;> decide
  · simp [pena271, soDolo, h]
  · decide

/-! ## Crimes of common danger: shared structure -/

/-- What is put in danger by the conduct. Persons are always others than the agent, and property is someone else's. -/
inductive Bem
  | vida
  /-- physical integrity; `grave`: the danger to it is serious -/
  | integridadeFisica (grave : Bool)
  /-- other people's property; `valorElevado` as in CP 202 a) -/
  | patrimonioAlheio (valorElevado : Bool)
  | monumentoCulturalOuHistorico
  /-- other people's animals, domestic or useful to man -/
  | animaisAlheios (numeroConsideravel : Bool)
  | culturasPlantacoesOuFlorestasAlheias

/-- A danger created by the conduct, with the fault as to the danger. -/
structure Perigo where
  bem : Bem
  culpa : Culpa

/-- The gravest fault with which a relevant danger was created; `none` if no relevant danger was created. -/
def culpaPerigo (relevante : Bem → Bool) (ps : List Perigo) : Option Culpa :=
  if ps.any (fun p => relevante p.bem && p.culpa == .dolo) then some .dolo
  else if ps.any (fun p => relevante p.bem) then some .negligencia
  else none

/-- Life or physical integrity of others, or other people's property of high value (CP 272, 274 and 277). -/
def bemPessoasOuPatrimonio : Bem → Bool
  | .vida | .integridadeFisica _ => true
  | .patrimonioAlheio e => e
  | _ => false

/-- The three-step frame: `p1` conduct and danger intentional, `p2` intentional conduct and negligent danger, `p3`
negligent conduct. -/
def tresGraus (p1 p2 : Pena) (p3 : Option Pena) (tipico : Bool) (conduta : Culpa) (perigo : Option Culpa) :
    Option Pena :=
  if tipico then
    match conduta, perigo with
    | _, none => none
    | .dolo, some .dolo => some p1
    | .dolo, some .negligencia => some p2
    | .negligencia, some _ => p3
  else none

/-! ## CP 272 and 273 — fires, explosions, nuclear energy -/

/-- Source: DL 48/1995 [corpo] art. 272 n.º 1 a) to f) (vigor 2007-09-15). The especially dangerous conducts. -/
inductive Acto272
  /-- a) -/
  | incendio (deRelevo : Bool)
  /-- b) -/
  | explosao
  /-- c) -/
  | gasesToxicosOuAsfixiantes
  /-- d) -/
  | radiacoesOuSubstanciasRadioactivas
  /-- e) flood, avalanche, earth or rock slide -/
  | inundacaoOuDesprendimento
  /-- f) -/
  | desmoronamentoOuDesabamentoDeConstrucao

/-- Source: DL 48/1995 [corpo] art. 272 n.º 1 a) (vigor 2007-09-15). A fire counts only if "de relevo". -/
def Acto272.tipico : Acto272 → Bool
  | .incendio r => r
  | _ => true

/-- Source: DL 48/1995 [corpo] art. 272 (vigor 2007-09-15). With danger to life, physical integrity or other people's
property of high value: n.º 1, 3 to 10 years; n.º 2 (danger by negligence), 1 to 8 years; n.º 3 (conduct by negligence), up
to 5 years. CP 273 takes its place if nuclear energy is released. -/
def pena272 (a : Acto272) (conduta : Culpa) (ps : List Perigo) : Option Pena :=
  tresGraus (deAnos 3 10) (deAnos 1 8) (some (ateAnos 5)) a.tipico conduta (culpaPerigo bemPessoasOuPatrimonio ps)

/-- Source: DL 48/1995 [corpo] art. 273 (vigor 1900-01-01). The facts of the previous article done by releasing nuclear
energy: a) 5 to 15 years in the case of its n.º 1; b) 3 to 10 in that of n.º 2; c) 1 to 8 in that of n.º 3. -/
def pena273 (libertacaoEnergiaNuclear : Bool) (a : Acto272) (conduta : Culpa) (ps : List Perigo) : Option Pena :=
  tresGraus (deAnos 5 15) (deAnos 3 10) (some (deAnos 1 8)) (libertacaoEnergiaNuclear && a.tipico) conduta
    (culpaPerigo bemPessoasOuPatrimonio ps)

/-- Nuclear energy moves the agent up one step of fault: negligent creation of the danger gets the ordinary penalty for
intentional danger. -/
theorem nuclear_sobe_um_grau (a : Acto272) (ps qs : List Perigo)
    (h : culpaPerigo bemPessoasOuPatrimonio ps = some .negligencia)
    (h' : culpaPerigo bemPessoasOuPatrimonio qs = some .dolo) :
    pena273 true a .dolo ps = pena272 a .dolo qs ∧ pena273 true a .negligencia ps = pena272 a .dolo ps := by
  simp [pena273, pena272, tresGraus, h, h']

/-! ## CP 274 — forest fire -/

/-- Source: DL 48/1995 [corpo] art. 274 n.º 1 (vigor 2017-11-21). Land occupied by what burns; it does not matter whether it
belongs to the agent or to someone else. -/
inductive Terreno
  | florestaOuMata | pastagem | mato | formacoesVegetaisEspontaneas | agricola | outro
  deriving DecidableEq

/-- Source: DL 48/1995 [corpo] art. 274 n.º 8 (vigor 2017-11-21). Works and operations of forestry technique. -/
structure OperacaoFlorestal where
  /-- indicated according to the knowledge and experience of forestry technique -/
  indicadaPelaTecnica : Bool
  deAcordoComAsRegras : Bool
  pessoaQualificadaOuAutorizada : Bool
  /-- to fight fires, to prevent, stop or reduce the deterioration of the forest, or to ensure its defence or
  conservation -/
  finalidadeDeCombateOuDefesa : Bool

/-- Source: DL 48/1995 [corpo] art. 274 n.º 8 (vigor 2017-11-21). All conditions are required for the exclusion. -/
def OperacaoFlorestal.excluida (o : OperacaoFlorestal) : Bool :=
  o.indicadaPelaTecnica && o.deAcordoComAsRegras && o.pessoaQualificadaOuAutorizada && o.finalidadeDeCombateOuDefesa

/-- Source: DL 48/1995 [corpo] art. 274 n.ºs 1 to 5 and 8 (vigor 2017-11-21). Facts of a fire provoked by the agent. -/
structure FogoFlorestal where
  terreno : Terreno
  conduta : Culpa
  /-- negligent conduct amounting to gross negligence (n.º 5) -/
  grosseira : Bool
  perigos : List Perigo
  /-- n.º 2 b): the victim is left in a difficult economic situation -/
  vitimaEmSituacaoEconomicaDificil : Bool
  /-- n.º 2 c) -/
  intencaoDeBeneficioEconomico : Bool
  /-- n.º 8: the fire is part of a forestry operation -/
  operacao : Option OperacaoFlorestal

/-- Source: DL 48/1995 [corpo] art. 274 n.ºs 1 to 5 and 8 (vigor 2017-11-21). Intentional fire: 1 to 8 years; 3 to 12 if
intentional danger, victim in economic difficulty or intended benefit (n.º 2); 2 to 10 if the danger is negligent
(n.º 3). Negligent fire: up to 3 years or fine (n.º 4); up to 5 years if grossly negligent or dangerous (n.º 5). Forestry
operations of n.º 8 are excluded. -/
def pena274 (f : FogoFlorestal) : Option Pena :=
  if f.terreno == .outro || f.operacao.any (·.excluida) then none
  else
    let perigo := culpaPerigo bemPessoasOuPatrimonio f.perigos
    match f.conduta with
    | .dolo =>
      if perigo == some .dolo || f.vitimaEmSituacaoEconomicaDificil || f.intencaoDeBeneficioEconomico then
        some (deAnos 3 12)
      else if perigo == some .negligencia then some (deAnos 2 10)
      else some (deAnos 1 8)
    | .negligencia =>
      if f.grosseira || perigo.isSome then some (ateAnos 5) else some (ateAnosOuMulta 3)

/-- Source: DL 48/1995 [corpo] art. 274 n.ºs 6 and 7 (vigor 2017-11-21). Interference with the fight against the fire. -/
inductive Obstrucao274
  /-- n.º 6 -/
  | impedirCombate
  /-- n.º 7, e.g. by destroying or disabling the equipment -/
  | dificultarExtincao

/-- Source: DL 48/1995 [corpo] art. 274 n.ºs 6 and 7 (vigor 2017-11-21). Preventing the fight against a fire of the previous
numbers: 1 to 8 years; hindering its extinction: 1 to 5 years. The n.º 8 exclusion does not extend to these numbers. -/
def pena274Obstrucao (incendioDosNumerosAnteriores : Bool) (o : Obstrucao274) (c : Culpa) : Option Pena :=
  soDolo incendioDosNumerosAnteriores c (match o with | .impedirCombate => deAnos 1 8 | .dificultarExtincao => deAnos 1 5)

/-- `q` is at least as severe as `p`, for two prison frames: both limits and the alternative fine. -/
def peloMenosTaoGrave (q p : Option Pena) : Bool :=
  match q, p with
  | some (.prisao a), some (.prisao b) => dominates a b
  | _, none => true
  | _, _ => false

/-- Whenever a fire punishable under CP 274 also creates a danger covered by CP 272, the forest-fire frame is at least as
severe as the general one, whatever the fault, so the two articles never conflict in the agent's favour. -/
theorem florestal_domina_geral (f : FogoFlorestal) (h : pena274 f ≠ none) :
    peloMenosTaoGrave (pena274 f) (pena272 (.incendio true) f.conduta f.perigos) = true := by
  obtain ⟨t, c, g, ps, v, b, o⟩ := f
  unfold pena274 at h ⊢
  unfold pena272 tresGraus
  simp only [Acto272.tipico] at h ⊢
  generalize culpaPerigo bemPessoasOuPatrimonio ps = q at h ⊢
  generalize (t == Terreno.outro || Option.any (fun x => x.excluida) o) = e at h ⊢
  rcases q with _ | (_ | _) <;> cases e <;> cases c <;> cases g <;> cases v <;> cases b <;>
    first | exact absurd rfl h | rfl

/-! ## CP 274-A — sanctions for forest fire -/

/-- Source: DL 48/1995 [corpo] art. 274-A n.ºs 1 and 3 (vigor 2017-11-21). Measures that leave the person at liberty. -/
inductive MedidaEmLiberdade
  /-- n.º 1 -/
  | suspensaoDaPenaDePrisao
  /-- n.º 1 -/
  | liberdadeCondicional
  /-- n.º 3 -/
  | suspensaoDoInternamento
  /-- n.º 3 -/
  | liberdadeParaProva
  | outra
  deriving DecidableEq

/-- Source: DL 48/1995 [corpo] art. 274-A n.ºs 1 and 3 (vigor 2017-11-21). The court may make those four measures subject to
staying at home in month `mes`: only for a crime of the previous article, with technical remote monitoring, and only in the
months of greatest fire risk (`risco`). It is a power, not a duty. -/
def permanenciaNaHabitacaoAdmissivel (crimeDeIncendioFlorestal : Bool) (m : MedidaEmLiberdade)
    (fiscalizacaoTecnicaADistancia : Bool) (risco : Nat → Bool) (mes : Nat) : Bool :=
  crimeDeIncendioFlorestal && m != .outra && fiscalizacaoTecnicaADistancia && risco mes

/-- Source: DL 48/1995 [corpo] art. 274-A n.º 2 (vigor 2017-11-21). For a crime of the previous article by a person not
criminally responsible, the internment of CP 91 (whose requirements are an input) may be applied in seasonal form: it then
runs in month `mes` only if that is a month of greatest fire risk. -/
def internamentoSazonalDecorre (crimeDeIncendioFlorestal inimputavel pressupostosDoInternamento : Bool)
    (risco : Nat → Bool) (mes : Nat) : Bool :=
  crimeDeIncendioFlorestal && inimputavel && pressupostosDoInternamento && risco mes

/-- Source: DL 48/1995 [corpo] art. 274-A n.º 4 (vigor 2017-11-21). An earlier crime of the agent. -/
structure CrimeAnterior where
  incendioFlorestalDoloso : Bool
  /-- effective prison has been or is being imposed for it -/
  prisaoEfectivaAplicada : Bool

/-- Source: DL 48/1995 [corpo] art. 274-A n.º 4 (vigor 2017-11-21). Relatively indeterminate penalty: intentional forest fire
deserving effective prison in the case, one earlier intentional forest fire with effective prison, and a marked
inclination to this crime (joint assessment of facts and personality) persisting at the conviction. No minimum length of
prison and no time limit on the earlier crime is stated. -/
def penaIndeterminadaAplicavel (incendioFlorestalDoloso caberiaPrisaoEfectiva : Bool) (anteriores : List CrimeAnterior)
    (inclinacaoAcentuada persisteNaCondenacao : Bool) : Bool :=
  incendioFlorestalDoloso && caberiaPrisaoEfectiva
    && anteriores.any (fun a => a.incendioFlorestalDoloso && a.prisaoEfectivaAplicada)
    && inclinacaoAcentuada && persisteNaCondenacao

/-- Source: DL 48/1995 [corpo] art. 274-A n.º 5 (vigor 2017-11-21), applying art. 86 n.º 2. Limits (ticks) of the indeterminate
penalty when `concreta` is the prison the crime would deserve: from two thirds of it to it plus 2 years on the first
conviction, or plus 4 years on later ones, never above 25 years. -/
def limitesIndeterminada (concreta : Nat) (primeiraCondenacao : Bool) : Nat × Nat :=
  (concreta * 2 / 3, min (concreta + if primeiraCondenacao then yr 2 else yr 4) absCap)

/-! ## CP 275 and 276 — preparation, wire-tapping equipment -/

/-- Source: DL 48/1995 [corpo] art. 275 (vigor 1900-01-01). What is made, concealed, acquired, delivered, held or imported. -/
inductive Objeto275
  | substanciaExplosiva
  | capazDeExplosaoNuclear
  | radioactiva
  | propriaParaGasesToxicosOuAsfixiantes
  /-- equipment; it must be necessary for the execution of those crimes -/
  | aparelhagem (necessariaParaAExecucao : Bool)

/-- Source: DL 48/1995 [corpo] art. 275 (vigor 1900-01-01). Making, concealing, acquiring (for oneself or another), delivering,
holding or importing (`actoEnumerado`) such an object in order to prepare a crime of arts. 272 to 274
(`paraPrepararCrime`): up to 3 years or fine. -/
def pena275 (paraPrepararCrime actoEnumerado : Bool) (o : Objeto275) (c : Culpa) : Option Pena :=
  soDolo (paraPrepararCrime && actoEnumerado && match o with | .aparelhagem n => n | _ => true) c (ateAnosOuMulta 3)

/-- Source: DL 48/1995 [corpo] art. 276 (vigor 1900-01-01). Importing, making, keeping, buying, selling, transferring or
acquiring on any basis, transporting, distributing or holding (`actoEnumerado`) equipment specifically meant for telephone
tapping or for violating correspondence or telecommunications, outside the legal conditions or against the prescriptions of
the competent authority: up to 2 years or up to 240 days of fine. -/
def pena276 (actoEnumerado destinadoAEscutaTelefonica destinadoAViolarCorrespondenciaOuTelecomunicacoes
    foraDasCondicoesLegais contraPrescricoesDaAutoridade : Bool) (c : Culpa) : Option Pena :=
  soDolo (actoEnumerado && (destinadoAEscutaTelefonica || destinadoAViolarCorrespondenciaOuTelecomunicacoes)
    && (foraDasCondicoesLegais || contraPrescricoesDaAutoridade)) c (ateAnosOuDias 2 240)

/-! ## CP 277 — building rules, installations, services -/

/-- Source: DL 48/1995 [corpo] art. 277 n.º 1 a) to d) (vigor 1900-01-01). The conducts. -/
inductive Acto277
  /-- a): breaks legal, regulatory or technical rules on planning, directing or carrying out a construction, demolition or
  installation, or its modification or maintenance -/
  | infringirRegrasDeConstrucao (noAmbitoDaActividadeProfissional : Bool)
  /-- b), first part: destroys, damages or disables accident-prevention means existing in a workplace -/
  | danificarMeiosDePrevencaoNoTrabalho
  /-- b), second part: omits installing such means -/
  | omitirInstalacaoDeMeiosDePrevencao (infringindoRegras : Bool)
  /-- c): destroys, damages or disables an installation for water, oil, petrol, heat, electricity, gas or nuclear energy, or
  for protection against natural forces -/
  | danificarInstalacaoDeEnergiaAguaOuProteccao
  /-- d): prevents or disturbs communications or the public supply of water, light, energy or heat; `subtraindoOuDanificando`:
  by taking, diverting, destroying, damaging or disabling a thing or energy that serves them -/
  | perturbarServicos (subtraindoOuDanificando : Bool)

/-- Source: DL 48/1995 [corpo] art. 277 n.º 1 a) to d) (vigor 1900-01-01). When the conduct fits its alínea. -/
def Acto277.tipico : Acto277 → Bool
  | .infringirRegrasDeConstrucao prof => prof
  | .omitirInstalacaoDeMeiosDePrevencao regras => regras
  | .perturbarServicos meio => meio
  | _ => true

/-- Source: DL 48/1995 [corpo] art. 277 (vigor 1900-01-01). With danger to life, physical integrity or other people's
property of high value: n.º 1, 1 to 8 years; n.º 2 (danger by negligence), up to 5 years; n.º 3 (conduct by negligence), up
to 3 years or fine. -/
def pena277 (a : Acto277) (conduta : Culpa) (ps : List Perigo) : Option Pena :=
  tresGraus (deAnos 1 8) (ateAnos 5) (some (ateAnosOuMulta 3)) a.tipico conduta (culpaPerigo bemPessoasOuPatrimonio ps)

/-! ## CP 278 — damage to nature -/

/-- Source: DL 48/1995 [corpo] art. 278 n.ºs 1 to 4 (vigor 1900-01-01). The conducts on wild fauna, flora, habitats and
subsoil. -/
inductive Acto278
  /-- n.º 1 a), first part: eliminates, destroys or captures specimens of protected species -/
  | eliminarOuCapturarProtegidas
  /-- n.º 1 a), second part: eliminates specimens of (any) fauna or flora -/
  | eliminarFaunaOuFlora (emNumeroSignificativo : Bool)
  /-- n.º 1 b): destroys or significantly deteriorates a natural habitat -/
  | destruirOuDeteriorarHabitat (habitatProtegido perdasEmEspeciesProtegidas perdasEmNumeroSignificativo : Bool)
  /-- n.º 1 c): affects subsoil resources -/
  | afectarRecursosDoSubsolo (gravemente : Bool)
  /-- n.º 2: trades in a specimen of a protected species, alive or dead, or in any part or product of it, or holds it for
  trade -/
  | comercializarOuDeterParaComercio
  /-- n.º 3: possesses or holds a specimen, alive or dead. Parts and products appear only in n.º 2, so holding one without
  a trade purpose is `soParteOuProduto` and does not fit. n.º 4: quantity and impact on conservation. -/
  | possuirOuDeter (soParteOuProduto quantidadeSignificativa impactoSignificativo : Bool)

/-- Source: DL 48/1995 [corpo] art. 278 n.ºs 1 to 6 (vigor 1900-01-01). Only if legal or regulatory provisions, or obligations
imposed by the authority under them, are not observed. n.º 1: up to 5 years, by negligence up to 2 years or 360 days (n.º 5).
n.º 2: up to 2 years or 360 days; n.º 3: up to 1 year or 240 days; both by negligence only a fine up to 240 days (n.º 6).
Possession is not punishable when neither the quantity nor the impact is significant (n.º 4). -/
def pena278 (inobservanciaDeNormasOuObrigacoes : Bool) (a : Acto278) (c : Culpa) : Option Pena :=
  if !inobservanciaDeNormasOuObrigacoes then none
  else
    let n1 (tipico : Bool) : Option Pena :=
      if tipico then some (match c with | .dolo => ateAnos 5 | .negligencia => ateAnosOuDias 2 360) else none
    match a with
    | .eliminarOuCapturarProtegidas => n1 true
    | .eliminarFaunaOuFlora sig => n1 sig
    | .destruirOuDeteriorarHabitat prot pe pn => n1 (prot || pe || pn)
    | .afectarRecursosDoSubsolo grave => n1 grave
    | .comercializarOuDeterParaComercio =>
      some (match c with | .dolo => ateAnosOuDias 2 360 | .negligencia => multaAte 240)
    | .possuirOuDeter parte q i =>
      if parte || (!q && !i) then none
      else some (match c with | .dolo => ateAnosOuDias 1 240 | .negligencia => multaAte 240)

/-! ## CP 278-A — planning rules -/

/-- Source: DL 48/1995 [corpo] art. 278-A n.º 1 (vigor 2021-12-24). Kind of work on the building. -/
inductive Obra | construcao | reconstrucao | ampliacao | outra
  deriving DecidableEq

/-- Source: DL 48/1995 [corpo] art. 278-A n.º 1 (vigor 2021-12-24). Where the work stands. -/
inductive Local
  | viaPublica | reservaEcologicaNacional | reservaAgricolaNacional | dominioPublico | especialmenteProtegidoPorLei | outro
  deriving DecidableEq

/-- Source: DL 48/1995 [corpo] art. 278-A n.ºs 1 and 2 (vigor 2021-12-24). Building, rebuilding or extending on such land, aware
of the breach of the planning rules: up to 3 years or fine. Works that the law classes as of little planning relevance are
not punishable (n.º 2). -/
def pena278A (o : Obra) (l : Local) (desconformeComNormasUrbanisticas conscienteDaDesconformidade
    escassaRelevanciaSegundoALei : Bool) (c : Culpa) : Option Pena :=
  soDolo (o != .outra && l != .outro && desconformeComNormasUrbanisticas && conscienteDaDesconformidade
    && !escassaRelevanciaSegundoALei) c (ateAnosOuMulta 3)

/-- Source: DL 48/1995 [corpo] art. 278-A n.º 4 (vigor 2021-12-24). Who pays for the demolition of the work or the restoration of
the land: always the author of the act, and only if the court, in the decision that convicts, chooses to order it. -/
inductive Pagador | autorDoFacto

/-- Source: DL 48/1995 [corpo] art. 278-A n.º 4 (vigor 2021-12-24). Demolition or restoration is possible only with a conviction,
and at the court's choice; `none` means there is no order. -/
def demolicaoOuRestituicao (decisaoDeCondenacao tribunalOrdena : Bool) : Option Pagador :=
  if decisaoDeCondenacao && tribunalOrdena then some .autorDoFacto else none

/-! ## CP 279 and 279-A — pollution and dangerous activities -/

/-- Source: DL 48/1995 [corpo] art. 279 n.º 6 (vigor 1900-01-01). Kinds of harm that may count as substantial damage. -/
inductive DanoAmbiental
  /-- a): harms physical integrity and people's well-being in enjoying nature -/
  | integridadeEBemEstar (significativo duradouro : Bool)
  /-- b): prevents the use of an environmental component -/
  | impedeUtilizacaoDeComponente (significativo duradouro : Bool)
  /-- c): spreads a micro-organism or substance harmful to the body or health -/
  | disseminaMicrorganismoOuSubstancia
  /-- d): impact on the conservation of species or their habitats -/
  | conservacaoDeEspeciesOuHabitats (significativo : Bool)
  /-- e): harms the quality or state of an environmental component -/
  | qualidadeDeComponente (significativo : Bool)

/-- Source: DL 48/1995 [corpo] art. 279 n.º 6 a) to e) (vigor 1900-01-01). When the harm is "danos substanciais": significant or
lasting in a) and b), always in c), significant in d) and e). -/
def DanoAmbiental.substancial : DanoAmbiental → Bool
  | .integridadeEBemEstar s d => s || d
  | .impedeUtilizacaoDeComponente s d => s || d
  | .disseminaMicrorganismoOuSubstancia => true
  | .conservacaoDeEspeciesOuHabitats s => s
  | .qualidadeDeComponente s => s

/-- Source: DL 48/1995 [corpo] art. 279 n.ºs 1, 2 and 7 (vigor 1900-01-01). The conducts. -/
inductive Acto279
  /-- n.º 1: causes noise pollution, pollutes air, water or soil, or degrades their qualities in any way -/
  | poluir
  /-- n.º 2 a): ionizing materials or radiation into air, soil or water; b): waste operations, including aftercare of disposal
  sites and dealers and brokers; c): installation with a dangerous activity or dangerous substances or mixtures; d): nuclear
  materials or other dangerous radioactive substances -/
  | actividadeDoN2

/-- Source: DL 48/1995 [corpo] art. 279 n.ºs 1 to 3, 6 and 7 (vigor 1900-01-01). Facts of a pollution case. -/
inductive Poluicao
  /-- Conduct of n.º 1 or 2. `inobservancia`: legal or regulatory provisions, or obligations imposed under them, not
  observed. `danos`: harm caused. `atingeElementosNaturais`: substantial damage was caused to the quality of air, water or
  soil, or to fauna or flora (the only damage of n.º 2). `susceptivel`: the conduct can cause substantial damage to those
  same elements (n.º 3). -/
  | conduta (inobservancia : Bool) (a : Acto279) (danos : List DanoAmbiental) (atingeElementosNaturais susceptivel : Bool)
  /-- n.º 7: discharge of polluting substances by ships, isolated or repeated -/
  | descargaPorNavio (deteriorouQualidadeDaAgua : Bool)

/-- The number of CP 279 that covers the facts: substantial damage (n.ºs 1 and 2), mere aptitude for it (n.º 3) or
discharge by ships (n.º 7). -/
inductive Tipo279 | dano | aptidao | navio
  deriving DecidableEq

/-- Source: DL 48/1995 [corpo] art. 279 n.ºs 1, 2, 3 and 7 (vigor 1900-01-01). Classification of the facts. n.ºs 1 to 3 need a
breach of provisions or obligations; n.º 7 does not mention it and needs a deterioration of the water quality. -/
def tipo279 : Poluicao → Option Tipo279
  | .conduta inobs a danos atinge suscept =>
    if !inobs then none
    else if danos.any (·.substancial) && (match a with | .poluir => true | .actividadeDoN2 => atinge) then some .dano
    else if suscept then some .aptidao
    else none
  | .descargaPorNavio det => if det then some .navio else none

/-- Penalty of each kind of pollution, as stated in the numbers cited in `pena279`. -/
def Tipo279.pena : Tipo279 → Culpa → Pena
  | .dano, .dolo | .navio, .dolo => ateAnos 5
  | .dano, .negligencia | .navio, .negligencia => ateAnosOuDias 2 360
  | .aptidao, .dolo => ateAnosOuDias 3 600
  | .aptidao, .negligencia => ateAnosOuDias 1 240

/-- Source: DL 48/1995 [corpo] art. 279 (vigor 1900-01-01). n.ºs 1, 2 and 7: up to 5 years, by negligence up to 2 years or 360
days (n.ºs 4 and 8). n.º 3: up to 3 years or 600 days, by negligence up to 1 year or 240 days (n.º 5). -/
def pena279 (p : Poluicao) (c : Culpa) : Option Pena := (tipo279 p).map (·.pena c)

/-- Source: DL 48/1995 [corpo] art. 279-A n.ºs 1 and 2 (vigor 2011-12-15). Transfer of waste, or substances that deplete the
ozone layer. -/
inductive Acto279A
  /-- n.º 1: transfer within n.º 35 of art. 2 of Regulation (CE) 1013/2006; the quantity is that of the single transfer or of
  the several transfers that appear to be linked -/
  | transferirResiduos (abrangidaPeloRegulamento quantidadeNaoNegligenciavel : Bool)
  /-- n.º 2: produces, imports, exports, places on the market or uses such substances -/
  | substanciasQueEmpobrecemOzono (inobservanciaDeNormasOuObrigacoes : Bool)

/-- Source: DL 48/1995 [corpo] art. 279-A (vigor 2011-12-15). n.º 1: up to 3 years or 600 days, by negligence up to 1 year or
fine. n.º 2: up to 1 year or 240 days, by negligence up to 6 months or 120 days (n.º 3). -/
def pena279A (a : Acto279A) (c : Culpa) : Option Pena :=
  match a with
  | .transferirResiduos reg q =>
    if reg && q then some (match c with | .dolo => ateAnosOuDias 3 600 | .negligencia => ateAnosOuMulta 1) else none
  | .substanciasQueEmpobrecemOzono inobs =>
    if inobs then some (match c with | .dolo => ateAnosOuDias 1 240 | .negligencia => ateMesesOuDias 6 120) else none

/-- Source: DL 48/1995 [corpo] art. 90-B n.ºs 1 to 3 (vigor 2022-03-21). Fine days for a legal person: the same days where the
natural person faces a fine, alone or as an alternative; otherwise 10 days for each month of prison. -/
def multaPessoaColetiva : Pena → Nat × Nat
  | .multa lo hi => (lo, hi)
  | .prisao f => match f.fine with
    | some d => d
    | none => (f.lo * 10 / mo 1, f.hi * 10 / mo 1)

/-- Finding (CP 279 with 90-B). For a legal person, the intentional pollution of n.ºs 1, 2 or 7 and the conduct of n.º 3,
which only could cause damage, have the same frame of 10 to 600 fine days, although n.º 3 is the lighter crime for
natural persons. -/
theorem poluicao_pessoa_coletiva (t : Tipo279) :
    multaPessoaColetiva (t.pena .dolo) = (10, 600) ∧
      (Tipo279.aptidao.pena .dolo).maxPrisao < (Tipo279.dano.pena .dolo).maxPrisao := by
  cases t <;> decide

/-! ## CP 280 — pollution with common danger -/

/-- Source: DL 48/1995 [corpo] art. 280 (vigor 1900-01-01). Goods protected: life, physical integrity, other people's property
of high value, cultural or historical monuments. -/
def bem280 : Bem → Bool
  | .monumentoCulturalOuHistorico => true
  | b => bemPessoasOuPatrimonio b

/-- Source: DL 48/1995 [corpo] art. 280 (vigor 1900-01-01). Danger created through a conduct of n.ºs 1, 2 or 7 of art. 279:
a) 1 to 8 years if conduct and danger are intentional; b) up to 6 years if the conduct is intentional and the danger
negligent. Negligent conduct is not covered. -/
def pena280 (p : Poluicao) (conduta : Culpa) (ps : List Perigo) : Option Pena :=
  tresGraus (deAnos 1 8) (ateAnos 6) none (tipo279 p == some .dano || tipo279 p == some .navio) conduta
    (culpaPerigo bem280 ps)

/-! ## CP 281 to 284 — animals and plants, food and medicines, disease, refusal by a doctor -/

/-- Source: DL 48/1995 [corpo] art. 281 n.º 1 a) and b) (vigor 1900-01-01). The conducts. -/
inductive Acto281
  /-- a): spreads a harmful disease, pest, plant or animal -/
  | difundirDoencaPragaPlantaOuAnimal
  /-- b): handles, makes, imports, stores, offers for sale or circulates food or fodder -/
  | alimentosOuForragens (destinadosAAnimaisDomesticosAlheios : Bool)

/-- Source: DL 48/1995 [corpo] art. 281 n.º 1 (vigor 1900-01-01). Danger of damage to a considerable number of other people's
animals, domestic or useful to man, or to other people's crops, plantations or forests. -/
def bem281 : Bem → Bool
  | .animaisAlheios n => n
  | .culturasPlantacoesOuFlorestasAlheias => true
  | _ => false

/-- Source: DL 48/1995 [corpo] art. 281 (vigor 1900-01-01). n.º 1: up to 2 years or fine; n.º 2 (danger by negligence): up to 1
year or 240 days; n.º 3 (conduct by negligence): up to 6 months or 120 days. -/
def pena281 (a : Acto281) (conduta : Culpa) (ps : List Perigo) : Option Pena :=
  tresGraus (ateAnosOuMulta 2) (ateAnosOuDias 1 240) (some (ateMesesOuDias 6 120))
    (match a with | .alimentosOuForragens d => d | _ => true) conduta (culpaPerigo bem281 ps)

/-- Source: DL 48/1995 [corpo] art. 282 n.º 1 a) and b) (vigor 1900-01-01). The conducts on substances meant for consumption by
others, to be eaten, chewed or drunk, or for medicinal or surgical purposes. -/
inductive Acto282
  /-- a): in the use, production, preparation, manufacture, packaging, transport, treatment or other activity on them,
  corrupts, falsifies or alters them, reduces their nutritive or therapeutic value or adds ingredients -/
  | corromperOuAlterar
  /-- b): imports, conceals, sells, offers or stores for sale, or otherwise delivers to others' consumption: substances
  treated as in a), used after their expiry date, or spoiled by time or exposure -/
  | entregarAoConsumo (objectoDasActividadesDaAlineaA foraDoPrazoDeValidade avariadasOuCorruptas : Bool)

/-- Source: DL 48/1995 [corpo] art. 282 n.º 1 (vigor 1900-01-01). Only life and physical integrity; property does not count. -/
def bem282 : Bem → Bool
  | .vida | .integridadeFisica _ => true
  | _ => false

/-- Source: DL 48/1995 [corpo] art. 282 (vigor 1900-01-01). n.º 1: 1 to 8 years; n.º 2 (danger by negligence): up to 5 years;
n.º 3 (conduct by negligence): up to 3 years or fine. -/
def pena282 (a : Acto282) (conduta : Culpa) (ps : List Perigo) : Option Pena :=
  tresGraus (deAnos 1 8) (ateAnos 5) (some (ateAnosOuMulta 3))
    (match a with | .corromperOuAlterar => true | .entregarAoConsumo x y z => x || y || z) conduta (culpaPerigo bem282 ps)

/-- Source: DL 48/1995 [corpo] art. 283 n.º 1 a) to c) (vigor 1900-01-01). The conducts. -/
inductive Acto283
  /-- a) -/
  | propagarDoenca (contagiosa : Bool)
  /-- b): supplies inexact data or results; `qualidade`: doctor or doctor's employee, nurse or laboratory employee, or person
  legally authorized to make a diagnostic or treatment record -/
  | dadosOuResultadosInexactos (qualidade : Bool)
  /-- c): supplies medicines contrary to the prescription; `qualidade`: pharmacist or pharmacy employee -/
  | medicamentosEmDesacordoComReceita (qualidade : Bool)

/-- Source: DL 48/1995 [corpo] art. 283 n.º 1 (vigor 1900-01-01). Danger to life, or serious danger to physical integrity. -/
def bem283 : Bem → Bool
  | .vida => true
  | .integridadeFisica grave => grave
  | _ => false

/-- Source: DL 48/1995 [corpo] art. 283 (vigor 1900-01-01). n.º 1: 1 to 8 years; n.º 2 (danger by negligence): up to 5 years;
n.º 3 (conduct by negligence): up to 3 years or fine. -/
def pena283 (a : Acto283) (conduta : Culpa) (ps : List Perigo) : Option Pena :=
  tresGraus (deAnos 1 8) (ateAnos 5) (some (ateAnosOuMulta 3))
    (match a with
      | .propagarDoenca c => c
      | .dadosOuResultadosInexactos q => q
      | .medicamentosEmDesacordoComReceita q => q) conduta (culpaPerigo bem283 ps)

/-- Source: DL 48/1995 [corpo] art. 284 (vigor 1900-01-01). A doctor who refuses the help of the profession when there is danger
to another person's life or serious danger to physical integrity that cannot be removed otherwise: up to 5 years. -/
def pena284 (medico recusouAuxilio perigoParaAVida perigoGraveParaAIntegridade removivelDeOutraManeira : Bool) (c : Culpa) :
    Option Pena :=
  soDolo (medico && recusouAuxilio && (perigoParaAVida || perigoGraveParaAIntegridade) && !removivelDeOutraManeira) c
    (ateAnos 5)

/-! ## CP 285 — aggravation by the result -/

/-- The articles of the chapter on crimes of common danger that define crimes. -/
inductive Artigo
  | a272 | a273 | a274 | a275 | a276 | a277 | a278 | a278A | a279 | a279A | a280 | a281 | a282 | a283 | a284
  deriving DecidableEq

/-- Source: DL 48/1995 [corpo] art. 285 (vigor 1900-01-01). The crimes it covers: arts. 272 to 274, 277, 280 and 282 to 284. -/
def agravavelPeloResultado : Artigo → Bool
  | .a272 | .a273 | .a274 | .a277 | .a280 | .a282 | .a283 | .a284 => true
  | _ => false

/-- One third more on both limits of a penalty. -/
def Pena.maisUmTerco : Pena → Pena
  | .prisao f => .prisao (agg3 f)
  | .multa lo hi => .multa (lo * 4 / 3) (hi * 4 / 3)

/-- Source: DL 48/1995 [corpo] art. 285 (vigor 1900-01-01). If one of those crimes results in the death of another person or in
serious injury, the penalty of the case is raised by one third in its minimum and maximum. `imputavel`: the result is
attributable to the agent at least by negligence (CP 18). -/
def pena285 (a : Artigo) (p : Pena) (morteDeOutrem ofensaGraveDeOutrem imputavel : Bool) : Pena :=
  if agravavelPeloResultado a && (morteDeOutrem || ofensaGraveDeOutrem) && imputavel then p.maisUmTerco else p

/-- When negligent conduct is punished at all, the frame is the third one. -/
theorem tresGraus_negligente {p1 p2 p3 p : Pena} {t : Bool} {q : Option Culpa}
    (h : tresGraus p1 p2 (some p3) t .negligencia q = some p) : p = p3 := by
  cases t <;> rcases q with _ | (_ | _) <;> simp_all [tresGraus]

/-- With death as the result, negligent conduct under CP 277, 282 or 283 is punished with up to 4 years or a fine, while
grossly negligent homicide (CP 137 n.º 2) is up to 5 years with no fine: the special aggravation is the lighter of the two,
so applying it alone would favour the agent. -/
theorem negligencia_grosseira_vs_137 :
    (∀ a ps p, pena277 a .negligencia ps = some p →
      (pena285 .a277 p true false true).maxPrisao = yr 4 ∧ (pena285 .a277 p true false true).maxMulta = some 480) ∧
    (∀ a ps p, pena282 a .negligencia ps = some p →
      (pena285 .a282 p true false true).maxPrisao = yr 4 ∧ (pena285 .a282 p true false true).maxMulta = some 480) ∧
    (∀ a ps p, pena283 a .negligencia ps = some p →
      (pena285 .a283 p true false true).maxPrisao = yr 4 ∧ (pena285 .a283 p true false true).maxMulta = some 480) ∧
    yr 4 < p137_2.f.hi ∧ p137_2.f.fine = none := by
  refine ⟨?_, ?_, ?_, by decide, by decide⟩ <;> intro a ps p h <;>
    (obtain rfl := tresGraus_negligente h; decide)

/-- Pollution by negligence never falls under CP 280, whatever the danger, and the crime of CP 279 is not on the list of
CP 285, so a death resulting from it does not raise the penalty (homicide by negligence remains a separate crime). -/
theorem poluicao_negligente_sem_agravacao (x : Poluicao) (ps : List Perigo) (p : Pena) (g i : Bool) :
    pena280 x .negligencia ps = none ∧ pena285 .a279 p true g i = p := by
  constructor
  · unfold pena280 tresGraus
    split <;> (try split) <;> simp_all
  · simp [pena285, agravavelPeloResultado]

/-- Even aggravated by the result, no forest fire exceeds 16 years. -/
theorem florestal_max_16 (f : FogoFlorestal) (p : Pena) (h : pena274 f = some p) (m g i : Bool) :
    (pena285 .a274 p m g i).maxPrisao ≤ yr 16 := by
  unfold pena274 at h
  simp only at h
  repeat' split at h
  all_goals first
    | simp at h
      done
    | (simp only [Option.some.injEq] at h; subst h; cases m <;> cases g <;> cases i <;> decide)

/-- So in the indeterminate penalty of CP 274-A n.º 5 the ceiling of 25 years never operates: the maximum is always the
deserved prison plus the full 2 or 4 years. -/
theorem pri_limite_25_inerte (f : FogoFlorestal) (p : Pena) (h : pena274 f = some p) (m g i primeira : Bool)
    (concreta : Nat) (hc : concreta ≤ (pena285 .a274 p m g i).maxPrisao) :
    (limitesIndeterminada concreta primeira).2 = concreta + if primeira then yr 2 else yr 4 := by
  have := florestal_max_16 f p h m g i
  cases primeira <;> simp [limitesIndeterminada, absCap, yr] at * <;> omega

end Law.Acts.DL_48_1995.P005
