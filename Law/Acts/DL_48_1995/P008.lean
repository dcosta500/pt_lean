import Law.Penal.Especial

/-!
# Código Penal (DL 48/1995), arts. 355–385: crimes against public authority, justice and public functions

## Articles formalized
355 to 361, 363 to 366, 368, 368-A, 369 to 371, 378, 380 to 382, 382-A, 383 to 385 (all 24 of the batch).
Arts. 362, 367, 372–377 and 379 are outside the batch (367, 372–375 and 379 are in `Law.Penal.Especial`).

## Modelling choices and readings
* Each article is a function from the facts of the offence to the applicable penalty frame (`none` = not punished by
  that article). Frames, units (`mo`, `yr`: 1/60 of a month) and the operators "+1/3" (`agg3`) and special attenuation
  (`att`, art. 73) come from `Law.Penal.Especial`. "Prisão até X" starts at the general minimum of 1 month (art. 41
  n.º 1); "multa" without limits is 10 to 360 days and "multa até N" starts at 10 days (art. 47 n.º 1).
* Facts left to judgment ("ilegitimamente", "sem justa causa", "conscientemente") are named `Bool` inputs. Intent is
  required throughout (art. 13) and is not repeated as an input, except where the article names a specific intent or
  knowledge, or punishes gross negligence (369 n.º 5).
* "Se pena mais grave lhe não couber por força de outra disposição legal" (355, 363, 382) is the input
  `penaMaisGravePorOutraLei`: the article then yields no penalty of its own.
* 359 n.º 2: "na mesma pena" carries the penalty of n.º 1, not its requirement of oath and warning, which n.º 1 states
  only for the "depoimento de parte".
* 360 n.º 3 refers to "o facto referido no n.º 1", so a refusal (n.º 2) after oath stays in the n.º 1 frame.
* 361 n.º 1: "+1/3 nos seus limites mínimo e máximo" is applied to prison and to the fine (fractional days floored).
  When n.º 2 applies its own frame replaces that of n.º 1.
* 364 names arts. 359, 360 and 363. The penalties raised by 361 n.º 1 are still those of 359 and 360, so they are
  treated as covered; the autonomous frame of 361 n.º 2 is not named and is treated as not covered. The optional
  discharge also needs the three requirements of art. 74 n.º 1 (art. 74 n.º 3).
* 365 n.º 4 and 361 n.º 2 are read as applying to every conduct described in the preceding numbers.
* 368 requires conduct within art. 367 n.ºs 1 or 2, given as an input. It does not say whether the cap of 367 n.º 3 or
  the exemptions of 367 n.º 5 carry over; they are not applied here.
* 368-A n.º 2: "bens obtidos através dos bens referidos no número anterior" is literally one step. Whether goods two or
  more steps away are covered is the parameter `emCadeia` (`cadeia_leituras` gives the cases that differ). The wide
  words "provenientes" (n.º 1) and "direta ou indiretamente" (n.º 3) support the wider reading.
* 368-A n.º 8: the requirement of professional activity is attached to the listed entities, not to the habitual agent;
  "agravada em um terço" is applied to both limits. The n.º 12 limit is on the concrete penalty.

## Findings
* Art. 360: giving false evidence after oath and warning (n.º 3, the aggravated form) has lower minimum limits than the
  same fact without oath (n.º 1): 1 month instead of 6 months of prison, and 10 instead of 60 days of fine, because
  n.º 3 says only "prisão até 5 anos ou de multa até 600 dias" (`juramento_baixa_minimos`, `juramento_nao_domina`). The
  +1/3 of art. 361 n.º 1 keeps the inversion (`inversao_persiste_agravada`), and a witness who refuses to testify keeps
  the 6-month minimum (`recusa_minimo_superior`). It depends on reading "até" as starting at the general minimum of
  arts. 41 and 47; the courts could avoid it only by reading the n.º 1 minimum into n.º 3.

## Left out
Concrete sentencing, attempt, concurrence, retraction (art. 362), the concept of "funcionário" (art. 386, an input here)
and the content of the offences to which art. 368-A n.º 1 refers.
-/

namespace Law.Acts.DL_48_1995.P008

open Law.Penal.Especial

/-! ## Seals, seized goods, public notices, usurpation of functions (355–358) -/

/-- What art. 355 protects. -/
inductive Objeto355
  /-- "documento ou outro objeto móvel" subject to public power. -/
  | documentoOuMovel (sujeitoAoPoderPublico : Bool)
  /-- "coisa ou animal que tiverem sido arrestados, apreendidos ou objeto de providência cautelar". -/
  | coisaOuAnimal (arrestado apreendido providenciaCautelar : Bool)

/-- Whether the object is one protected by art. 355. -/
def Objeto355.protegido : Objeto355 → Bool
  | .documentoOuMovel s => s
  | .coisaOuAnimal a b c => a || b || c

/-- Source: DL 48/1995 [corpo] art. 355 (vigor 2017-05-01). Destroying, damaging or disabling (wholly or partly), or
by any means removing from public power, a protected object: prison up to 5 years, unless another provision gives a
heavier penalty. -/
def pena355 (o : Objeto355) (destroiDanificaOuInutiliza subtraiAoPoderPublico penaMaisGravePorOutraLei : Bool) :
    Option Frame :=
  if o.protegido && (destroiDanificaOuInutiliza || subtraiAoPoderPublico) && !penaMaisGravePorOutraLei then
    some (upTo (yr 5)) else none

/-- Source: DL 48/1995 [corpo] art. 356 (vigor 2017-05-01). Opening, breaking or disabling (wholly or partly) marks or
seals legitimately affixed by a competent official, to identify or keep inviolable a thing or animal or to certify its
arrest, seizure or precautionary measure: prison up to 2 years or fine up to 240 days. -/
def pena356 (abreRompeOuInutiliza apostosLegitimamentePorFuncionarioCompetente paraIdentificarOuManterInviolavel
    paraCertificarArrestoApreensaoOuProvidencia : Bool) : Option Frame :=
  if abreRompeOuInutiliza && apostosLegitimamentePorFuncionarioCompetente &&
      (paraIdentificarOuManterInviolavel || paraCertificarArrestoApreensaoOuProvidencia) then
    some (upToF (yr 2) 240) else none

/-- Source: DL 48/1995 [corpo] art. 357 (vigor 1995-10-01). Tearing off, destroying, damaging, altering or by any means
preventing knowledge of a notice posted by a competent official: prison up to 1 year or fine up to 120 days. -/
def pena357 (afixadoPorFuncionarioCompetente arrancaDestroiDanificaOuAltera impedeQueSeConheca : Bool) :
    Option Frame :=
  if afixadoPorFuncionarioCompetente && (arrancaDestroiDanificaOuAltera || impedeQueSeConheca) then
    some (upToF (yr 1) 120) else none

/-- The three conducts of art. 358. -/
inductive Usurpacao
  /-- a) acting as an official, military command or public security force. -/
  | funcoesPublicas (autorizado arrogaSeQualidade : Bool)
  /-- b) practising a regulated profession, or an act proper to it. -/
  | profissao (leiExigeTituloOuCondicoes arrogaSePossuirOuPreencher possuiTituloEPreencheCondicoes : Bool)
  /-- c) continuing in public functions after official notice of dismissal or suspension. -/
  | continuacao (notificadoOficialmenteDemissaoOuSuspensao : Bool)

/-- Source: DL 48/1995 [corpo] art. 358 a), b), c) (vigor 1998-09-07). Usurpation of functions: prison up to 2 years or
fine up to 240 days. The claim to the quality or title may be express or tacit. -/
def pena358 (u : Usurpacao) : Option Frame :=
  let punido : Bool := match u with
    | .funcoesPublicas aut arr => !aut && arr
    | .profissao exige arr tem => exige && arr && !tem
    | .continuacao n => n
  if punido then some (upToF (yr 2) 240) else none

/-! ## False statements and false evidence (359–361, 363, 364) -/

/-- Who makes the statement, in art. 359. -/
inductive Declarante359
  /-- n.º 1: "depoimento de parte", on facts on which the party must testify. -/
  | parte (factosSobreQueDeveDepor ajuramentado advertido : Bool)
  /-- n.º 2, first part: assistente, civil parties and "pessoas afetadas". -/
  | assistenteParteCivilOuAfetado (emProcessoPenalOuPerdaAutonomaDeBens : Bool)
  /-- n.º 2, second part: the defendant. -/
  | arguido (sobreASuaIdentidade : Bool)
  /-- n.º 3: representative of the defendant legal person or equivalent entity, in criminal proceedings, asked about
  his own identity or that of the entity. -/
  | representantePessoaColetivaArguida (sobreIdentidade : Bool)

/-- What the declarant does. -/
inductive Resposta | verdadeira | falsa | naoResponde
  deriving DecidableEq

/-- Source: DL 48/1995 [corpo] art. 359 n.ºs 1, 2, 3 (vigor 2026-09-01). False statements: prison up to 3 years or fine.
Only the representative of a legal person (n.º 3) is punished here also for not answering. -/
def pena359 (d : Declarante359) (r : Resposta) : Option Frame :=
  let punido : Bool := match d with
    | .parte f j a => f && j && a && r == .falsa
    | .assistenteParteCivilOuAfetado p => p && r == .falsa
    | .arguido i => i && r == .falsa
    | .representantePessoaColetivaArguida i => i && (r == .falsa || r == .naoResponde)
  if punido then some (upToM (yr 3)) else none

/-- Facts of art. 360. -/
structure Factos360 where
  /-- witness, expert, technician, translator or interpreter -/
  qualidade : Bool
  /-- before a court, or an official competent to receive the statement, report, information or translation as evidence -/
  peranteTribunalOuFuncionarioCompetente : Bool
  /-- gives false testimony, report, information or translation -/
  falso : Bool
  /-- refuses to testify or to present the report, information or translation -/
  recusa : Bool
  justaCausa : Bool
  /-- after taking the oath -/
  ajuramentado : Bool
  /-- and after being warned of the criminal consequences -/
  advertido : Bool

/-- Frame of art. 360 n.º 1: prison 6 months to 3 years, or fine of at least 60 days (up to 360, art. 47 n.º 1). -/
def moldura360_1 : Frame := ⟨mo 6, yr 3, some (60, fineMaxRule)⟩
/-- Frame of art. 360 n.º 3: prison up to 5 years or fine up to 600 days. -/
def moldura360_3 : Frame := upToF (yr 5) 600

/-- Source: DL 48/1995 [corpo] art. 360 n.ºs 1, 2, 3 (vigor 1900-01-01). False testimony, expert evidence,
interpretation or translation (n.º 1), and refusal without just cause (n.º 2, same penalty); if the n.º 1 fact follows
oath and warning, the n.º 3 frame. -/
def pena360 (f : Factos360) : Option Frame :=
  if f.qualidade && f.peranteTribunalOuFuncionarioCompetente then
    if f.falso then some (if f.ajuramentado && f.advertido then moldura360_3 else moldura360_1)
    else if f.recusa && !f.justaCausa then some moldura360_1
    else none
  else none

/-- Aggravating facts of art. 361. -/
structure Agravantes361 where
  /-- n.º 1 a) -/
  intencaoLucrativa : Bool
  /-- n.º 1 b): dismissal, loss of professional position or destruction of the family or social relations of another -/
  danoProfissionalFamiliarOuSocialDeOutrem : Bool
  /-- n.º 1 c): another person is convicted, instead of the agent, of the crime the agent committed -/
  outraPessoaCondenadaEmVezDoAgente : Bool
  /-- n.º 2: someone is deprived of liberty as a result -/
  privacaoDaLiberdadeDeUmaPessoa : Bool

/-- Frame of art. 361 n.º 2. -/
def moldura361_2 : Frame := rng (yr 1) (yr 8)

/-- Source: DL 48/1995 [corpo] art. 361 n.ºs 1, 2 (vigor 1995-10-01). Penalty for a fact punished by art. 359 or 360
with frame `base`: 1 to 8 years if it causes a deprivation of liberty; otherwise both limits +1/3 in cases a) to c). -/
def pena361 (base : Frame) (a : Agravantes361) : Frame :=
  if a.privacaoDaLiberdadeDeUmaPessoa then moldura361_2
  else if a.intencaoLucrativa || a.danoProfissionalFamiliarOuSocialDeOutrem || a.outraPessoaCondenadaEmVezDoAgente then
    agg3 base
  else base

/-- Source: DL 48/1995 [corpo] art. 363 (vigor 2022-03-21). Convincing or trying to convince another, by gift or promise
of an advantage (patrimonial or not), to commit the facts of arts. 359 or 360, when these are not committed: prison up
to 2 years or fine up to 240 days, unless another provision gives a heavier penalty. -/
def pena363 (convenceOuTentaConvencer porDadivaOuPromessaDeVantagem paraFactosDos359Ou360 factosCometidos
    penaMaisGravePorOutraLei : Bool) : Option Frame :=
  if convenceOuTentaConvencer && porDadivaOuPromessaDeVantagem && paraFactosDos359Ou360 && !factosCometidos &&
      !penaMaisGravePorOutraLei then some (upToF (yr 2) 240) else none

/-- The person whom the agent of art. 364 b) wants to protect. -/
inductive Protegido364
  | proprioAgente | conjuge | adotanteOuAdotado
  /-- relative by blood or by marriage, with the degree -/
  | parenteOuAfim (grau : Nat)
  /-- person, of either sex, living with the agent in conditions analogous to those of spouses -/
  | uniaoDeFacto
  | outro

/-- Whether art. 364 b) covers the person. -/
def Protegido364.abrangido : Protegido364 → Bool
  | .parenteOuAfim g => decide (g ≤ 2)
  | .outro => false
  | _ => true

/-- Provision from which the penalty comes, for art. 364. -/
inductive Fonte364 | art359 | art360 | art363 | art361n1 | art361n2

/-- Penalties covered by art. 364: those "previstas nos artigos 359.º, 360.º e 363.º" (also when raised by 361 n.º 1, as
read here), not the autonomous frame of 361 n.º 2. -/
def Fonte364.abrangida : Fonte364 → Bool
  | .art361n2 => false
  | _ => true

/-- Grounds of art. 364: a) the falsity concerns circumstances without essential significance for the evidence in
question; b) the fact was done so that the given person would not be exposed to the danger of a penalty or security
measure. -/
structure Fundamento364 where
  circunstanciaNaoEssencialParaAProva : Bool
  paraEvitarPerigoDePenaOuMedida : Option Protegido364

/-- Whether a ground of art. 364 a) or b) is present. -/
def Fundamento364.verificado (x : Fundamento364) : Bool :=
  x.circunstanciaNaoEssencialParaAProva ||
    match x.paraEvitarPerigoDePenaOuMedida with
    | some p => p.abrangido
    | none => false

/-- Source: DL 48/1995 [corpo] art. 364 a), b) (vigor 2007-09-15). Mandatory special attenuation (art. 73) of the
penalties of arts. 359, 360 and 363. -/
def pena364 (fonte : Fonte364) (x : Fundamento364) (moldura : Frame) : Frame :=
  if fonte.abrangida && x.verificado then att moldura else moldura

/-- Source: DL 48/1995 [corpo] art. 364 (vigor 2007-09-15); art. 74 n.º 3 (vigor 2021-12-24). On the same grounds the
court *may* discharge without penalty, if unlawfulness and guilt are slight, the damage has been repaired and
prevention does not stand against it (art. 74 n.º 1 a), b), c)). -/
def podeDispensar364 (fonte : Fonte364) (x : Fundamento364)
    (ilicitudeECulpaDiminutas danoReparado semRazoesDePrevencaoContra : Bool) : Bool :=
  fonte.abrangida && x.verificado && ilicitudeECulpaDiminutas && danoReparado && semRazoesDePrevencaoContra

/-- **Finding.** Same false testimony, report, information or translation, without and with oath and warning: the oath
raises the maximum limits of prison and fine but lowers both minimum limits (6 months to 1 month, 60 days to 10). -/
theorem juramento_baixa_minimos (f : Factos360) (hq : f.qualidade = true)
    (ht : f.peranteTribunalOuFuncionarioCompetente = true) (hf : f.falso = true) :
    ∃ sem com : Frame,
      pena360 { f with ajuramentado := false, advertido := false } = some sem ∧
      pena360 { f with ajuramentado := true, advertido := true } = some com ∧
      sem.lo = mo 6 ∧ com.lo = mo 1 ∧ sem.hi < com.hi ∧
      sem.fine = some (60, 360) ∧ com.fine = some (10, 600) :=
  ⟨moldura360_1, moldura360_3, by simp [pena360, hq, ht, hf], by simp [pena360, hq, ht, hf],
    by decide, by decide, by decide, by decide, by decide⟩

/-- **Finding.** The n.º 3 frame is therefore not at least as severe as the n.º 1 frame in every limit. -/
theorem juramento_nao_domina : dominates moldura360_3 moldura360_1 = false := by decide

/-- **Finding.** The inversion of minimum limits remains whenever art. 361 applies to both facts without deprivation of
liberty; it disappears only with the autonomous frame of 361 n.º 2. -/
theorem inversao_persiste_agravada (a : Agravantes361) :
    (pena361 moldura360_3 a).lo < (pena361 moldura360_1 a).lo ↔ a.privacaoDaLiberdadeDeUmaPessoa = false := by
  obtain ⟨a, b, c, d⟩ := a
  cases a <;> cases b <;> cases c <;> cases d <;> decide

/-- **Finding.** After oath and warning, a witness who refuses without just cause faces a higher minimum than one who
lies. -/
theorem recusa_minimo_superior (f : Factos360) (hq : f.qualidade = true)
    (ht : f.peranteTribunalOuFuncionarioCompetente = true) (hj : f.justaCausa = false)
    (ho : f.ajuramentado = true) (ha : f.advertido = true) :
    ∃ recusa mentira : Frame,
      pena360 { f with falso := false, recusa := true } = some recusa ∧
      pena360 { f with falso := true, recusa := false } = some mentira ∧ mentira.lo < recusa.lo :=
  ⟨moldura360_1, moldura360_3, by simp [pena360, hq, ht, hj], by simp [pena360, hq, ht, ho, ha], by decide⟩

/-- Art. 361 n.º 2 is at least as severe, in every limit, as the +1/3 of n.º 1 on any frame of arts. 359 and 360: letting
n.º 2 replace n.º 1 never favours the agent. -/
theorem privacao_domina_agravacao :
    dominates moldura361_2 (agg3 (upToM (yr 3))) ∧ dominates moldura361_2 (agg3 moldura360_1) ∧
    dominates moldura361_2 (agg3 moldura360_3) := by decide

/-- Special attenuation (art. 364) equalises the minimum limits of the two frames of art. 360, so the inversion does not
survive it. -/
theorem atenuacao_iguala_minimos :
    (att moldura360_1).lo = (att moldura360_3).lo ∧
    (att moldura360_1).fine = some (10, 240) ∧ (att moldura360_3).fine = some (10, 400) := by decide

/-! ## False accusation and simulated crime (365, 366) -/

/-- What is falsely imputed or reported. -/
inductive Infracao | crime | contraordenacaoOuFaltaDisciplinar

/-- Facts of art. 365. -/
structure Factos365 where
  infracao : Infracao
  /-- "perante autoridade ou publicamente", by any means -/
  peranteAutoridadeOuPublicamente : Bool
  /-- denounces, or casts suspicion on, a determined person -/
  contraPessoaDeterminada : Bool
  conscienciaDaFalsidade : Bool
  /-- "com intenção de que contra ela se instaure procedimento" -/
  intencaoDeProcedimento : Bool
  /-- n.º 3: the means used is presenting, altering or distorting evidence -/
  apresentaAlteraOuDesvirtuaMeioDeProva : Bool
  /-- n.º 4 -/
  privacaoDaLiberdadeDoOfendido : Bool

/-- Source: DL 48/1995 [corpo] art. 365 n.ºs 1, 2, 3 a), 3 b), 4 (vigor 1900-01-01). False accusation: up to 3 years or
fine (crime) or up to 1 year or 120 days (administrative or disciplinary offence); with evidence tampering, up to 5 years
or up to 3 years or fine respectively; with deprivation of the victim's liberty, 1 to 8 years. -/
def pena365 (f : Factos365) : Option Frame :=
  if f.peranteAutoridadeOuPublicamente && f.contraPessoaDeterminada && f.conscienciaDaFalsidade &&
      f.intencaoDeProcedimento then
    some (if f.privacaoDaLiberdadeDoOfendido then rng (yr 1) (yr 8)
      else match f.infracao, f.apresentaAlteraOuDesvirtuaMeioDeProva with
        | .crime, false => upToM (yr 3)
        | .contraordenacaoOuFaltaDisciplinar, false => upToF (yr 1) 120
        | .crime, true => upTo (yr 5)
        | .contraordenacaoOuFaltaDisciplinar, true => upToM (yr 3))
  else none

/-- Source: DL 48/1995 [corpo] art. 365 n.º 5 (vigor 1900-01-01). The court must order public knowledge of the
conviction when the victim asks for it. The deadline modelled (end of the first-instance hearing) is the one of art. 189
n.º 1, to which n.º 5 refers ("nos termos do artigo 189.º"); art. 189 itself is not formalized here. -/
def ordenaConhecimentoPublico (condenado requeridoPeloOfendido ateEncerramentoDaAudienciaEm1aInstancia : Bool) : Bool :=
  condenado && requeridoPeloOfendido && ateEncerramentoDaAudienciaEm1aInstancia

/-- Each aggravating fact of art. 365 (evidence tampering, deprivation of liberty, imputing a crime rather than a lesser
offence) gives a frame at least as severe in every limit: unlike art. 360, no inversion. -/
theorem denuncia_sem_inversao (f : Factos365) (p q : Frame) (h : pena365 f = some p) :
    (pena365 { f with apresentaAlteraOuDesvirtuaMeioDeProva := true } = some q → dominates q p) ∧
    (pena365 { f with privacaoDaLiberdadeDoOfendido := true } = some q → dominates q p) ∧
    (pena365 { f with infracao := .crime } = some q → dominates q p) := by
  obtain ⟨i, a, b, c, d, e, g⟩ := f
  cases a <;> cases b <;> cases c <;> cases d <;> simp [pena365] at h
  cases i <;> cases e <;> cases g <;> subst h <;>
    refine ⟨?_, ?_, ?_⟩ <;> intro hq <;> simp [pena365] at hq <;> subst hq <;> decide

/-- A penalty that may be a fine only. -/
inductive Pena
  /-- prison, with or without an alternative fine -/
  | prisao (f : Frame)
  /-- fine only, in days -/
  | soMulta (min max : Nat)
  deriving DecidableEq

/-- Source: DL 48/1995 [corpo] art. 366 n.ºs 1, 2 (vigor 1900-01-01). Reporting to the competent authority, or making it
suspect, an offence known not to have happened, without imputing it to a determined person: prison up to 1 year or fine
up to 120 days (crime); fine up to 60 days only (administrative or disciplinary offence). -/
def pena366 (i : Infracao) (denunciaOuCriaSuspeitaAAutoridadeCompetente imputaAPessoaDeterminada
    sabeQueNaoSeVerificou : Bool) : Option Pena :=
  if denunciaOuCriaSuspeitaAAutoridadeCompetente && !imputaAPessoaDeterminada && sabeQueNaoSeVerificou then
    some (match i with
      | .crime => .prisao (upToF (yr 1) 120)
      | .contraordenacaoOuFaltaDisciplinar => .soMulta fineMin 60)
  else none

/-! ## Personal favouring by an official (368) -/

/-- Source: DL 48/1995 [corpo] art. 368 (vigor 1900-01-01). The favouring of art. 367 (n.º 1 or 2), done by an official who
intervenes or is competent to intervene in the proceedings, or by whoever is competent to order the execution of the
penalty or security measure or is charged with executing it: prison up to 5 years (no fine alternative). -/
def pena368 (favorecimentoDoArt367 funcionarioIntervemOuCompetenteNoProcesso competenteParaOrdenarExecucao
    incumbidoDeExecutar : Bool) : Option Frame :=
  if favorecimentoDoArt367 &&
      (funcionarioIntervemOuCompetenteNoProcesso || competenteParaOrdenarExecucao || incumbidoDeExecutar) then
    some (upTo (yr 5)) else none

/-! ## Money laundering (368-A) -/

/-- Source: DL 48/1995 [corpo] art. 368-A n.º 1 a) to n) (vigor 2025-12-24). Predicate offences that count whatever their
penalty. -/
inductive CrimeCatalogo
  -- a)
  | lenocinio | abusoSexualDeCriancas | abusoSexualDeMenoresDependentes | pornografiaDeMenores
  -- b) ("moeda" includes "títulos equiparados")
  | burlaInformaticaENasComunicacoes | extorsao | abusoDeCartaoDeGarantiaOuDadosDePagamento | contrafacaoDeMoeda
  | depreciacaoDeMoedaMetalica | passagemDeMoedaFalsaDeConcertoComOFalsificador | passagemDeMoedaFalsa
  | aquisicaoDeMoedaFalsaParaCirculacao
  -- c) ("cartões" includes "outros dispositivos de pagamento")
  | falsidadeInformatica | contrafacaoDeCartoes | usoDeCartoesContrafeitos | aquisicaoDeCartoesContrafeitos
  | atosPreparatoriosDaContrafacao | aquisicaoDeCartoesObtidosPorCrimeInformatico | danoRelativoAProgramasOuDados
  | sabotagemInformatica | acessoIlegitimo | intercecaoIlegitima | reproducaoIlegitimaDeProgramaProtegido
  -- d)
  | associacaoCriminosa
  -- e)
  | infracoesTerroristas | infracoesRelacionadasComGrupoTerrorista | infracoesRelacionadasComAtividadesTerroristas
  | financiamentoDoTerrorismo
  -- f)
  | traficoDeEstupefacientes
  -- g)
  | traficoDeArmas
  -- h)
  | traficoDePessoas | auxilioAImigracaoIlegal | traficoDeOrgaosOuTecidos
  -- i)
  | danosContraANatureza | poluicao | atividadesPerigosasParaOAmbiente | perigoRelativoAAnimaisOuVegetais
  -- j)
  | contrabando | contrabandoDeCirculacao | contrabandoDeMercadoriasCondicionadasEmEmbarcacoes | fraudeFiscal
  | fraudeContraASegurancaSocial
  -- k)
  | traficoDeInfluencia | recebimentoIndevidoDeVantagem | corrupcao | peculato | participacaoEconomicaEmNegocio
  | administracaoDanosaNoSetorPublico | fraudeNaObtencaoDeSubsidioOuCredito | desvioDeSubsidioOuCredito
  | corrupcaoNoComercioInternacionalOuSetorPrivado
  -- l)
  | abusoDeInformacaoPrivilegiada | manipulacaoDeMercado
  -- m)
  | violacaoDoExclusivoDaPatenteModeloOuTopografia | violacaoDeDireitosSobreDesenhosOuModelos
  | contrafacaoImitacaoEUsoIlegalDeMarca | vendaOuOcultacaoDeProdutos | fraudeSobreMercadorias
  -- n) art. 28 of Lei 97/2017
  | violacaoDeMedidasRestritivas
  deriving DecidableEq

/-- A typical unlawful fact: limits of its prison penalty (1/60 month; 0 and 0 if it has none) and its place in the
catalogue, if any. -/
structure FactoIlicito where
  minPrisao : Nat
  maxPrisao : Nat
  catalogo : Option CrimeCatalogo

/-- Source: DL 48/1995 [corpo] art. 368-A n.º 1 (vigor 2025-12-24). Facts whose proceeds are "vantagens": minimum above
six months, or maximum above five years, or, whatever the penalty, a catalogue offence. Any form of participation. -/
def precedente (x : FactoIlicito) : Bool :=
  decide (mo 6 < x.minPrisao) || decide (yr 5 < x.maxPrisao) || x.catalogo.isSome

/-- Where goods come from: directly from a fact, or obtained through other goods. -/
inductive Bem
  | provenienteDe (x : FactoIlicito)
  | obtidoAtravesDe (b : Bem)

/-- Source: DL 48/1995 [corpo] art. 368-A n.ºs 1, 2 (vigor 2025-12-24). Whether goods are "vantagens". `emCadeia` chooses
the reading of n.º 2: `false`, only goods obtained through goods of n.º 1 (literal); `true`, at any number of steps. -/
def vantagem (emCadeia : Bool) : Bem → Bool
  | .provenienteDe x => precedente x
  | .obtidoAtravesDe (.provenienteDe x) => precedente x
  | .obtidoAtravesDe b => emCadeia && vantagem emCadeia b

/-- What the agent does with the advantages. -/
structure Conduta368A where
  /-- n.º 3: converts or transfers them, or assists or facilitates an operation of conversion or transfer; they may have
  been obtained by the agent or by another, directly or indirectly -/
  converteTransfereAuxiliaOuFacilita : Bool
  /-- n.º 3: with the aim of disguising the unlawful origin -/
  fimDeDissimularOrigem : Bool
  /-- n.º 3: or of keeping the author of, or participant in, those offences from prosecution or a criminal sanction -/
  fimDeEvitarPerseguicaoOuReacaoCriminal : Bool
  /-- n.º 4: hides or disguises the true nature, origin, location, disposition, movement or ownership of the advantages,
  or the rights over them -/
  ocultaOuDissimulaNaturezaOrigemOuTitularidade : Bool
  /-- n.º 5: acquires, holds or uses them -/
  adquireDetemOuUtiliza : Bool
  /-- n.º 5: knowing that quality at the moment of acquisition or at the start of the holding or use -/
  conhecimentoNoMomentoInicial : Bool
  /-- n.º 5: the agent is the author of the predicate fact -/
  autorDoFactoPrecedente : Bool

/-- Circumstances of the predicate fact dealt with in n.ºs 6 and 7. -/
structure Circunstancias368A where
  /-- n.º 6: place of the facts or identity of the authors unknown: irrelevant -/
  localOuAutoresIgnorados : Bool
  /-- n.º 7: proceedings for the predicate fact depend on a complaint that was not made: irrelevant -/
  faltaQueixa : Bool
  /-- n.º 6: committed outside national territory -/
  foraDoTerritorioNacional : Bool
  /-- n.º 6: lawful under the law of that place -/
  licitoNoLocal : Bool
  /-- n.º 6: Portuguese law applies under art. 5 -/
  leiPortuguesaAplicavelArt5 : Bool

/-- Source: DL 48/1995 [corpo] art. 368-A n.ºs 6, 7 (vigor 2025-12-24). Punishment is excluded only when the predicate
fact took place abroad, is lawful there, and Portuguese law does not apply to it under art. 5. -/
def exclui368A (c : Circunstancias368A) : Bool :=
  c.foraDoTerritorioNacional && c.licitoNoLocal && !c.leiPortuguesaAplicavelArt5

/-- Source: DL 48/1995 [corpo] art. 368-A n.ºs 3, 4, 5 (vigor 2025-12-24). Whether the conduct is one of the three. -/
def conduta368A (c : Conduta368A) : Bool :=
  (c.converteTransfereAuxiliaOuFacilita && (c.fimDeDissimularOrigem || c.fimDeEvitarPerseguicaoOuReacaoCriminal)) ||
  c.ocultaOuDissimulaNaturezaOrigemOuTitularidade ||
  (c.adquireDetemOuUtiliza && c.conhecimentoNoMomentoInicial && !c.autorDoFactoPrecedente)

/-- Source: DL 48/1995 [corpo] art. 368-A n.ºs 3 to 5, 8 (vigor 2025-12-24). Laundering: prison up to 12 years, +1/3 if the
agent acts habitually, or is an entity of arts. 3 or 4 of Lei 83/2017 and commits the offence in its professional
activity. -/
def pena368A (emCadeia : Bool) (b : Bem) (c : Conduta368A) (circ : Circunstancias368A)
    (habitual entidadeArts3ou4Lei83_2017 noExercicioProfissional : Bool) : Option Frame :=
  if vantagem emCadeia b && conduta368A c && !exclui368A circ then
    some (if habitual || (entidadeArts3ou4Lei83_2017 && noExercicioProfissional) then agg3 (upTo (yr 12))
      else upTo (yr 12))
  else none

/-- Extent of the repair of the damage caused to the victim of the predicate fact. -/
inductive Reparacao | nenhuma | parcial | integral
  deriving DecidableEq

/-- Whether special attenuation is excluded, left to the court, or mandatory. -/
inductive Atenuacao | nao | facultativa | obrigatoria
  deriving DecidableEq

/-- Source: DL 48/1995 [corpo] art. 368-A n.ºs 9, 10, 11 (vigor 2025-12-24). Full repair, without unlawful damage to a
third party and before the first-instance trial hearing begins: attenuation is mandatory. Partial repair under the same
requirements, or concrete help in gathering decisive evidence to identify or capture those responsible for the predicate
facts: attenuation is optional. -/
def atenuacao368A (r : Reparacao) (danoIlegitimoDeTerceiro ateInicioDaAudienciaEm1aInstancia
    auxiliaNaRecolhaDeProvasDecisivas : Bool) : Atenuacao :=
  let requisitos := !danoIlegitimoDeTerceiro && ateInicioDaAudienciaEm1aInstancia
  if requisitos && r == .integral then .obrigatoria
  else if (requisitos && r == .parcial) || auxiliaNaRecolhaDeProvasDecisivas then .facultativa
  else .nao

/-- Highest of the maximum penalties of the predicate facts. -/
def maisElevada : List FactoIlicito → Nat
  | [] => 0
  | x :: xs => max x.maxPrisao (maisElevada xs)

/-- Source: DL 48/1995 [corpo] art. 368-A n.º 12 (vigor 2025-12-24). Highest concrete penalty that can be applied within
frame `m`: it cannot exceed the maximum limit of the heaviest penalty provided for the predicate facts. -/
def maximoConcreto368A (m : Frame) (precedentes : List FactoIlicito) : Nat := min m.hi (maisElevada precedentes)

/-- The two readings of n.º 2 differ exactly for goods two or more steps away from a predicate fact. -/
theorem cadeia_leituras (x : FactoIlicito) (h : precedente x = true) :
    vantagem false (.provenienteDe x) = true ∧ vantagem false (.obtidoAtravesDe (.provenienteDe x)) = true ∧
    ∀ b, (vantagem true (.obtidoAtravesDe (.obtidoAtravesDe b)) = vantagem true (.obtidoAtravesDe b)) ∧
      vantagem false (.obtidoAtravesDe (.obtidoAtravesDe b)) = false := by
  refine ⟨h, h, fun b => ⟨?_, ?_⟩⟩ <;> simp [vantagem]

/-- The general clause of n.º 1 and a 5-year maximum: outside the catalogue, a fact punished with up to 5 years counts
exactly when its minimum is above six months. So "até 5 anos" (e.g. arts. 355, 368) does not count, "1 a 5 anos" does. -/
theorem precedente_max5 (lo : Nat) : precedente ⟨lo, yr 5, none⟩ = true ↔ mo 6 < lo := by
  simp [precedente]

/-- Interplay of n.ºs 8 and 12: the aggravation raises the highest penalty that can be applied exactly when some predicate
fact is punished with more than 12 years. -/
theorem agravacao_inerte_iff (ps : List FactoIlicito) :
    maximoConcreto368A (agg3 (upTo (yr 12))) ps = maximoConcreto368A (upTo (yr 12)) ps ↔ maisElevada ps ≤ yr 12 := by
  simp only [maximoConcreto368A, agg3, upTo, yr]; omega

/-! ## Denial of justice, lawyers, secrecy of justice (369–371) -/

/-- Source: DL 48/1995 [corpo] art. 369 n.ºs 1, 2, 3 (vigor 1900-01-01). An official who, in an inquiry or in judicial,
administrative-offence or disciplinary proceedings, consciously and against the law promotes or not, conducts, decides or
not, or performs an act of the powers of the post: up to 2 years or fine up to 120 days; with intent to harm or benefit
someone, up to 5 years; if in that case someone is deprived of liberty, 1 to 8 years. -/
def pena369 (funcionario noAmbitoDoProcesso conscientementeEContraDireito intencaoDePrejudicarOuBeneficiar
    resultaPrivacaoDaLiberdade : Bool) : Option Frame :=
  if funcionario && noAmbitoDoProcesso && conscientementeEContraDireito then
    some (if intencaoDePrejudicarOuBeneficiar then
        (if resultaPrivacaoDaLiberdade then rng (yr 1) (yr 8) else upTo (yr 5))
      else upToF (yr 2) 120)
  else none

/-- Degree of fault for art. 369 n.ºs 4 and 5. -/
inductive Culpa | dolo | negligenciaGrosseira | outraNegligencia

/-- Source: DL 48/1995 [corpo] art. 369 n.ºs 4, 5 (vigor 1900-01-01). A competent official who orders or executes a measure
depriving of liberty unlawfully, or fails to order or execute it as the law requires: 1 to 8 years; with gross negligence,
up to 2 years or fine. -/
def pena369Medida (funcionarioCompetente ordenaOuExecutaIlegalmente omiteOrdenarOuExecutarNosTermosDaLei : Bool)
    (c : Culpa) : Option Frame :=
  if funcionarioCompetente && (ordenaOuExecutaIlegalmente || omiteOrdenarOuExecutarNosTermosDaLei) then
    match c with
    | .dolo => some (rng (yr 1) (yr 8))
    | .negligenciaGrosseira => some (upToM (yr 2))
    | .outraNegligencia => none
  else none

/-- Source: DL 48/1995 [corpo] art. 370 n.ºs 1, 2 (vigor 1900-01-01). A lawyer or solicitador who intentionally harms the
case entrusted to him, or who in the same case acts for persons with conflicting interests intending to benefit or harm
one of them: prison up to 3 years or fine. -/
def pena370 (advogadoOuSolicitador prejudicaIntencionalmenteCausaEntregue
    patrocinaNaMesmaCausaInteressesEmConflito intencaoDeBeneficiarOuPrejudicarAlguma : Bool) : Option Frame :=
  if advogadoOuSolicitador && (prejudicaIntencionalmenteCausaEntregue ||
      (patrocinaNaMesmaCausaInteressesEmConflito && intencaoDeBeneficiarOuPrejudicarAlguma)) then
    some (upToM (yr 3)) else none

/-- The proceedings whose act is disclosed, in art. 371. -/
inductive Processo371
  /-- n.º 1: act covered by secrecy of justice, or whose course the general public may not attend. -/
  | penal (cobertoPorSegredo semAssistenciaDoPublico outraPenaNaLeiDeProcesso : Bool)
  /-- n.º 2 a): protected until the decision of the administrative authority. -/
  | contraordenacao (antesDaDecisaoAdministrativa : Bool)
  /-- n.º 2 b): protected while secrecy is legally kept. -/
  | disciplinar (segredoLegalmenteMantido : Bool)

/-- Source: DL 48/1995 [corpo] art. 371 n.ºs 1, 2 a), 2 b) (vigor 2007-09-15). Unlawfully disclosing all or part of the
content of an act, whether or not the agent had contact with the proceedings: criminal proceedings, up to 2 years or 240
days, unless the procedural law gives another penalty; administrative-offence or disciplinary proceedings, up to 6 months
or 60 days. -/
def pena371 (ilegitimamenteDaConhecimento : Bool) (p : Processo371) : Option Frame :=
  if !ilegitimamenteDaConhecimento then none else
  match p with
  | .penal s a outra => if (s || a) && !outra then some (upToF (yr 2) 240) else none
  | .contraordenacao antes => if antes then some (upToF (mo 6) 60) else none
  | .disciplinar s => if s then some (upToF (mo 6) 60) else none

/-! ## Abuse of authority and breach of duty by officials (378, 380–385) -/

/-- Source: DL 48/1995 [corpo] art. 378 (vigor 1900-01-01). An official who, abusing the powers of the post, commits the
crime of art. 190 n.º 1 (entering or staying in another's home) or violates the professional premises of someone bound to
secrecy by the nature of the activity: prison up to 3 years or fine. -/
def pena378 (funcionario abusandoDosPoderes crimeDoArt190n1 violaDomicilioProfissionalDeVinculadoASigilo : Bool) :
    Option Frame :=
  if funcionario && abusandoDosPoderes && (crimeDoArt190n1 || violaDomicilioProfissionalDeVinculadoASigilo) then
    some (upToM (yr 3)) else none

/-- Source: DL 48/1995 [corpo] art. 380 (vigor 1900-01-01). An official competent to requisition or order the use of public
force who does so to prevent the execution of a law, a regular court warrant or a legitimate order of public authority:
prison up to 2 years or fine up to 240 days. -/
def pena380 (funcionarioCompetente requisitaOuOrdenaForcaPublica
    paraImpedirExecucaoDeLeiMandadoOuOrdemLegitima : Bool) : Option Frame :=
  if funcionarioCompetente && requisitaOuOrdenaForcaPublica && paraImpedirExecucaoDeLeiMandadoOuOrdemLegitima then
    some (upToF (yr 2) 240) else none

/-- Source: DL 48/1995 [corpo] art. 381 (vigor 1900-01-01). An official who, having received a lawful request from a
competent authority for due cooperation with the administration of justice or a public service, refuses it, or without
legitimate reason does not give it: prison up to 1 year or fine up to 120 days. "Sem motivo legítimo" qualifies only the
second case. -/
def pena381 (funcionario requisicaoLegalDeAutoridadeCompetente recusaSe naoPresta motivoLegitimo : Bool) :
    Option Frame :=
  if funcionario && requisicaoLegalDeAutoridadeCompetente && (recusaSe || (naoPresta && !motivoLegitimo)) then
    some (upToF (yr 1) 120) else none

/-- Source: DL 48/1995 [corpo] art. 382 (vigor 1900-01-01). Outside the cases of the preceding articles, an official who
abuses powers or breaches duties of the post intending to obtain an unlawful benefit (for self or another) or to harm
another: prison up to 3 years or fine, unless another provision gives a heavier penalty. -/
def pena382 (funcionario casoDosArtigosAnteriores abusaDePoderesOuViolaDeveres intencaoDeBeneficioIlegitimo
    intencaoDeCausarPrejuizo penaMaisGravePorOutraLei : Bool) : Option Frame :=
  if funcionario && !casoDosArtigosAnteriores && abusaDePoderesOuViolaDeveres &&
      (intencaoDeBeneficioIlegitimo || intencaoDeCausarPrejuizo) && !penaMaisGravePorOutraLei then
    some (upToM (yr 3)) else none

/-- Source: DL 48/1995 [corpo] art. 382-A n.ºs 1, 2 (vigor 2011-03-01). An official who reports on or decides favourably a
licensing or authorisation procedure, or gives in it false information on the applicable laws or regulations, aware that
the conduct breaches planning rules: up to 3 years or fine; up to 5 years or fine if the licence concerns a public road,
REN or RAN land, public-domain property or land specially protected by law. -/
def pena382A (funcionario informaOuDecideFavoravelmente prestaInformacaoFalsaSobreNormas conscienteDaDesconformidade
    viaPublicaRenRanDominioPublicoOuTerrenoProtegido : Bool) : Option Frame :=
  if funcionario && (informaOuDecideFavoravelmente || prestaInformacaoFalsaSobreNormas) &&
      conscienteDaDesconformidade then
    some (upToM (if viaPublicaRenRanDominioPublicoOuTerrenoProtegido then yr 5 else yr 3)) else none

/-- Source: DL 48/1995 [corpo] art. 383 n.ºs 1, 2 (vigor 2007-09-15). An official who without authorisation reveals a secret
learnt or entrusted in the exercise of the functions, or whose knowledge the post made easier, intending a benefit (own
or another's) or aware of harming the public interest or third parties: up to 3 years or fine; 1 to 5 years if this
endangers another's life or physical integrity, or another's property of high value (above `50 * uc`, art. 202 a)). `uc`
and the value in the same money unit. -/
def pena383 (funcionario autorizado segredoConhecidoPelasFuncoesOuCargo revela intencaoDeBeneficio
    conscienciaDePrejuizo perigoParaVidaOuIntegridadeFisica : Bool)
    (uc valorDosBensAlheiosEmPerigo : Nat) : Option Frame :=
  if funcionario && !autorizado && segredoConhecidoPelasFuncoesOuCargo && revela &&
      (intencaoDeBeneficio || conscienciaDePrejuizo) then
    some (if perigoParaVidaOuIntegridadeFisica || elevado uc valorDosBensAlheiosEmPerigo then rng (yr 1) (yr 5)
      else upToM (yr 3))
  else none

/-- Source: DL 48/1995 [corpo] art. 383 n.º 3 (vigor 2007-09-15). Criminal proceedings for art. 383 need a report by the
entity supervising the service or a complaint by the victim. -/
def procedimento383 (participacaoDaEntidadeSuperintendente queixaDoOfendido : Bool) : Bool :=
  participacaoDaEntidadeSuperintendente || queixaDoOfendido

/-- The conducts of art. 384. "Acessível" means accessible to the agent by reason of the functions. -/
inductive Conduta384
  /-- a) suppresses or removes a letter, parcel, telegram or other communication entrusted to those services. -/
  | suprimeOuSubtrai (confiadaAosServicos acessivel : Bool)
  /-- b) opens a letter, parcel or other communication, or learns its content without opening it. -/
  | abreOuTomaConhecimento (acessivel : Bool)
  /-- c) reveals to third parties communications between determined persons, made through those services, known by reason
  of the functions. -/
  | revelaComunicacoes (conhecidasEmRazaoDasFuncoes : Bool)
  /-- d) records or reveals to a third party all or part of the content of those communications, or lets a third party
  hear or learn of them. -/
  | gravaOuRevelaConteudo
  /-- e) allows or promotes one of the facts above. -/
  | permiteOuPromove (facto : Conduta384)

/-- Whether the conduct meets the conditions of its alínea. -/
def Conduta384.tipica : Conduta384 → Bool
  | .suprimeOuSubtrai c a => c && a
  | .abreOuTomaConhecimento a => a
  | .revelaComunicacoes k => k
  | .gravaOuRevelaConteudo => true
  | .permiteOuPromove f => f.tipica

/-- Source: DL 48/1995 [corpo] art. 384 a), b), c), d), e) (vigor 1900-01-01). An official of the postal, telegraph,
telephone or telecommunications services, without due authorisation: prison 6 months to 3 years or fine of at least 60 days
(up to 360, art. 47 n.º 1). -/
def pena384 (funcionarioDosCorreiosOuTelecomunicacoes autorizado : Bool) (c : Conduta384) : Option Frame :=
  if funcionarioDosCorreiosOuTelecomunicacoes && !autorizado && c.tipica then
    some ⟨mo 6, yr 3, some (60, fineMaxRule)⟩ else none

/-- Source: DL 48/1995 [corpo] art. 385 (vigor 1900-01-01). An official who unlawfully, intending to prevent or interrupt a
public service, abandons the functions or neglects their performance: prison up to 1 year or fine up to 120 days. -/
def pena385 (funcionario ilegitimamente intencaoDeImpedirOuInterromperServicoPublico abandonaOuNegligencia : Bool) :
    Option Frame :=
  if funcionario && ilegitimamente && intencaoDeImpedirOuInterromperServicoPublico && abandonaOuNegligencia then
    some (upToF (yr 1) 120) else none

end Law.Acts.DL_48_1995.P008
