import Law.Common
import Law.Prazos.Counting
import Law.Penal.Especial

/-!
# Código Penal (DL 48/1995): arts. 199–207, 230–235, 240–252 — images and recordings, failure to help, private prosecution, torture, hate speech, family, religion

## Articles formalized
* 199 (recordings and photographs), 200 (failure to help), 201 (removal from the protection of
  Portuguese law), 207 (private prosecution of theft), 230 (disturbing auctions and tenders),
  234 (appropriation of public-sector goods), 235 (harmful management), 240 (discrimination and
  incitement to hatred), 243–245 (torture, serious torture, failure to report it), 246 (loss of
  electoral capacity), 247 (bigamy), 248 (false civil status), 249 (abduction of a minor),
  250 (maintenance), 251–252 (religion).

## Modelling choices and readings
* Each `penaN` takes the facts of the case and returns the penalty frame, or `none` when the article
  does not punish them. Frames, aggravation, attenuation and the attempt threshold come from
  `Law.Penal.Especial` (1 tick = 1/60 month; "até" starts at the 1 month and 10 days of the general
  part; aggravated fine days are rounded down, on which the Code is silent).
* Facts left to judgment ("grave necessidade", "dano importante", "modo adequado a perturbar a paz
  pública") are `Bool` inputs. Intent (`dolo`) is required by the general part and is presupposed.
* "se pena mais grave lhe não couber" (230, 243): the frames of the other provisions are an input;
  a frame is heavier if its maximum is higher, then its minimum, then if it has no fine alternative.
* 199 n.º 1 asks for lack of consent, n.º 2 for action against the will: two separate inputs.
  If both numbers of art. 197 apply, whether the two thirds are cumulated is an input. In the
  exception of art. 198, whether "quando o interesse da vítima o aconselhe" is tied to art. 193 (as
  the missing comma suggests) or stands alone is an input.
* 207 n.º 1 b): whose relatives are "mencionada na alínea a)" is an input (see Findings).
* 243 n.º 3: whether "com intenção de perturbar" governs every form of torture or only the use of
  drugs and other means is an input.
* 245, 250 n.º 1: the first day is excluded; whether an end on a Sunday or holiday is transferred
  (Código Civil, artigo 279.º e)) is an input.
* 249 n.º 2: "idade superior a 12 anos" as past the 12th birthday or as 13 completed years.
* 250: when several numbers are met, the heaviest is returned.

## Findings
* `parentes_de_quem`: 207 n.º 1 b) requires a private prosecution for a petty theft that meets the
  need "do agente ou de outra pessoa mencionada na alínea a)", but a) lists the relatives of the
  *victim*. Read to the letter, stealing food for one's own child is not covered, and stealing it
  for a child of the victim is. Reading a) as a list of kinds of relationship, to be applied to the
  agent, removes the problem. This is a drafting ambiguity that depends on the literal reading of
  "mencionada na alínea a)", not an error that survives the purposive reading.

## Observations (not claimed as errors)
* `leituras_tortura`: if the intention to disturb the will is required in every case, severe pain
  inflicted only to punish (243 n.º 1 b)) is outside the definition of n.º 3.
* `sem_tentativa`: the attempt is not punishable in any number of 199, 200, 230, 245 and
  247–252, not even in the abduction of a minor.
* `apropriacao_ou_peculato`: the +1/3 of 234 is heavier than embezzlement (375 n.º 1) only from the
  top tier of breach of trust (205 n.ºs 4 b) and 5) on.
* 248 b) names one's own civil status and the family position of another, and not the converse.

## Left out
* Arts. 236, 237, 238, 239, 241 and 242 are in the triage file: the consolidated text still prints
  them, but they were revoked in 2003 and 2004 (Lei 100/2003, Lei 31/2004), and the republication of
  the Code in Lei 59/2007 shows them as revoked.
* 243 n.º 3 is applied to both "torturar" and "tratar de forma cruel, degradante ou desumana".
-/

namespace Law.Acts.DL_48_1995.P004
open Law Law.Date Law.Prazos Law.Penal.Especial

/-! ## Common pieces -/

/-- How proceedings are opened: by the State alone, on a complaint, or with a private prosecution. -/
inductive Proc | publico | queixa | particular
  deriving DecidableEq, Repr

/-- `g` is a heavier frame than `f`: by maximum, then by minimum, then for having no fine alternative. -/
def maisGrave (g f : Frame) : Bool :=
  f.hi < g.hi || (f.hi == g.hi && (f.lo < g.lo || (f.lo == g.lo && g.fine.isNone && f.fine.isSome)))

/-- "se pena mais grave lhe não couber por força de outra disposição legal": `f` gives way when some
other applicable frame is heavier. -/
def subsidiaria (f : Frame) (outras : List Frame) : Option Frame :=
  if outras.any (maisGrave · f) then none else some f

/-! ## Art. 199: recordings and photographs -/

/-- The acts of art. 199. `aoPublico`: the words were meant for the public. Whether the words were
addressed to the agent, or the recording or image was lawfully obtained, is irrelevant. -/
inductive Ato199
  /-- n.º 1 a): record words spoken by another person. -/
  | gravar (aoPublico : Bool)
  /-- n.º 1 b): use, or let others use, such a recording. -/
  | usarGravacao (aoPublico : Bool)
  /-- n.º 2 a): photograph or film another person, even at an event lawfully attended. -/
  | fotografar
  /-- n.º 2 b): use, or let others use, such photographs or films. -/
  | usarImagem

/-- Source: DL 48/1995 [corpo] art. 199 n.ºs 1–2 (vigor 1900-01-01). Recordings need the lack of consent; images need action against the person's will. -/
def tipico199 (a : Ato199) (consentimento contraVontade : Bool) : Bool :=
  match a with
  | .gravar pub | .usarGravacao pub => !pub && !consentimento
  | .fotografar | .usarImagem => contraVontade

/-- Frame of n.º 1 ("prisão até 1 ano ou multa até 240 dias"), shared by n.º 2. -/
def base199 : Frame := upToF (yr 1) 240

/-- Source: DL 48/1995 [corpo] art. 197 n.ºs 1–2 (vigor 2023-06-01). +1/3 for acting for reward or to cause loss (`lucroOuPrejuizo`) and for dissemination by media or Internet (`difusao`); `cumula` says whether both thirds add up. -/
def agrava197 (cumula lucroOuPrejuizo difusao : Bool) (f : Frame) : Frame :=
  if lucroOuPrejuizo && difusao && cumula then agg3 (agg3 f)
  else if lucroOuPrejuizo || difusao then agg3 f else f

/-- Source: DL 48/1995 [corpo] art. 199 n.ºs 1–3 (vigor 1900-01-01). Up to 1 year or 240 days of fine, aggravated as in artigo 197.º. -/
def pena199 (a : Ato199) (consentimento contraVontade cumula lucroOuPrejuizo difusao : Bool) :
    Option Frame :=
  if tipico199 a consentimento contraVontade then
    some (agrava197 cumula lucroOuPrejuizo difusao base199) else none

/-- Source: DL 48/1995 [corpo] art. 199 n.º 3 (vigor 1900-01-01). Proceedings depend on a complaint (artigo 198.º); with `excecaoGeral` the victim's interest also lets them start without one. -/
def procedimento199 (excecaoGeral interesseDaVitima : Bool) : Proc :=
  if excecaoGeral && interesseDaVitima then .publico else .queixa

/-! ## Art. 200: failure to help -/

/-- Facts of art. 200. -/
structure Omissao where
  /-- Grave need, e.g. disaster, accident, public calamity or common danger. -/
  graveNecessidade : Bool
  perigoVida : Bool
  perigoIntegridade : Bool
  perigoLiberdade : Bool
  /-- The agent gave the necessary help in person. -/
  ajudouPessoalmente : Bool
  /-- The agent had help sent. -/
  promoveuSocorro : Bool
  /-- The situation was created by the person who does not help. -/
  criouSituacao : Bool
  /-- Grave risk to the life or physical integrity of the person who does not help. -/
  graveRiscoProprio : Bool
  /-- Help could not be demanded for another relevant reason. -/
  inexigivel : Bool

/-- Source: DL 48/1995 [corpo] art. 200 n.ºs 1–3 (vigor 1995-10-01). Up to 1 year or 120 days; up to 2 years or 240 days if the agent created the situation; no penalty if the risk is grave or help cannot be demanded. -/
def pena200 (o : Omissao) : Option Frame :=
  if o.graveNecessidade && (o.perigoVida || o.perigoIntegridade || o.perigoLiberdade)
      && !(o.ajudouPessoalmente || o.promoveuSocorro)
      && !(o.graveRiscoProprio || o.inexigivel) then
    some (if o.criouSituacao then upToF (yr 2) 240 else upToF (yr 1) 120)
  else none

/-! ## Art. 201: removal from the protection of Portuguese law -/

/-- Facts of art. 201. -/
structure Subtraccao where
  /-- Violence, threat or any deceitful means. -/
  violenciaAmeacaOuArdil : Bool
  /-- The other person was made to leave the scope of protection of Portuguese criminal law. -/
  fezSair : Bool
  /-- and to be exposed to persecution for political reasons, -/
  exposicaoPerseguicaoPolitica : Bool
  /-- with risk to life, physical integrity or freedom, -/
  riscoVidaIntegridadeLiberdade : Bool
  /-- becoming the object of violence or of measures contrary to the rule of law. -/
  objectoViolenciaOuMedidas : Bool
  /-- n.º 2: the other person is in the dangerous situation of n.º 1. -/
  jaEmPerigo : Bool
  /-- n.º 2: the agent prevents the person from leaving it, or forces them to stay. -/
  impedeSairOuForcaPermanecer : Bool

/-- Source: DL 48/1995 [corpo] art. 201 n.ºs 1–2 (vigor 1900-01-01). Prison of 2 to 10 years for bringing the person into the danger or keeping them there by the same means. -/
def pena201 (s : Subtraccao) : Option Frame :=
  if s.violenciaAmeacaOuArdil &&
      ((s.fezSair && s.exposicaoPerseguicaoPolitica && s.riscoVidaIntegridadeLiberdade
          && s.objectoViolenciaOuMedidas)
        || (s.jaEmPerigo && s.impedeSairOuForcaPermanecer)) then
    some (rng (yr 2) (yr 10)) else none

/-! ## Art. 207: private prosecution -/

/-- Relationship of one person to another. `grau` is the degree of kinship or affinity. -/
inductive Relacao
  | conjuge | ascendente | descendente | adoptante | adoptado
  | parente (grau : Nat) | afim (grau : Nat)
  /-- Living together in conditions analogous to those of spouses. -/
  | uniaoDeFacto
  | nenhuma

/-- The relationships listed in n.º 1 a). -/
def listaA : Relacao → Bool
  | .parente g | .afim g => g ≤ 2
  | .nenhuma => false
  | _ => true

/-- The crimes to which art. 207 applies: theft (203) and simple breach of trust (205 n.º 1). -/
inductive Crime207 | furto | abusoDeConfianca
  deriving DecidableEq

/-- Facts of art. 207. Money in cents. -/
structure Facto207 where
  crime : Crime207
  /-- Relationship of the agent to the victim. -/
  agenteVitima : Relacao
  valor : Nat
  /-- The thing is for immediate use, indispensable to meet a need. -/
  usoImediatoIndispensavel : Bool
  /-- The need is the agent's own. -/
  necessidadeDoAgente : Bool
  /-- Otherwise: relationship of the person in need to the agent, and to the victim. -/
  necessitadoAgente : Relacao
  necessitadoVitima : Relacao
  /-- Commercial establishment, during opening hours, things or animals on display. -/
  lojaAbertaCoisaExposta : Bool
  recuperacaoImediata : Bool
  /-- Number of persons who committed the act. -/
  agentes : Nat

/-- "valor diminuto": at most one unit of account `uc` at the time of the act (artigo 202.º c)). -/
def diminuto (uc valor : Nat) : Bool := valor ≤ uc

/-- The need is that of the agent or "de outra pessoa mencionada na alínea a)": a relative of the
victim if read to the letter (`letra`), otherwise a relative of the agent. -/
def necessidadeAtendida (letra : Bool) (x : Facto207) : Bool :=
  x.necessidadeDoAgente || listaA (if letra then x.necessitadoVitima else x.necessitadoAgente)

/-- Source: DL 48/1995 [corpo] art. 207 n.º 1 (vigor 2017-05-01). Relationship with the victim (a), or thing of petty value needed at once (b). -/
def particularN1 (letra : Bool) (uc : Nat) (x : Facto207) : Bool :=
  listaA x.agenteVitima ||
    (diminuto uc x.valor && x.usoImediatoIndispensavel && necessidadeAtendida letra x)

/-- Source: DL 48/1995 [corpo] art. 207 n.º 2 (vigor 2017-05-01). Petty theft of goods on display in an open shop, recovered at once, unless committed by two or more persons. -/
def particularN2 (uc : Nat) (x : Facto207) : Bool :=
  decide (x.crime = .furto) && x.lojaAbertaCoisaExposta && diminuto uc x.valor
    && x.recuperacaoImediata && decide (x.agentes < 2)

/-- Source: DL 48/1995 [corpo] art. 207 n.ºs 1–2 (vigor 2017-05-01). Private prosecution in those cases; otherwise the complaint asked by artigos 203.º n.º 3 and 205.º n.º 3. -/
def procedimento207 (letra : Bool) (uc : Nat) (x : Facto207) : Proc :=
  if particularN1 letra uc x || particularN2 uc x then .particular else .queixa

/-- Petty theft for another person's urgent need, outside n.º 1 a) and n.º 2: to the letter, a private
prosecution is required exactly when the person in need is a relative of the *victim*; in the other
reading, exactly when they are a relative of the agent. -/
theorem parentes_de_quem (uc : Nat) (x : Facto207)
    (h1 : listaA x.agenteVitima = false) (h2 : particularN2 uc x = false)
    (h3 : x.valor ≤ uc) (h4 : x.usoImediatoIndispensavel = true)
    (h5 : x.necessidadeDoAgente = false) :
    (procedimento207 true uc x = .particular ↔ listaA x.necessitadoVitima = true) ∧
    (procedimento207 false uc x = .particular ↔ listaA x.necessitadoAgente = true) := by
  constructor <;>
    simp [procedimento207, particularN1, necessidadeAtendida, diminuto, h1, h2, h3, h4, h5]

/-! ## Art. 230: auctions and public tenders -/

/-- The procedure disturbed. -/
inductive Procedimento230
  | arrematacaoJudicial
  /-- Other public auction authorised or imposed by law. -/
  | arrematacaoPublicaLegal
  | concursoDireitoPublico
  | outro
  deriving DecidableEq

/-- The means used. -/
inductive Meio230 | dadiva | promessa | violencia | ameacaMalImportante | outro
  deriving DecidableEq

/-- Source: DL 48/1995 [corpo] art. 230 (vigor 1900-01-01). Up to 2 years or 240 days if the agent, meaning to prevent or harm the results, gets someone not to bid or compete, or impairs the freedom of the acts; gives way to a heavier penalty. -/
def pena230 (p : Procedimento230) (m : Meio230)
    (intencaoDePrejudicar alguemNaoConcorre liberdadePrejudicada : Bool) (outras : List Frame) :
    Option Frame :=
  if p ≠ .outro ∧ m ≠ .outro ∧ intencaoDePrejudicar ∧ (alguemNaoConcorre ∨ liberdadePrejudicada) then
    subsidiaria (upToF (yr 2) 240) outras else none

/-! ## Arts. 234 and 235: public and cooperative sector -/

/-- Facts of art. 234. -/
structure Apropriacao where
  /-- By virtue of the post held, the agent administers, manages or can simply dispose of the goods. -/
  dispoePorForcaDoCargo : Bool
  sectorPublicoOuCooperativo : Bool
  /-- The agent unlawfully appropriates the goods in any way, -/
  apropriaSe : Bool
  /-- or intentionally lets another person do so. -/
  permiteIntencionalmente : Bool

/-- Source: DL 48/1995 [corpo] art. 234 n.º 1 (vigor 1900-01-01). The frame of the corresponding crime (`base`) raised by one third in both limits. -/
def pena234 (a : Apropriacao) (base : Frame) : Option Frame :=
  if a.dispoePorForcaDoCargo && a.sectorPublicoOuCooperativo
      && (a.apropriaSe || a.permiteIntencionalmente) then some (agg3 base) else none

/-- Source: DL 48/1995 [corpo] art. 234 n.º 2 (vigor 1900-01-01). The attempt is always punishable, with the special attenuation of artigo 23.º n.º 2. -/
def tentativa234 (a : Apropriacao) (base : Frame) : Option Frame :=
  (pena234 a base).map attemptFrame

/-- Against embezzlement (375 n.º 1, which gives way to a heavier penalty), the frame of 234 is the
lighter one on simple breach of trust and on high value, and the heavier one on considerably high
value and on goods deposited by reason of office. -/
theorem apropriacao_ou_peculato :
    maisGrave p375_1.f (agg3 p205_1.f) = true ∧ maisGrave p375_1.f (agg3 p205_4a.f) = true ∧
    maisGrave (agg3 p205_4b.f) p375_1.f = true ∧ maisGrave (agg3 p205_5.f) p375_1.f = true := by
  decide

/-- Source: DL 48/1995 [corpo] art. 235 n.ºs 1–2 (vigor 1900-01-01). Up to 5 years or 600 days for important damage to a public or cooperative unit through intentional breach of control or sound-management rules, unless the damage went against the agent's well-founded expectation. -/
def pena235 (infraccaoIntencional danoImportante sectorPublicoOuCooperativo
    contraExpectativaFundada : Bool) : Option Frame :=
  if infraccaoIntencional && danoImportante && sectorPublicoOuCooperativo
      && !contraExpectativaFundada then some (upToF (yr 5) 600) else none

/-! ## Art. 240: discrimination and incitement to hatred and violence -/

/-- The grounds listed in art. 240 (the same in n.º 1 and in each item of n.º 2); `outro` is any other. -/
inductive Motivo
  | origemEtnicoRacial | origemNacional | origemReligiosa | cor | nacionalidade | ascendencia
  | territorioDeOrigem | religiao | lingua | sexo | orientacaoSexual
  | identidadeOuExpressaoDeGenero | caracteristicasSexuais | deficienciaFisicaOuPsiquica
  | outro
  deriving DecidableEq

/-- The acts of art. 240. For the acts of n.º 1, `incita` says that the organisation or propaganda
incites or encourages discrimination, hatred or violence. -/
inductive Ato240
  /-- n.º 1 a): found or constitute an organisation. -/
  | fundar (incita : Bool)
  /-- n.º 1 a): carry out propaganda activities. -/
  | propaganda (incita : Bool)
  /-- n.º 1 b): take part in the organisation or its activities. -/
  | participar (incita : Bool)
  /-- n.º 1 b): assist them, financing included. -/
  | assistirOuFinanciar (incita : Bool)
  /-- n.º 2 a): provoke acts of violence. -/
  | provocarViolencia
  /-- n.º 2 b): defame or insult. -/
  | difamarOuInjuriar
  /-- n.º 2 c): threaten. -/
  | ameacar
  /-- n.º 2 d): incite discrimination, hatred or violence. -/
  | incitar

/-- Source: DL 48/1995 [corpo] art. 240 n.ºs 1–2 (vigor 2024-02-14). 1 to 8 years for the acts of n.º 1; 6 months to 5 years for those of n.º 2, done publicly by a means meant for dissemination. -/
def pena240 (a : Ato240) (m : Motivo) (publicamente meioDeDivulgacao : Bool) : Option Frame :=
  if m = .outro then none else
  match a with
  | .fundar i | .propaganda i | .participar i | .assistirOuFinanciar i =>
      if i then some (rng (yr 1) (yr 8)) else none
  | _ => if publicamente && meioDeDivulgacao then some (rng (mo 6) (yr 5)) else none

/-- Source: DL 48/1995 [corpo] art. 240 n.º 3 (vigor 2024-02-14). The court may order the removal of data or content if the crime was committed through a computer system. -/
def podeEliminarDados (a : Ato240) (m : Motivo)
    (publicamente meioDeDivulgacao sistemaInformatico : Bool) : Bool :=
  (pena240 a m publicamente meioDeDivulgacao).isSome && sistemaInformatico

/-! ## Arts. 243 to 246: torture -/

/-- Aim of the ill-treatment (n.º 1 a)–c)). -/
inductive Fim
  /-- a) obtain a confession, testimony, statement or information. -/
  | obterInformacao
  /-- b) punish for an act committed or supposedly committed by the victim or another. -/
  | castigar
  /-- c) intimidate the victim or another. -/
  | intimidar
  | outro
  deriving DecidableEq

/-- Facts of arts. 243 and 244. -/
structure Tortura where
  /-- The agent's function is to prevent, prosecute, investigate or try criminal, administrative or
  disciplinary offences, to carry out such sanctions, or to guard a detained or imprisoned person. -/
  exerceFuncao : Bool
  /-- n.º 2: the agent usurped that function, on their own initiative or on a superior's orders. -/
  usurpaFuncao : Bool
  fim : Fim
  /-- Acute physical or psychological suffering. -/
  sofrimentoAgudo : Bool
  /-- Severe physical or psychological fatigue. -/
  cansacoGrave : Bool
  /-- Use of chemicals, drugs or other natural or artificial means. -/
  usoDeProdutosOuMeios : Bool
  /-- Intention to disturb the victim's capacity of decision or free expression of will. -/
  intencaoPerturbarVontade : Bool
  /-- n.º 4: suffering inherent in or caused by those sanctions, or lawful measures depriving of or
  restricting freedom. -/
  inerenteASancaoOuMedidaLegal : Bool
  /-- 244 n.º 1 a): serious harm to physical integrity. -/
  ofensaGrave : Bool
  /-- 244 n.º 1 b): particularly serious means or methods, e.g. beatings or electric shocks. -/
  meiosParticularmenteGraves : Bool
  /-- 244 n.º 1 c): habitual practice. -/
  habitual : Bool
  /-- 244 n.º 2: suicide or death of the victim results. -/
  suicidioOuMorte : Bool

/-- Source: DL 48/1995 [corpo] art. 243 n.ºs 3–4 (vigor 2007-09-15). What counts as torture or cruel treatment; with `intencaoSempre` the intention to disturb the will is required of every form, otherwise only of the use of products or means. -/
def actoDeTortura (intencaoSempre : Bool) (t : Tortura) : Bool :=
  (if intencaoSempre then
      (t.sofrimentoAgudo || t.cansacoGrave || t.usoDeProdutosOuMeios) && t.intencaoPerturbarVontade
    else t.sofrimentoAgudo || t.cansacoGrave
      || (t.usoDeProdutosOuMeios && t.intencaoPerturbarVontade))
    && !t.inerenteASancaoOuMedidaLegal

/-- Source: DL 48/1995 [corpo] art. 243 n.ºs 1–4 (vigor 2007-09-15). The function held or usurped, one of the three aims, and an act of torture. -/
def tipico243 (intencaoSempre : Bool) (t : Tortura) : Bool :=
  (t.exerceFuncao || t.usurpaFuncao) && decide (t.fim ≠ .outro) && actoDeTortura intencaoSempre t

/-- Source: DL 48/1995 [corpo] art. 244 n.ºs 1–2 (vigor 2007-09-15). On the facts of artigo 243.º: 8 to 16 years if suicide or death results, 3 to 12 years in cases a) to c). -/
def pena244 (intencaoSempre : Bool) (t : Tortura) : Option Frame :=
  if !tipico243 intencaoSempre t then none
  else if t.suicidioOuMorte then some (rng (yr 8) (yr 16))
  else if t.ofensaGrave || t.meiosParticularmenteGraves || t.habitual then
    some (rng (yr 3) (yr 12))
  else none

/-- Source: DL 48/1995 [corpo] art. 243 n.ºs 1–2 (vigor 2007-09-15). 1 to 5 years, unless a heavier penalty applies under artigo 244.º or another provision. -/
def pena243 (intencaoSempre : Bool) (t : Tortura) (outras : List Frame) : Option Frame :=
  if tipico243 intencaoSempre t then
    subsidiaria (rng (yr 1) (yr 5)) ((pena244 intencaoSempre t).toList ++ outras) else none

/-- The two readings of 243 n.º 3 disagree exactly on acute suffering or severe fatigue inflicted
without the intention to disturb the will, for instance as mere punishment. -/
theorem leituras_tortura (t : Tortura) :
    tipico243 true t ≠ tipico243 false t ↔
      (t.exerceFuncao = true ∨ t.usurpaFuncao = true) ∧ t.fim ≠ .outro ∧
      (t.sofrimentoAgudo = true ∨ t.cansacoGrave = true) ∧
      t.intencaoPerturbarVontade = false ∧ t.inerenteASancaoOuMedidaLegal = false := by
  obtain ⟨a, b, f, c, d, e, g, h, _, _, _, _⟩ := t
  cases a <;> cases b <;> cases f <;> cases c <;> cases d <;> cases e <;> cases g <;> cases h <;>
    simp [tipico243, actoDeTortura]

/-- Last day to report: "no prazo máximo de 3 dias após o conhecimento". Days are `Date.toDays`
numbers; with `transfere` an end on a Sunday or holiday moves to the next open day. -/
def fimDenuncia (C : Cal) (transfere : Bool) (conhecimento : Nat) : Nat :=
  if transfere then ccEnd C conhecimento 3 else conhecimento + 3

/-- Source: DL 48/1995 [corpo] art. 245 (vigor 2007-09-15). 6 months to 3 years for the superior who knows that a subordinate committed a fact of artigos 243.º or 244.º and has not reported it within 3 days; `denuncia` is the day of the report, `hoje` the day of assessment. -/
def pena245 (C : Cal) (transfere superiorHierarquico factoDeSubordinado243ou244 : Bool)
    (conhecimento : Nat) (denuncia : Option Nat) (hoje : Nat) : Option Frame :=
  if superiorHierarquico && factoDeSubordinado243ou244
      && decide (fimDenuncia C transfere conhecimento < denuncia.getD hoje) then
    some (rng (mo 6) (yr 3)) else none

/-- The transfer matters exactly when the third day is a Sunday or a holiday. -/
theorem transferencia_denuncia (C : Cal) (s : Nat) :
    fimDenuncia C false s < fimDenuncia C true s ↔ ccOpen C (s + 3) = false := by
  have hc : ccEnd C s 3 = roll (ccOpen C) (s + 3) := rfl
  simp only [fimDenuncia, hc, if_true, Bool.false_eq_true, if_false]
  constructor
  · intro h
    cases ho : ccOpen C (s + 3) with
    | false => rfl
    | true => rw [roll_self _ _ ho] at h; omega
  · intro ho
    have : roll (ccOpen C) (s + 3) = firstFrom (ccOpen C) 63 (s + 3 + 1) := by
      show firstFrom (ccOpen C) (63 + 1) (s + 3) = _
      simp [firstFrom, ho]
    rw [this]
    have := firstFrom_ge (ccOpen C) 63 (s + 3 + 1)
    omega

/-- The offices of art. 246; `outro` is any other. -/
inductive Orgao
  | presidenteDaRepublica | assembleiaDaRepublica | parlamentoEuropeu
  | assembleiaLegislativaRegional | autarquiaLocal | outro
  deriving DecidableEq

/-- The capacities that can be lost. -/
inductive Capacidade
  | eleger (o : Orgao) | serEleito (o : Orgao) | serJurado | outra

/-- Source: DL 48/1995 [corpo] art. 246 (vigor 2007-09-15). Capacities covered: to elect, or be elected to, the listed offices, and to be a juror. -/
def capacidade246 : Capacidade → Bool
  | .eleger o | .serEleito o => decide (o ≠ .outro)
  | .serJurado => true
  | .outra => false

/-- Source: DL 48/1995 [corpo] art. 246 (vigor 2007-09-15). The court may impose the incapacity for a `periodo` (in ticks) of 2 to 10 years on a person convicted under the article number `artigo` (240, 243, 244 or 245), if the gravity of the fact and its bearing on civic fitness justify it. -/
def podeIncapacitar (artigo : Nat) (gravidadeEIdoneidade : Bool) (c : Capacidade) (periodo : Nat) :
    Bool :=
  (artigo == 240 || (243 ≤ artigo && artigo ≤ 245)) && gravidadeEIdoneidade && capacidade246 c
    && yr 2 ≤ periodo && periodo ≤ yr 10

/-! ## Arts. 247 to 250: family -/

/-- Source: DL 48/1995 [corpo] art. 247 (vigor 1900-01-01). Up to 2 years or 240 days for the person who marries while already married (a) or marries a married person (b). -/
def pena247 (contraiCasamento agenteCasado outroCasado : Bool) : Option Frame :=
  if contraiCasamento && (agenteCasado || outroCasado) then some (upToF (yr 2) 240) else none

/-- What is usurped, altered, simulated or concealed. Only the first two are named in 248 b). -/
inductive Objecto248
  | estadoCivilProprio | posicaoFamiliarDeOutrem | estadoCivilDeOutrem | posicaoFamiliarPropria
  deriving DecidableEq

/-- The acts of art. 248. -/
inductive Ato248
  /-- a) Have a non-existent birth entered in the civil register. -/
  | registarNascimentoInexistente
  /-- b) Usurp, alter, simulate or conceal; `perigo`: so as to endanger the official verification of
  civil status or of a legal family position. -/
  | falsear (o : Objecto248) (perigo : Bool)

/-- Source: DL 48/1995 [corpo] art. 248 (vigor 1900-01-01). Up to 2 years or 240 days for either act. -/
def pena248 : Ato248 → Option Frame
  | .registarNascimentoInexistente => some (upToF (yr 2) 240)
  | .falsear o perigo =>
      if perigo && (o == .estadoCivilProprio || o == .posicaoFamiliarDeOutrem) then
        some (upToF (yr 2) 240) else none

/-- The acts of art. 249 n.º 1. -/
inductive Ato249
  /-- a) Take the minor away. -/
  | subtrair
  /-- b) Make the minor run away; `violenciaOuAmeaca`: by violence or threat of important harm. -/
  | determinarAFugir (violenciaOuAmeaca : Bool)
  /-- c) Not respect the regime set for living with the minor, by refusing, delaying or significantly
  hindering the handing over or reception. -/
  | incumprirRegime (repetido injustificado recusaAtrasaOuDificulta : Bool)

/-- Source: DL 48/1995 [corpo] art. 249 n.º 1 (vigor 2008-11-30). The acts punished. -/
def tipico249 : Ato249 → Bool
  | .subtrair => true
  | .determinarAFugir v => v
  | .incumprirRegime r i d => r && i && d

/-- Age: completed years and days since the last birthday. -/
structure Idade where
  anos : Nat
  dias : Nat

/-- "idade superior a 12 anos": 13 completed years, or any time after the 12th birthday. -/
def maisDe12 (anosCompletos : Bool) (i : Idade) : Bool :=
  if anosCompletos then 13 ≤ i.anos else 12 < i.anos || (i.anos == 12 && 0 < i.dias)

/-- Source: DL 48/1995 [corpo] art. 249 n.º 2 (vigor 2008-11-30). Special attenuation, only for n.º 1 c), if the conduct was conditioned by respect for the will of a minor older than 12. -/
def atenua249 (anosCompletos : Bool) (a : Ato249) (menor : Idade) (respeitoPelaVontade : Bool) : Bool :=
  match a with
  | .incumprirRegime .. => respeitoPelaVontade && maisDe12 anosCompletos menor
  | _ => false

/-- Source: DL 48/1995 [corpo] art. 249 n.ºs 1–2 (vigor 2008-11-30). Up to 2 years or 240 days, specially attenuated in the case of n.º 2. -/
def pena249 (anosCompletos : Bool) (a : Ato249) (menor : Idade) (respeitoPelaVontade : Bool) :
    Option Frame :=
  if tipico249 a then
    some (if atenua249 anosCompletos a menor respeitoPelaVontade then att (upToF (yr 2) 240)
      else upToF (yr 2) 240)
  else none

/-- Source: DL 48/1995 [corpo] art. 249 n.º 3 (vigor 2008-11-30). Proceedings depend on a complaint. -/
def procedimento249 : Proc := .queixa

/-- The two readings of "superior a 12 anos" differ exactly while the minor is 12, the birthday
itself excepted. -/
theorem leituras_12_anos (i : Idade) :
    maisDe12 true i ≠ maisDe12 false i ↔ i.anos = 12 ∧ 0 < i.dias := by
  simp only [maisDe12, ne_eq, if_true, Bool.false_eq_true, if_false]
  by_cases h : 13 ≤ i.anos
  · have h1 : 12 < i.anos := h
    simp [h, h1]; omega
  · have h1 : ¬ 12 < i.anos := h
    simp [h, h1]; omega

/-- A penalty that may be a fine only. Days of fine. -/
inductive Pena
  | prisao (f : Frame)
  | soMulta (min max : Nat)
  deriving DecidableEq, Repr

/-- Facts of art. 250 about one instalment of maintenance. -/
structure Alimentos where
  /-- Legally bound to pay maintenance. -/
  obrigado : Bool
  /-- Able to pay. -/
  emCondicoes : Bool
  vencimento : Date
  /-- Day of payment, if paid. -/
  cumprimento : Option Date
  /-- n.º 2: repeated commission of the crime of n.º 1. -/
  reiterado : Bool
  /-- n.º 3: the creditor's fundamental needs are at risk without help from others. -/
  perigoNecessidades : Bool
  /-- n.º 4: the agent made payment impossible with the intention of not paying. -/
  impossibilidadeIntencional : Bool

/-- Last day before the crime of n.º 1: two months after the due date, with or without transfer of an
end on a Sunday or holiday. -/
def fimDoisMeses (C : Cal) (transfere : Bool) (venc : Date) : Nat :=
  let e := (addMonths venc 2).toDays
  if transfere then roll (ccOpen C) e else e

/-- Day of payment, or the day of assessment if still unpaid. -/
def Alimentos.dia (a : Alimentos) (hoje : Date) : Nat := (a.cumprimento.getD hoje).toDays

/-- Source: DL 48/1995 [corpo] art. 250 n.º 1 (vigor 2008-11-30). Bound and able to pay, but has not paid within the two months following the due date. -/
def crime250n1 (C : Cal) (transfere : Bool) (a : Alimentos) (hoje : Date) : Bool :=
  a.obrigado && a.emCondicoes && decide (fimDoisMeses C transfere a.vencimento < a.dia hoje)

/-- Source: DL 48/1995 [corpo] art. 250 n.º 3 (vigor 2008-11-30). Bound and able to pay, not paid when due, and fundamental needs at risk; no two-month wait. -/
def crime250n3 (a : Alimentos) (hoje : Date) : Bool :=
  a.obrigado && a.emCondicoes && decide (a.vencimento.toDays < a.dia hoje) && a.perigoNecessidades

/-- Source: DL 48/1995 [corpo] art. 250 n.º 4 (vigor 2008-11-30). Made payment impossible on purpose, breached the obligation and created the same danger; ability to pay is not required. -/
def crime250n4 (a : Alimentos) (hoje : Date) : Bool :=
  a.obrigado && a.impossibilidadeIntencional && decide (a.vencimento.toDays < a.dia hoje)
    && a.perigoNecessidades

/-- Source: DL 48/1995 [corpo] art. 250 n.ºs 1–4 (vigor 2008-11-30). Up to 2 years or 240 days (n.ºs 3 and 4); up to 1 year or 120 days if repeated (n.º 2); only a fine of up to 120 days otherwise (n.º 1). -/
def pena250 (C : Cal) (transfere : Bool) (a : Alimentos) (hoje : Date) : Option Pena :=
  if crime250n3 a hoje || crime250n4 a hoje then some (.prisao (upToF (yr 2) 240))
  else if crime250n1 C transfere a hoje then
    some (if a.reiterado then .prisao (upToF (yr 1) 120) else .soMulta fineMin 120)
  else none

/-- Source: DL 48/1995 [corpo] art. 250 n.º 5 (vigor 2008-11-30). Proceedings depend on a complaint. -/
def procedimento250 : Proc := .queixa

/-- What the court may do when the obligation ends up being met. -/
inductive Faculdade250
  /-- Impose no penalty. -/
  | dispensarDePena
  /-- Declare the part of the penalty not yet served extinct, in whole or in part. -/
  | extinguirPenaPorCumprir
  deriving DecidableEq

/-- Source: DL 48/1995 [corpo] art. 250 n.º 6 (vigor 2008-11-30). Once the obligation is met the court may do either; waiving the penalty also needs the requirements of artigo 74.º n.º 1 a)–c), which its n.º 3 extends to every optional waiver. -/
def pode250n6 (obrigacaoCumprida ilicitudeECulpaDiminutas danoReparado razoesDePrevencao : Bool) :
    Faculdade250 → Bool
  | .dispensarDePena =>
      obrigacaoCumprida && ilicitudeECulpaDiminutas && danoReparado && !razoesDePrevencao
  | .extinguirPenaPorCumprir => obrigacaoCumprida

/-- Until the two months are over, the delay is punished only if the creditor's fundamental needs are
at risk. -/
theorem antes_dos_dois_meses (C : Cal) (tr : Bool) (a : Alimentos) (hoje : Date)
    (h : a.dia hoje ≤ fimDoisMeses C tr a.vencimento) (hp : pena250 C tr a hoje ≠ none) :
    a.perigoNecessidades = true := by
  cases hn : a.perigoNecessidades with
  | true => rfl
  | false =>
    exfalso; apply hp
    simp [pena250, crime250n1, crime250n3, crime250n4, hn, Nat.not_lt.mpr h]

/-! ## Arts. 251 and 252: religion -/

/-- The acts of art. 251; `perturbaPaz`: in a manner apt to disturb the public peace. -/
inductive Ato251
  /-- n.º 1: offend or mock another person because of their religious belief or function. -/
  | ofenderOuEscarnecer (publicamente emRazaoDaCrencaOuFuncao perturbaPaz : Bool)
  /-- n.º 2: profane a place or object of worship or religious veneration. -/
  | profanar (perturbaPaz : Bool)

/-- Source: DL 48/1995 [corpo] art. 251 n.ºs 1–2 (vigor 1900-01-01). Up to 1 year or 120 days; only n.º 1 must be done publicly. -/
def pena251 (a : Ato251) : Option Frame :=
  let t := match a with
    | .ofenderOuEscarnecer p r z => p && r && z
    | .profanar z => z
  if t then some (upToF (yr 1) 120) else none

/-- The acts of art. 252. -/
inductive Ato252
  /-- a) Prevent or disturb the exercise of worship. -/
  | impedirOuPerturbar (violenciaOuAmeacaMalImportante cultoLegitimo : Bool)
  /-- b) Revile or mock an act of worship. -/
  | vilipendiarOuEscarnecer (publicamente : Bool)

/-- Source: DL 48/1995 [corpo] art. 252 (vigor 1900-01-01). Up to 1 year or 120 days; b) does not ask for a risk to the public peace. -/
def pena252 (a : Ato252) : Option Frame :=
  let t := match a with
    | .impedirOuPerturbar v l => v && l
    | .vilipendiarOuEscarnecer p => p
  if t then some (upToF (yr 1) 120) else none

/-! ## Attempt -/

theorem pena199_sem_tentativa (a : Ato199) (c v k l d : Bool) (f : Frame)
    (h : pena199 a c v k l d = some f) : f.hi ≤ attemptThreshold := by
  simp only [pena199] at h
  split at h
  · cases h
    cases k <;> cases l <;> cases d <;> decide
  · cases h

theorem pena200_sem_tentativa (o : Omissao) (f : Frame) (h : pena200 o = some f) :
    f.hi ≤ attemptThreshold := by
  simp only [pena200] at h
  split at h
  · cases h
    split <;> decide
  · cases h

theorem pena230_sem_tentativa (p : Procedimento230) (m : Meio230) (i n l : Bool)
    (os : List Frame) (f : Frame) (h : pena230 p m i n l os = some f) :
    f.hi ≤ attemptThreshold := by
  simp only [pena230, subsidiaria] at h
  split at h
  · split at h
    · cases h
    · cases h
      decide
  · cases h

theorem pena245_sem_tentativa (C : Cal) (t s x : Bool) (k : Nat) (d : Option Nat) (h : Nat)
    (f : Frame) (e : pena245 C t s x k d h = some f) : f.hi ≤ attemptThreshold := by
  simp only [pena245] at e
  split at e
  · cases e
    decide
  · cases e

theorem pena247_sem_tentativa (x y z : Bool) (f : Frame) (h : pena247 x y z = some f) :
    f.hi ≤ attemptThreshold := by
  simp only [pena247] at h
  split at h
  · cases h
    decide
  · cases h

theorem pena248_sem_tentativa (a : Ato248) (f : Frame) (h : pena248 a = some f) :
    f.hi ≤ attemptThreshold := by
  cases a with
  | registarNascimentoInexistente =>
    cases h
    decide
  | falsear o p =>
    simp only [pena248] at h
    split at h
    · cases h
      decide
    · cases h

theorem pena249_sem_tentativa (r : Bool) (a : Ato249) (i : Idade) (v : Bool) (f : Frame)
    (h : pena249 r a i v = some f) : f.hi ≤ attemptThreshold := by
  simp only [pena249] at h
  split at h
  · cases h
    split <;> decide
  · cases h

theorem pena250_sem_tentativa (C : Cal) (t : Bool) (a : Alimentos) (h : Date) (f : Frame)
    (e : pena250 C t a h = some (.prisao f)) : f.hi ≤ attemptThreshold := by
  simp only [pena250] at e
  split at e
  · cases e
    decide
  · split at e
    · split at e
      · cases e
        decide
      · cases e
    · cases e

theorem pena251_sem_tentativa (a : Ato251) (f : Frame) (h : pena251 a = some f) :
    f.hi ≤ attemptThreshold := by
  cases a <;> simp only [pena251] at h <;> split at h <;>
    first | (cases h; done) | (cases h; decide)

theorem pena252_sem_tentativa (a : Ato252) (f : Frame) (h : pena252 a = some f) :
    f.hi ≤ attemptThreshold := by
  cases a <;> simp only [pena252] at h <;> split at h <;>
    first | (cases h; done) | (cases h; decide)

/-- None of these articles has an attempt clause, so the attempt is punishable only above 3 years:
no frame returned by them gets there, not even 199 with both aggravations cumulated. -/
theorem sem_tentativa :
    (∀ a c v k l d f, pena199 a c v k l d = some f → f.hi ≤ attemptThreshold) ∧
    (∀ o f, pena200 o = some f → f.hi ≤ attemptThreshold) ∧
    (∀ p m i n l os f, pena230 p m i n l os = some f → f.hi ≤ attemptThreshold) ∧
    (∀ C t s x k d h f, pena245 C t s x k d h = some f → f.hi ≤ attemptThreshold) ∧
    (∀ x y z f, pena247 x y z = some f → f.hi ≤ attemptThreshold) ∧
    (∀ a f, pena248 a = some f → f.hi ≤ attemptThreshold) ∧
    (∀ r a i v f, pena249 r a i v = some f → f.hi ≤ attemptThreshold) ∧
    (∀ C t a h f, pena250 C t a h = some (.prisao f) → f.hi ≤ attemptThreshold) ∧
    (∀ a f, pena251 a = some f → f.hi ≤ attemptThreshold) ∧
    (∀ a f, pena252 a = some f → f.hi ≤ attemptThreshold) := by
  exact ⟨pena199_sem_tentativa, pena200_sem_tentativa, pena230_sem_tentativa,
    pena245_sem_tentativa, pena247_sem_tentativa, pena248_sem_tentativa, pena249_sem_tentativa,
    pena250_sem_tentativa, pena251_sem_tentativa, pena252_sem_tentativa⟩

end Law.Acts.DL_48_1995.P004
