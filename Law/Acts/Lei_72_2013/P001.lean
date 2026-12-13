import Law.Common

/-!
# Lei n.º 72/2013 and the Código da Estrada republished in its annex, batch 001

Unqualified article numbers are those of the Código da Estrada (ctx `anexo`).

## Formalized
* decreto art. 7 (evaluation after two years), 9 (regulation in 90 days), 12 (entry into force).
* anexo arts. 3, 4, 5, 8, 10, 11, 12, 13, 14, 14-A, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 26, and art. 96 (halving
  for cyclists), which changes every frame here that is applied to the driver of a velocípede.

## Modelling choices
* Money is integer cents. A `Coima` is the frame (minimum, maximum). A function returns `none` when the article itself
  imposes no coima on those facts; another provision may still do so.
* Standards left to judgment ("distância suficiente", "precauções necessárias", "embaraço injustificado") are `Bool`
  inputs. `maisGrave` is the clause "se sanção mais grave não for aplicável por força de outra disposição legal".
* A function gives the frame for a breach. Breaches of different provisions are cumulated materially (article 134
  n.º 3), which is not repeated here. Frames are before the halving of art. 96 (`reducaoVelocipede`).
* Periods in days are calendar days; the publication date is the one in the title of the act (2013-09-03).

## Readings
* Art. 3: an act done with intent to impede motor vehicles is sanctioned by n.º 4 and not also by n.º 3.
* Art. 8: n.º 2 equates breach of the conditions with lack of authorisation, so such a breach is also a "violação ao
  disposto no n.º 1" for the organisers of n.os 5 to 7. An event that mixes the categories of n.os 5 to 7 is not decided.
* Art. 13: using another lane as n.º 3 allows is not a breach of n.º 1, even if the lane is on the left half.
* Art. 14-A n.º 1 b) and c) suppose a roundabout with more than one lane.
* Art. 17 n.º 3 "até 10 anos": both readings (`IdadeAte10`); they differ only at age 10 (`art17_leituras_iff`).
* Art. 22 n.º 2 b) "curvas, cruzamentos, entroncamentos e lombas de visibilidade reduzida": the qualifier is read with
  all four places or with "lombas" only; `art22_leituras_iff` gives the exact cases.
* Art. 23 n.º 8 (broken device equals no device) is read as serving the duty of n.º 4, not as excusing n.º 5 a).

## What the theorems show
* The regulation was due 30 days before the law entered into force (`regulamentacao_antes_da_vigencia`); n.º 2 of
  decreto art. 12 exists for that reason.
* Art. 8: for an unauthorised event on foot, the minimum reaches the general minimum of n.º 4 only from 14 participants
  (`art8_peoes_abaixo_do_geral_iff`).
* Arts. 13 n.º 3 and 14 n.º 2 give opposite answers in a locality (`art13_art14_conflito`); art. 14 is the special rule.
* Arts. 14 and 15 differ on exactly one purpose of changing lane, overtaking (`art14_art15_diferem_iff`).
* Arts. 22 and 23: at night in a locality no ordinary vehicle can lawfully sound the horn, even in imminent danger
  (`noite_localidade_sem_sonoros`).
* Places where the article itself has a duty without a coima: art. 8 n.º 3 (`art8_n3_sem_coima`; article 3 n.º 2 may
  cover the facts) and art. 14-A n.º 1 a) (`art14A_a_sem_coima`; article 31 n.º 1 c) and n.º 3 covers them).

## Finding
* Art. 10 n.º 4: the coima covers "o condicionamento previsto no n.º 2", which may be "permanente", and the vehicles are
  held "até findar o período em que vigora a proibição". If the hold applies to every breach sanctioned by n.º 4, a
  permanent restriction has no period that ends and the vehicle is never released (`art10_retencao_sem_fim`). If it
  applies only to the "proibição" of n.º 1, the problem disappears, but a breach of n.º 2 then never leads to a hold
  (`art10_leitura_restrita`).

## Left out
* Content referred to regulations (art. 22 n.os 4 and 5, art. 23 n.os 3 and 4), and the guia of article 161 n.º 5.
-/

namespace Law.Acts.Lei_72_2013.P001

/-! ## Shared helpers -/

/-- Frame of a coima, in cents. -/
structure Coima where
  min : Cents
  max : Cents
  deriving DecidableEq, Repr

/-- Frame written in whole euros. -/
def eur (a b : Int) : Coima := ⟨100 * a, 100 * b⟩

/-- "se sanção mais grave não for aplicável por força de outra disposição legal". -/
def residual (maisGrave : Bool) (c : Coima) : Option Coima := if maisGrave then none else some c

def coimaSe (infringe : Bool) (c : Coima) : Option Coima := if infringe then some c else none

/-- Inside or outside a localidade. -/
inductive Zona | dentro | fora
  deriving DecidableEq, Repr

/-- Source: Lei 72/2013 [anexo] art. 96 (vigor 1900-01-01). Both limits are halved for drivers of velocípedes, unless
the coima was fixed specifically for them. Applies to every frame below. -/
def reducaoVelocipede (condutorVelocipede fixadaParaEles : Bool) (c : Coima) : Coima :=
  if condutorVelocipede && !fixadaParaEles then ⟨c.min / 2, c.max / 2⟩ else c

/-! ## Decreto arts. 7, 9 and 12 — dates -/

/-- Publication in the Diário da República n.º 169/2013. -/
def publicacao : Date := ⟨2013, 9, 3⟩

inductive ParteDaLei | artigo9 | restante
  deriving DecidableEq, Repr

/-- Source: Lei 72/2013 [decreto] art. 12 n.º 1 e 2 (vigor 1900-01-01). 120 days after publication; the day after
publication for the regulation duty of article 9. -/
def entradaEmVigor (pub : Date) : ParteDaLei → Date
  | .artigo9 => pub.addDays 1
  | .restante => pub.addDays 120

/-- Source: Lei 72/2013 [decreto] art. 9 (vigor 1900-01-01). Last day for the Government to regulate the law: 90 days
from the date of publication (not from entry into force). -/
def limiteRegulamentacao (pub : Date) : Date := pub.addDays 90

/-- The Government is late when the period has passed without regulation, or the regulation came after it. -/
def regulamentacaoEmAtraso (pub hoje : Date) (regulamentada : Option Date) : Bool :=
  match regulamentada with
  | some d => decide (limiteRegulamentacao pub < d)
  | none => decide (limiteRegulamentacao pub < hoje)

/-- Source: Lei 72/2013 [decreto] art. 7 (vigor 1900-01-01). From two years after entry into force the Government must
promote the evaluation of the Código and its complementary legislation. No final date is set for it. -/
def avaliacaoDevida (pub hoje : Date) : Bool :=
  let v := entradaEmVigor pub .restante
  decide ((⟨v.y + 2, v.m, v.d⟩ : Date) ≤ hoje)

/-- The law entered into force on 1 January 2014, but its regulation was due on 2 December 2013, 30 days earlier; the
duty to regulate was already in force from 4 September. -/
theorem regulamentacao_antes_da_vigencia :
    entradaEmVigor publicacao .restante = ⟨2014, 1, 1⟩ ∧
    limiteRegulamentacao publicacao = ⟨2013, 12, 2⟩ ∧
    (limiteRegulamentacao publicacao).addDays 30 = entradaEmVigor publicacao .restante ∧
    entradaEmVigor publicacao .artigo9 = ⟨2013, 9, 4⟩ := by decide +kernel

example : avaliacaoDevida publicacao ⟨2015, 12, 31⟩ = false ∧ avaliacaoDevida publicacao ⟨2016, 1, 1⟩ = true := by
  decide +kernel

/-! ## Art. 3 — freedom of traffic -/

/-- Facts about an act of a person. -/
structure AtoNaVia where
  /-- n.º 2: impedes or hampers traffic. -/
  embaracaTransito : Bool
  /-- n.º 2: compromises the safety, visibility or comfort of road users (with special attention to vulnerable ones). -/
  comprometeUtilizadores : Bool
  /-- n.º 4: done with intent to impede or hamper the circulation of motor vehicles. -/
  intuitoImpedirMotor : Bool

/-- Source: Lei 72/2013 [anexo] art. 3 n.º 1 (vigor 1900-01-01). Circulation is free on the roads the Código covers,
apart from restrictions in the Código and complementary legislation. -/
def circulacaoLivre (viaAbrangida restricaoLegal : Bool) : Bool := viaAbrangida && !restricaoLegal

/-- Source: Lei 72/2013 [anexo] art. 3 n.º 2, 3 e 4 (vigor 1900-01-01). 300 to 1500 euros, unless a graver sanction
applies, for acts with intent to impede motor vehicles; 60 to 300 euros for other breaches of n.º 2. -/
def coimaArt3 (a : AtoNaVia) (maisGrave : Bool) : Option Coima :=
  if a.intuitoImpedirMotor then residual maisGrave (eur 300 1500)
  else coimaSe (a.embaracaTransito || a.comprometeUtilizadores) (eur 60 300)

/-! ## Art. 4 — orders of the authorities -/

/-- What the road user disobeyed. -/
inductive Ordem
  | sinalRegulamentarDeParagem
  | outraOrdem
  deriving DecidableEq, Repr

/-- Source: Lei 72/2013 [anexo] art. 4 n.º 1 (vigor 1900-01-01). The order binds when it is legitimate, comes from an
authority competent to regulate and inspect traffic or its agent, and that person is duly identified as such. -/
def ordemVincula (legitima competente identificado : Bool) : Bool := legitima && competente && identificado

/-- Source: Lei 72/2013 [anexo] art. 4 n.º 2 e 3 (vigor 1900-01-01). Disobeying the regulation stop signal: 500 to 2500
euros; any other binding order: 120 to 600 euros; both only if no graver sanction applies. -/
def coimaArt4 (o : Ordem) (vincula desobedeceu maisGrave : Bool) : Option Coima :=
  if vincula && desobedeceu then
    match o with
    | .sinalRegulamentarDeParagem => residual maisGrave (eur 500 2500)
    | .outraOrdem => residual maisGrave (eur 120 600)
  else none

/-! ## Art. 5 — signs, obstacles and advertising -/

/-- Source: Lei 72/2013 [anexo] art. 5 n.º 1 (vigor 2016-06-01). When traffic signs must be used. The article sets no
coima for this duty. -/
def sinaisObrigatorios (perigo restricaoEspecial indicacaoUtilNecessaria : Bool) : Bool :=
  perigo || restricaoEspecial || indicacaoUtilNecessaria

/-- Source: Lei 72/2013 [anexo] art. 5 n.º 2 e 4 (vigor 2016-06-01). Whoever causes an occasional obstacle must mark it,
clearly visible and far enough away for others to take precautions; otherwise 100 to 500 euros. -/
def coimaObstaculo (causouObstaculo sinalizado bemVisivel distanciaBastante : Bool) : Option Coima :=
  coimaSe (causouObstaculo && !(sinalizado && bemVisivel && distanciaBastante)) (eur 100 500)

/-- Advertising (boards, posters, lights, inscriptions, other means) and the effects that n.º 3 forbids. -/
structure Publicidade where
  /-- Placed on a public road or near it. -/
  naViaOuProximidades : Bool
  /-- a) May be confused with signs or harm their visibility or recognition. -/
  afetaSinais : Bool
  /-- b) May harm visibility in bends, crossroads or junctions. -/
  afetaVisibilidade : Bool
  /-- c) May disturb the driver's attention, harming driving safety. -/
  perturbaCondutor : Bool
  /-- d) May hinder pedestrians' comfort and safety on pavements or in coexistence zones. -/
  afetaPeoes : Bool

/-- Source: Lei 72/2013 [anexo] art. 5 n.º 3 (vigor 2016-06-01). Advertising that may not be placed; one effect is enough. -/
def publicidadeProibida (p : Publicidade) : Bool :=
  p.naViaOuProximidades && (p.afetaSinais || p.afetaVisibilidade || p.perturbaCondutor || p.afetaPeoes)

/-- Source: Lei 72/2013 [anexo] art. 5 n.º 5 (vigor 2016-06-01). 700 to 3500 euros; the second component says that the
competent entity may also order the removal of the advertising. -/
def sancaoPublicidade (p : Publicidade) : Option (Coima × Bool) :=
  if publicidadeProibida p then some (eur 700 3500, true) else none

/-! ## Art. 8 — works and special uses of the road -/

structure UsoEspecial where
  /-- Works on the public road. -/
  obras : Bool
  /-- Sporting, festive or other activity that may affect normal traffic or restrict pedestrians on pavements. -/
  atividadeQueAfeta : Bool
  autorizado : Bool
  /-- The conditions in the authorisation were met. -/
  condicoesCumpridas : Bool
  /-- Temporary signs and identification of obstacles were put in place. -/
  sinalizacaoTemporaria : Bool

/-- Source: Lei 72/2013 [anexo] art. 8 n.º 1 e 2 (vigor 1900-01-01). Works, and activities that may affect traffic, need
an authorisation and temporary signs; breach of the conditions of the authorisation counts as having none. -/
def violaArt8n1 (u : UsoEspecial) : Bool :=
  (u.obras || u.atividadeQueAfeta) && !((u.autorizado && u.condicoesCumpridas) && u.sinalizacaoTemporaria)

/-- Source: Lei 72/2013 [anexo] art. 8 n.º 3 (vigor 1900-01-01). Works that restrict traffic on pavements must keep the
places served by the pavement connected, so as to guarantee safety and circulation. -/
def violaArt8n3 (obras restringePasseio comunicacaoAssegurada : Bool) : Bool :=
  obras && restringePasseio && !comunicacaoAssegurada

/-- What the sporting event involves. -/
inductive Envolve
  /-- Automóveis, motociclos, triciclos or quadriciclos (n.º 5). -/
  | motorizados
  /-- Vehicles of another kind (n.º 6). -/
  | outrosVeiculos
  /-- Pedestrians or animals (n.º 7). -/
  | peoesOuAnimais
  deriving DecidableEq, Repr

inductive Pessoa | singular | coletiva
  deriving DecidableEq, Repr

/-- Frame before the amount per participant, n.os 5 to 7; n.º 7 does not distinguish the kind of person. -/
def baseOrganizador : Envolve → Pessoa → Coima
  | .motorizados, .singular => eur 700 3500
  | .motorizados, .coletiva => eur 1000 5000
  | .outrosVeiculos, .singular => eur 450 2250
  | .outrosVeiculos, .coletiva => eur 700 3500
  | .peoesOuAnimais, _ => eur 300 1500

/-- Amount added for each participating driver (n.os 5 and 6) or participant (n.º 7), competitors included. -/
def porParticipante : Envolve → Cents
  | .motorizados => 15000
  | .outrosVeiculos => 5000
  | .peoesOuAnimais => 3000

/-- Source: Lei 72/2013 [anexo] art. 8 n.º 5, 6 e 7 (vigor 1900-01-01). Frame for the organiser of a sporting event held
in breach of n.º 1, with `n` participants; the addition raises both limits. -/
def coimaOrganizador (e : Envolve) (p : Pessoa) (n : Nat) : Coima :=
  ⟨(baseOrganizador e p).min + porParticipante e * n, (baseOrganizador e p).max + porParticipante e * n⟩

/-- Source: Lei 72/2013 [anexo] art. 8 n.º 4 (vigor 1900-01-01). General frame: 700 to 3500 euros. -/
def coimaGeralArt8 : Coima := eur 700 3500

/-- Who is responsible for the breach. -/
inductive Agente8
  | organizadorDesportivo (e : Envolve) (p : Pessoa) (participantes : Nat)
  | outro

/-- Source: Lei 72/2013 [anexo] art. 8 n.º 4, 5, 6 e 7 (vigor 1900-01-01). Organisers of sporting events have their own
frames; everyone else who breaches n.º 1 or the conditions of the authorisation has the general one. -/
def coimaArt8 (a : Agente8) (u : UsoEspecial) : Option Coima :=
  if violaArt8n1 u then
    match a with
    | .organizadorDesportivo e p n => some (coimaOrganizador e p n)
    | .outro => some coimaGeralArt8
  else none

/-- The organiser of an unauthorised event on foot (or with animals) has a lower minimum than the general one exactly
when there are fewer than 14 participants, and a lower maximum when there are fewer than 67. -/
theorem art8_peoes_abaixo_do_geral_iff (p : Pessoa) (n : Nat) :
    ((coimaOrganizador .peoesOuAnimais p n).min < coimaGeralArt8.min ↔ n < 14) ∧
    ((coimaOrganizador .peoesOuAnimais p n).max < coimaGeralArt8.max ↔ n < 67) := by
  constructor <;> simp only [coimaOrganizador, baseOrganizador, porParticipante, coimaGeralArt8, eur, Law.Cents] <;> omega

/-- With the same organiser and the same number of participants, motor events are never cheaper than events with other
vehicles, and these never cheaper than events on foot. -/
theorem art8_gravidade (p : Pessoa) (n : Nat) :
    (coimaOrganizador .peoesOuAnimais p n).min < (coimaOrganizador .outrosVeiculos p n).min ∧
    (coimaOrganizador .outrosVeiculos p n).min < (coimaOrganizador .motorizados p n).min ∧
    (coimaOrganizador .peoesOuAnimais p n).max < (coimaOrganizador .outrosVeiculos p n).max ∧
    (coimaOrganizador .outrosVeiculos p n).max < (coimaOrganizador .motorizados p n).max := by
  cases p <;> simp only [coimaOrganizador, baseOrganizador, porParticipante, eur, Law.Cents] <;> omega

/-- Authorised and signposted works that cut off the pavement breach n.º 3, and art. 8 gives no coima for it (unless
the authorisation made it a condition). -/
theorem art8_n3_sem_coima (a : Agente8) (u : UsoEspecial) (ho : u.obras = true) (h1 : u.autorizado = true)
    (h2 : u.condicoesCumpridas = true) (h3 : u.sinalizacaoTemporaria = true) :
    violaArt8n3 u.obras true false = true ∧ coimaArt8 a u = none := by
  simp [violaArt8n3, coimaArt8, violaArt8n1, ho, h1, h2, h3]

/-! ## Art. 10 — prohibition or restriction of certain vehicles -/

/-- A measure adopted by regulation for certain kinds of vehicles or vehicles carrying certain goods. `fim` is the last
day in force. -/
inductive Medida10
  /-- n.º 1: temporary prohibition of circulation. -/
  | proibicao (fim : Date)
  /-- n.º 2: restriction, on all or only some public roads; `none` when permanent. -/
  | condicionamento (fim : Option Date)

/-- Source: Lei 72/2013 [anexo] art. 10 n.º 1, 2 e 3 (vigor 1900-01-01). Requirements of the measure: a regulation, prior
publicity by media, leaflets, panels or other adequate means, and, for the prohibition, abnormal traffic circumstances.
The article does not say what follows when one is missing. -/
def medidaRegular (m : Medida10) (porRegulamento divulgacaoPrevia circunstanciasAnormais : Bool) : Bool :=
  porRegulamento && divulgacaoPrevia && (match m with | .proibicao _ => circunstanciasAnormais | .condicionamento _ => true)

/-- Source: Lei 72/2013 [anexo] art. 10 n.º 4 (vigor 1900-01-01). 150 to 750 euros for breach of the prohibition or of
the restriction. -/
def coimaArt10 (_m : Medida10) (infringe : Bool) : Option Coima := coimaSe infringe (eur 150 750)

/-- To which breaches "sendo os veículos impedidos de prosseguir a sua marcha" applies. -/
inductive LeituraRetencao
  /-- Every breach sanctioned by n.º 4. -/
  | todas
  /-- Only breach of the "proibição" of n.º 1. -/
  | soProibicao

/-- Source: Lei 72/2013 [anexo] art. 10 n.º 4, second part (vigor 1900-01-01). Whether, on `hoje`, a vehicle found in
breach is still prevented from going on: "até findar o período em que vigora a proibição". -/
def impedidoDeProsseguir (l : LeituraRetencao) (m : Medida10) (hoje : Date) : Bool :=
  match m, l with
  | .proibicao f, _ => decide (hoje ≤ f)
  | .condicionamento _, .soProibicao => false
  | .condicionamento (some f), .todas => decide (hoje ≤ f)
  | .condicionamento none, .todas => true

/-- FINDING (reading `todas`). For a permanent restriction the hold has no end: the vehicle is prevented from going on
at every date, because no period ever ends. -/
theorem art10_retencao_sem_fim (hoje : Date) :
    coimaArt10 (.condicionamento none) true = some (eur 150 750) ∧
    impedidoDeProsseguir .todas (.condicionamento none) hoje = true := ⟨rfl, rfl⟩

/-- Under the narrow reading the vehicle is never held for breach of a restriction, temporary or permanent, and the
two readings agree on the prohibition. -/
theorem art10_leitura_restrita (f : Option Date) (g hoje : Date) :
    impedidoDeProsseguir .soProibicao (.condicionamento f) hoje = false ∧
    impedidoDeProsseguir .soProibicao (.proibicao g) hoje = impedidoDeProsseguir .todas (.proibicao g) hoje :=
  ⟨by cases f <;> rfl, rfl⟩

/-! ## Arts. 11 and 12 — driving and starting off -/

/-- Source: Lei 72/2013 [anexo] art. 11 n.º 1 a 4 (vigor 1900-01-01). 60 to 300 euros when a vehicle or animal circulates
without a driver (outside the exceptions of the Código), when the driver does acts liable to harm safe driving, or when
the driver of a vehicle endangers vulnerable users. -/
def coimaArt11 (temCondutor excecaoDoCodigo atosPrejudiciais conduzVeiculo poePerigoVulneraveis : Bool) : Option Coima :=
  coimaSe ((!temCondutor && !excecaoDoCodigo) || (temCondutor && atosPrejudiciais) ||
    (temCondutor && conduzVeiculo && poePerigoVulneraveis)) (eur 60 300)

/-- Source: Lei 72/2013 [anexo] art. 12 n.º 1 e 2 (vigor 1900-01-01). Starting or resuming the march needs both a signal
given with the necessary advance and the precautions needed to avoid any accident; otherwise 60 to 300 euros. -/
def coimaArt12 (iniciaOuRetoma assinalouComAntecedencia precaucoes : Bool) : Option Coima :=
  coimaSe (iniciaOuRetoma && !(assinalouComAntecedencia && precaucoes)) (eur 60 300)

/-! ## Arts. 13, 14 and 15 — position and lanes -/

/-- Why the driver uses or moves to a lane. -/
inductive Fim | mudarDirecao | ultrapassar | parar | estacionar | nenhum
  deriving DecidableEq, Repr

structure Posicao where
  /-- Drives on the right side of the carriageway. -/
  ladoDireito : Bool
  /-- Keeps enough distance from bermas or pavements to avoid accidents. -/
  distanciaBermas : Bool
  /-- n.º 2: using the left side is necessary for the purpose `fim`. -/
  necessario : Bool
  fim : Fim
  /-- Two or more lanes in the same direction. -/
  variasViasMesmoSentido : Bool
  /-- Uses the rightmost of those lanes. -/
  viaMaisDireita : Bool
  /-- There is room in the rightmost lane. -/
  lugarNaDireita : Bool
  /-- Circulates in the direction opposite to the one established. -/
  sentidoOposto : Bool

def Fim.ultrapassarOuMudarDirecao : Fim → Bool
  | .ultrapassar | .mudarDirecao => true
  | _ => false

/-- Source: Lei 72/2013 [anexo] art. 13 n.º 3 (vigor 2016-06-01). With several lanes in the same direction, the rightmost
one must be used, unless there is no room in it or to overtake or change direction. -/
def violaArt13n3 (p : Posicao) : Bool :=
  p.variasViasMesmoSentido && !p.viaMaisDireita && p.lugarNaDireita && !p.fim.ultrapassarOuMudarDirecao

/-- Source: Lei 72/2013 [anexo] art. 13 n.º 1 e 2 (vigor 2016-06-01). Right side and enough distance from bermas and
pavements; the left side only when necessary to overtake or change direction. A lane allowed by n.º 3 is not a breach. -/
def violaArt13n1 (p : Posicao) : Bool :=
  let esquerdaPermitida := (p.necessario && p.fim.ultrapassarOuMudarDirecao) ||
    (p.variasViasMesmoSentido && !p.viaMaisDireita && !violaArt13n3 p)
  (!p.ladoDireito && !esquerdaPermitida) || !p.distanciaBermas

/-- Source: Lei 72/2013 [anexo] art. 13 n.º 4 e 5 (vigor 2016-06-01). 250 to 1250 euros for circulating against the
established direction, which prevails over the 60 to 300 euros for breach of n.os 1 and 3. -/
def coimaArt13 (p : Posicao) : Option Coima :=
  if p.sentidoOposto then some (eur 250 1250) else coimaSe (violaArt13n1 p || violaArt13n3 p) (eur 60 300)

/-- Source: Lei 72/2013 [anexo] art. 14 n.º 2 (vigor 1900-01-01). Inside localities a change of lane is allowed only after
due precautions and in order to change direction, overtake, stop or park. -/
def mudancaPermitidaArt14 (f : Fim) (precaucoes : Bool) : Bool := precaucoes && decide (f ≠ .nenhum)

/-- Source: Lei 72/2013 [anexo] art. 14 n.º 2 e 4 (vigor 1900-01-01). Inside localities: 60 to 300 euros for not using the
lane most convenient for the destination, or for a change of lane that is not allowed. N.os 1 and 3 are revoked. -/
def coimaArt14 (z : Zona) (viaMaisConveniente mudouDeVia : Bool) (f : Fim) (precaucoes : Bool) : Option Coima :=
  coimaSe (decide (z = .dentro) && (!viaMaisConveniente || (mudouDeVia && !mudancaPermitidaArt14 f precaucoes)))
    (eur 60 300)

/-- In a locality, a driver who stays in the lane most convenient for the destination, not the rightmost one, while
there is room on the right, breaches art. 13 n.º 3 as written and complies with art. 14 n.º 2. Only treating art. 14 as
the special rule for localities removes the conflict. -/
theorem art13_art14_conflito (p : Posicao) (h1 : p.variasViasMesmoSentido = true) (h2 : p.viaMaisDireita = false)
    (h3 : p.lugarNaDireita = true) (h4 : p.fim = .nenhum) :
    (coimaArt13 p).isSome = true ∧ coimaArt14 .dentro true false p.fim true = none := by
  constructor
  · cases hs : p.sentidoOposto <;>
      simp [coimaArt13, hs, violaArt13n3, h1, h2, h3, h4, Fim.ultrapassarOuMudarDirecao, coimaSe]
  · simp [coimaArt14, coimaSe]

/-- Source: Lei 72/2013 [anexo] art. 15 n.º 1 (vigor 1900-01-01). Traffic is in parallel lines when there is more than one
lane in the same direction and, because of its intensity, vehicles fill the whole width for that direction and the speed
of each depends on those ahead. -/
def filasParalelas (variasViasMesmoSentido larguraOcupadaPorIntensidade velocidadeDependente : Bool) : Bool :=
  variasViasMesmoSentido && larguraOcupadaPorIntensidade && velocidadeDependente

/-- Purposes for which a driver in parallel lines may move to a line further right. -/
def saidaParaDireitaPermitida : Fim → Bool
  | .mudarDirecao | .parar | .estacionar => true
  | .ultrapassar | .nenhum => false

/-- Source: Lei 72/2013 [anexo] art. 15 n.º 1 e 2 (vigor 1900-01-01). 120 to 600 euros for leaving the line for one
further right, in parallel lines, other than to change direction, stop or park. -/
def coimaArt15 (filas saiuParaDireita : Bool) (f : Fim) : Option Coima :=
  coimaSe (filas && saiuParaDireita && !saidaParaDireitaPermitida f) (eur 120 600)

/-- For a careful change to a line further right, in parallel lines inside a locality, arts. 14 and 15 disagree for
exactly one purpose: overtaking, allowed by art. 14 n.º 2 and sanctioned by art. 15. -/
theorem art14_art15_diferem_iff (f : Fim) :
    (coimaArt14 .dentro true true f true = none ∧ coimaArt15 true true f ≠ none) ↔ f = .ultrapassar := by
  cases f <;> decide

/-! ## Art. 14-A — roundabouts -/

inductive Saida | primeira | outra
  deriving DecidableEq, Repr

/-- Vehicles of n.º 2: animal-drawn vehicles or animals, velocípedes and heavy motor vehicles; or any other. -/
inductive Veiculo14A | tracaoAnimalOuAnimais | velocipede | pesado | outro
  deriving DecidableEq, Repr

def Veiculo14A.podeViaDireita : Veiculo14A → Bool
  | .outro => false
  | _ => true

structure Rotunda where
  veiculo : Veiculo14A
  saida : Saida
  /-- More than one lane: without it b) and c) have nothing to regulate. -/
  variasVias : Bool
  /-- a) Entered after giving way to the vehicles circulating in it, whatever their lane. -/
  cedeuPassagem : Bool
  /-- Occupies the rightmost lane before passing the exit that precedes the intended one. -/
  direitaAntesDaSaidaAnterior : Bool
  /-- b) For the first exit: occupies the right lane. -/
  ocupaDireita : Bool
  /-- c) Approaches the exit progressively and changes lane after due precautions. -/
  aproximacaoEPrecaucoes : Bool
  /-- d) Uses the lane most convenient for the destination, subject to a) to c). -/
  viaMaisConveniente : Bool
  /-- n.º 2: lets out the drivers who circulate under c). -/
  facultaSaida : Bool

/-- Source: Lei 72/2013 [anexo] art. 14-A n.º 1 b) e c) (vigor 1900-01-01). First exit: right lane. Other exits: the
rightmost lane only after the exit before the intended one, approaching progressively and with precautions. The
vehicles of n.º 2 may occupy the rightmost lane throughout. -/
def violaViasRotunda (r : Rotunda) : Bool :=
  r.variasVias && match r.saida with
    | .primeira => !r.ocupaDireita
    | .outra => (r.direitaAntesDaSaidaAnterior && !r.veiculo.podeViaDireita) || !r.aproximacaoEPrecaucoes

/-- Source: Lei 72/2013 [anexo] art. 14-A n.º 1 d) e n.º 2 (vigor 1900-01-01). Most convenient lane (a vehicle of n.º 2 may
choose the rightmost one instead), and, for a vehicle of n.º 2 in the rightmost lane, the duty to let others out. -/
def violaConvenienciaOuSaida (r : Rotunda) : Bool :=
  let usaFaculdade := r.veiculo.podeViaDireita && (r.direitaAntesDaSaidaAnterior || r.ocupaDireita)
  (!r.viaMaisConveniente && !usaFaculdade) || (usaFaculdade && !r.facultaSaida)

/-- Source: Lei 72/2013 [anexo] art. 14-A n.º 3 (vigor 1900-01-01). 60 to 300 euros for breach of n.º 1 b), c) or d) or of
n.º 2. Breach of n.º 1 a) is not listed. -/
def coimaArt14A (r : Rotunda) : Option Coima :=
  coimaSe (violaViasRotunda r || violaConvenienciaOuSaida r) (eur 60 300)

/-- Entering without giving way has no effect on the coima of art. 14-A: only the general rule on giving way
(article 31, 120 to 600 euros) sanctions it. -/
theorem art14A_a_sem_coima (r : Rotunda) (b : Bool) :
    coimaArt14A { r with cedeuPassagem := b } = coimaArt14A r := rfl

/-! ## Art. 16 — islands, posts and similar devices -/

/-- Where the obstacle is. -/
inductive Situacao16
  /-- n.º 1: crossroads, junction or roundabout; its central part. -/
  | parteCentral
  /-- n.º 1: a plate, post, directional island or similar device there; `noEixo`: on the axis of the carriageway the
  vehicles come from. -/
  | dispositivoNaIntersecao (noEixo : Bool)
  /-- n.º 2: such a device on the carriageway; one-way road, or the part of the carriageway used by one direction. -/
  | dispositivoNaFaixa (viaSentidoUnico parteDeUmSoSentido : Bool)

/-- Source: Lei 72/2013 [anexo] art. 16 n.º 1 e 2 (vigor 1900-01-01). Whether the driver must keep the obstacle on the
left. In the two exceptions of n.º 2 either side may be used, as is more convenient. -/
def deveDarEsquerda : Situacao16 → Bool
  | .parteCentral => true
  | .dispositivoNaIntersecao noEixo => noEixo
  | .dispositivoNaFaixa unico parte => !(unico || parte)

/-- Source: Lei 72/2013 [anexo] art. 16 n.º 3 (vigor 1900-01-01). 60 to 300 euros for passing on the wrong side. -/
def coimaArt16 (s : Situacao16) (deuEsquerda : Bool) : Option Coima :=
  coimaSe (deveDarEsquerda s && !deuEsquerda) (eur 60 300)

/-! ## Art. 17 — bermas and pavements -/

inductive Espaco | berma | passeio
  deriving DecidableEq, Repr

/-- "crianças até 10 anos": until the 10th birthday, or during the whole year of age 10. -/
inductive IdadeAte10 | ateFazer10 | com10Inclusive
  deriving DecidableEq, Repr

def criancaAte10 : IdadeAte10 → Nat → Bool
  | .ateFazer10, i => decide (i < 10)
  | .com10Inclusive, i => decide (i ≤ 10)

structure Circulacao17 where
  espaco : Espaco
  /-- Access to buildings requires it. -/
  acessoAPredio : Bool
  /-- A local regulation makes an exception. -/
  excecaoRegulamentoLocal : Bool
  velocipede : Bool
  /-- Completed years of age of the person riding. -/
  idade : Nat
  /-- Endangers or disturbs pedestrians. -/
  perturbaPeoes : Bool

/-- Source: Lei 72/2013 [anexo] art. 17 n.º 1, 2 e 3 (vigor 1900-01-01). Bermas and pavements only when access to buildings
requires it or a local regulation allows it; velocípedes also on bermas, and those ridden by children up to 10 on
pavements, if they do not endanger or disturb pedestrians. -/
def podeCircular17 (l : IdadeAte10) (c : Circulacao17) : Bool :=
  c.acessoAPredio || c.excecaoRegulamentoLocal ||
  (c.velocipede && !c.perturbaPeoes && match c.espaco with
    | .berma => true
    | .passeio => criancaAte10 l c.idade)

/-- Source: Lei 72/2013 [anexo] art. 17 n.º 4 (vigor 1900-01-01). 60 to 300 euros for breach of n.º 1. A velocípede that does
not meet the conditions of n.º 2 or 3 is back under n.º 1. -/
def coimaArt17 (l : IdadeAte10) (c : Circulacao17) : Option Coima := coimaSe (!podeCircular17 l c) (eur 60 300)

/-- The two readings of "até 10 anos" differ exactly for a 10-year-old riding a velocípede on the pavement, without
disturbing pedestrians and without another title to be there. -/
theorem art17_leituras_iff (c : Circulacao17) :
    coimaArt17 .ateFazer10 c ≠ coimaArt17 .com10Inclusive c ↔
      c.idade = 10 ∧ c.espaco = .passeio ∧ c.velocipede = true ∧ c.perturbaPeoes = false ∧
      c.acessoAPredio = false ∧ c.excecaoRegulamentoLocal = false := by
  obtain ⟨e, a, r, v, i, p⟩ := c
  rcases Nat.lt_trichotomy i 10 with h | h | h
  · have h1 : i ≤ 10 := by omega
    have h2 : i ≠ 10 := by omega
    cases e <;> cases a <;> cases r <;> cases v <;> cases p <;>
      simp [coimaArt17, podeCircular17, criancaAte10, coimaSe, h, h1, h2]
  · subst h
    cases e <;> cases a <;> cases r <;> cases v <;> cases p <;> decide
  · have h1 : ¬ i ≤ 10 := by omega
    have h2 : i ≠ 10 := by omega
    have h3 : ¬ i < 10 := by omega
    cases e <;> cases a <;> cases r <;> cases v <;> cases p <;>
      simp [coimaArt17, podeCircular17, criancaAte10, coimaSe, h1, h2, h3]

/-! ## Arts. 18 and 19 — distances and visibility -/

structure Distancias where
  /-- n.º 1: enough distance to the vehicle ahead in case it stops or slows suddenly (special regard to vulnerable users). -/
  frontalSuficiente : Bool
  /-- n.º 2: enough lateral distance to vehicles on the same carriageway, in either direction. -/
  lateralSuficiente : Bool
  /-- The driver's vehicle is motorised. -/
  motorizado : Bool
  /-- Lateral distance, in centimetres, to a velocípede on the same carriageway, if there is one. -/
  lateralVelocipede : Option Nat

/-- Source: Lei 72/2013 [anexo] art. 18 n.º 3 (vigor 1900-01-01). A motorised vehicle must keep at least 1,5 m of lateral
distance from a velocípede on the same carriageway. -/
def violaDistanciaVelocipede (d : Distancias) : Bool :=
  d.motorizado && match d.lateralVelocipede with | some cm => decide (cm < 150) | none => false

/-- Source: Lei 72/2013 [anexo] art. 18 n.º 1, 2 e 4 (vigor 1900-01-01). 60 to 300 euros for breach of any of the three
distance duties. The 1,5 m are a floor: more may be needed under n.º 2. -/
def coimaArt18 (d : Distancias) : Option Coima :=
  coimaSe (!d.frontalSuficiente || !d.lateralSuficiente || violaDistanciaVelocipede d) (eur 60 300)

/-- Source: Lei 72/2013 [anexo] art. 19 (vigor 1900-01-01). Visibility is reduced or insufficient when the driver cannot
see the full width of the carriageway over a length of at least 50 m. `extensao`: metres seen in full width. -/
def visibilidadeReduzida (extensao : Nat) : Bool := decide (extensao < 50)

/-! ## Arts. 20 and 21 — buses and signalling of manoeuvres -/

/-- Source: Lei 72/2013 [anexo] art. 20 n.º 1 e 3 (vigor 1900-01-01). Inside localities drivers must slow down, and stop if
necessary, when a public passenger vehicle moves off from a stop; otherwise 60 to 300 euros. -/
def coimaArt20Outros (z : Zona) (transporteRetomaMarcha abrandou paragemNecessaria parou : Bool) : Option Coima :=
  coimaSe (decide (z = .dentro) && transporteRetomaMarcha && (!abrandou || (paragemNecessaria && !parou))) (eur 60 300)

/-- Source: Lei 72/2013 [anexo] art. 20 n.º 2 e 3 (vigor 1900-01-01). The driver of the public passenger vehicle must signal
immediately before moving off and take the precautions needed to avoid any accident; otherwise 60 to 300 euros. -/
def coimaArt20Transporte (retomaMarcha assinalouImediatamenteAntes precaucoes : Bool) : Option Coima :=
  coimaSe (retomaMarcha && !(assinalouImediatamenteAntes && precaucoes)) (eur 60 300)

/-- The priority of the bus does not excuse its driver: both can be sanctioned for the same departure. -/
theorem art20_ambos_infringem :
    (coimaArt20Outros .dentro true false false false).isSome = true ∧
    (coimaArt20Transporte true false true).isSome = true := by decide

inductive Manobra
  | reduzirVelocidade | parar | estacionar | mudarDirecao | mudarVia | iniciarUltrapassagem | inverterMarcha
  /-- Anything that n.º 1 does not list. -/
  | outra
  deriving DecidableEq, Repr

/-- Source: Lei 72/2013 [anexo] art. 21 n.º 1 (vigor 1900-01-01). Manoeuvres that must be signalled in advance. -/
def exigeSinal : Manobra → Bool
  | .outra => false
  | _ => true

/-- Source: Lei 72/2013 [anexo] art. 21 n.º 1, 2 e 3 (vigor 1900-01-01). The signal must be given with the necessary
advance, last during the manoeuvre and stop as soon as it ends; otherwise 60 to 300 euros. -/
def coimaArt21 (m : Manobra) (comAntecedencia mantidoDurante cessouNoFim : Bool) : Option Coima :=
  coimaSe (exigeSinal m && !(comAntecedencia && mantidoDurante && cessouNoFim)) (eur 60 300)

/-! ## Arts. 22 and 23 — sound and light signals -/

inductive Local22 | curva | cruzamento | entroncamento | lomba | outro
  deriving DecidableEq, Repr

/-- What "de visibilidade reduzida" qualifies in art. 22 n.º 2 b). -/
inductive Qualificador | todosOsLocais | soLombas
  deriving DecidableEq, Repr

structure SinalSonoro where
  zona : Zona
  breve : Bool
  perigoIminente : Bool
  /-- To warn a driver of the intention to overtake. -/
  prevenirUltrapassagem : Bool
  lugar : Local22
  /-- Metres of carriageway seen in full width (art. 19). -/
  extensaoVisivel : Nat
  /-- Police vehicle, or vehicle travelling on rescue or on an urgent service of public interest (n.º 3). -/
  policiaOuSocorro : Bool

def localPermite (q : Qualificador) (l : Local22) (extensao : Nat) : Bool :=
  match l, q with
  | .outro, _ => false
  | .lomba, _ => visibilidadeReduzida extensao
  | _, .todosOsLocais => visibilidadeReduzida extensao
  | _, .soLombas => true

/-- Source: Lei 72/2013 [anexo] art. 22 n.º 2 (vigor 2021-01-08). Sound signals only in imminent danger or, outside
localities, to warn of overtaking and in bends, crossroads, junctions and humps of reduced visibility. -/
def sonoroPermitido (q : Qualificador) (s : SinalSonoro) : Bool :=
  s.perigoIminente ||
  (decide (s.zona = .fora) && (s.prevenirUltrapassagem || localPermite q s.lugar s.extensaoVisivel))

/-- Source: Lei 72/2013 [anexo] art. 22 n.º 1, 3 e 7 (vigor 2021-01-08). 60 to 300 euros when the signal is not short or not
permitted; the signals of police and rescue vehicles are excepted from both rules. -/
def coimaArt22n7 (q : Qualificador) (s : SinalSonoro) : Option Coima :=
  coimaSe (!s.policiaOuSocorro && (!s.breve || !sonoroPermitido q s)) (eur 60 300)

/-- The two readings of n.º 2 b) give different results exactly for a short signal of an ordinary vehicle, outside
localities, with no danger and no overtaking, in a bend, crossroads or junction with 50 m or more of visibility. -/
theorem art22_leituras_iff (s : SinalSonoro) :
    coimaArt22n7 .todosOsLocais s ≠ coimaArt22n7 .soLombas s ↔
      s.policiaOuSocorro = false ∧ s.breve = true ∧ s.zona = .fora ∧ s.perigoIminente = false ∧
      s.prevenirUltrapassagem = false ∧ (s.lugar = .curva ∨ s.lugar = .cruzamento ∨ s.lugar = .entroncamento) ∧
      50 ≤ s.extensaoVisivel := by
  obtain ⟨z, b, p, u, l, x, e⟩ := s
  by_cases h : x < 50
  · have h' : ¬ 50 ≤ x := by omega
    cases z <;> cases b <;> cases p <;> cases u <;> cases l <;> cases e <;>
      simp [coimaArt22n7, sonoroPermitido, localPermite, visibilidadeReduzida, coimaSe, h, h']
  · have h' : 50 ≤ x := by omega
    cases z <;> cases b <;> cases p <;> cases u <;> cases l <;> cases e <;>
      simp [coimaArt22n7, sonoroPermitido, localPermite, visibilidadeReduzida, coimaSe, h, h']

/-- Vehicles for the rules on special warning devices. -/
inductive VeiculoAvisador
  | policia
  /-- Assigned to rescue or to an urgent service of public interest. -/
  | socorroOuUrgente
  /-- Used in the specific training of the drivers of the two above. -/
  | formacao
  /-- Motor vehicle whose service requires stopping on the road or moving slowly, including agricultural or forestry
  tractors and machines and industrial machines (art. 23 n.º 4). -/
  | paragemOuMarchaLenta
  | outro
  deriving DecidableEq, Repr

/-- Immediate removal of the device, or seizure of the vehicle's identification document until it is removed. -/
inductive MedidaImediata | remocaoEApreensao | apreensaoDocumentoAteRemocao
  deriving DecidableEq, Repr

structure SancaoAvisador where
  coima : Coima
  perdaDosObjetos : Bool
  medida : MedidaImediata
  deriving DecidableEq, Repr

/-- Source: Lei 72/2013 [anexo] art. 22 n.º 8 (vigor 2021-01-08) and art. 23 n.º 7 (vigor 2021-01-08). 500 to 2500 euros,
loss of the objects, and their immediate removal and seizure or, if not possible, seizure of the vehicle document until
they are removed (then with the necessary adaptations of article 161 n.º 5). -/
def sancaoAvisador (remocaoImediataPossivel : Bool) : SancaoAvisador :=
  ⟨eur 500 2500, true, if remocaoImediataPossivel then .remocaoEApreensao else .apreensaoDocumentoAteRemocao⟩

/-- Source: Lei 72/2013 [anexo] art. 22 n.º 5 (vigor 2021-01-08). Vehicles that may use special sound devices. -/
def podeAvisadorSonoro : VeiculoAvisador → Bool
  | .policia | .socorroOuUrgente | .formacao => true
  | .paragemOuMarchaLenta | .outro => false

/-- Source: Lei 72/2013 [anexo] art. 22 n.º 6 e 8 (vigor 2021-01-08). In any other vehicle it is forbidden to install or use
the special sound devices, or to emit sounds that may be confused with theirs. -/
def sancaoArt22n8 (v : VeiculoAvisador) (instalaOuUsa emiteSomConfundivel remocaoImediataPossivel : Bool) :
    Option SancaoAvisador :=
  if !podeAvisadorSonoro v && (instalaOuUsa || emiteSomConfundivel) then some (sancaoAvisador remocaoImediataPossivel)
  else none

/-- The signal that a driver gives. -/
inductive Sinal
  | sonoro
  /-- Light signal: high and low beams used alternately; whether it dazzles. -/
  | luminoso (alternaMaximosEMedios encandeia : Bool)
  deriving DecidableEq, Repr

/-- Light signals as described in n.º 1: alternate use of high and low beams, never dazzling. -/
def Sinal.luminosoRegular : Sinal → Bool
  | .sonoro => false
  | .luminoso alterna encandeia => alterna && !encandeia

/-- Source: Lei 72/2013 [anexo] art. 23 n.º 1 (vigor 2021-01-08). Outside localities, with the lights on for lack of
visibility, a light signal may (not must) replace the sound signal. -/
def luminosoPodeSubstituir (z : Zona) (luzesAcesasPorInsuficiencia : Bool) (s : Sinal) : Bool :=
  decide (z = .fora) && luzesAcesasPorInsuficiencia && s.luminosoRegular

/-- Source: Lei 72/2013 [anexo] art. 23 n.º 2 (vigor 2021-01-08). Inside localities at night the replacement is mandatory:
a sound signal, or a light signal not given as n.º 1 says, is a breach. -/
def violaArt23n2 (z : Zona) (noite : Bool) (s : Sinal) : Bool :=
  decide (z = .dentro) && noite && !s.luminosoRegular

/-- Source: Lei 72/2013 [anexo] art. 23 n.º 6, for n.º 2 (vigor 2021-01-08). 60 to 300 euros. -/
def coimaArt23n2 (z : Zona) (noite : Bool) (s : Sinal) : Option Coima := coimaSe (violaArt23n2 z noite s) (eur 60 300)

/-- At night inside a locality every sound signal is sanctioned by art. 23, also the one that art. 22 n.º 2 a) allows
because of imminent danger. Neither n.º 2 of art. 23 nor its other paragraphs repeat the exception of art. 22 n.º 3. -/
theorem noite_localidade_sem_sonoros (q : Qualificador) (s : SinalSonoro) (hz : s.zona = .dentro)
    (hb : s.breve = true) (hp : s.perigoIminente = true) :
    coimaArt22n7 q s = none ∧ coimaArt23n2 s.zona true .sonoro = some (eur 60 300) := by
  constructor
  · simp [coimaArt22n7, sonoroPermitido, coimaSe, hb, hp]
  · rw [hz]; decide

/-- Source: Lei 72/2013 [anexo] art. 23 n.º 3 e 4 (vigor 2021-01-08). Vehicles that may (n.º 3) or must (n.º 4) have special
light devices. -/
def podeAvisadorLuminoso : VeiculoAvisador → Bool
  | .outro => false
  | _ => true

/-- State and use of the special light device of a vehicle. -/
structure AvisadorLuminoso where
  instalado : Bool
  funcionaBem : Bool
  emUso : Bool
  /-- The situation calls for its use (for n.º 4: the vehicle stops or moves slowly because of its service). -/
  necessario : Bool

/-- Source: Lei 72/2013 [anexo] art. 23 n.º 4 e 8 (vigor 2021-01-08). Vehicles that stop or move slowly because of their
service must have the device and use it; one that does not work, or works badly, counts as missing. -/
def violaArt23n4 (v : VeiculoAvisador) (a : AvisadorLuminoso) : Bool :=
  decide (v = .paragemOuMarchaLenta) && (!(a.instalado && a.funcionaBem) || (a.necessario && !a.emUso))

/-- Source: Lei 72/2013 [anexo] art. 23 n.º 5 b) (vigor 2021-01-08). Use of the device when there is no need for it. -/
def violaArt23n5b (a : AvisadorLuminoso) : Bool := a.emUso && !a.necessario

/-- Source: Lei 72/2013 [anexo] art. 23 n.º 6, for n.º 4 and n.º 5 b) (vigor 2021-01-08). 60 to 300 euros. -/
def coimaArt23n6 (v : VeiculoAvisador) (a : AvisadorLuminoso) : Option Coima :=
  coimaSe (violaArt23n4 v a || violaArt23n5b a) (eur 60 300)

/-- Source: Lei 72/2013 [anexo] art. 23 n.º 5 a) e n.º 7 (vigor 2021-01-08). Installing or using the device in any vehicle
not covered by n.os 3 and 4. -/
def sancaoArt23n7 (v : VeiculoAvisador) (a : AvisadorLuminoso) (remocaoImediataPossivel : Bool) : Option SancaoAvisador :=
  if !podeAvisadorLuminoso v && (a.instalado || a.emUso) then some (sancaoAvisador remocaoImediataPossivel) else none

/-- N.os 4 and 5 b) leave no freedom of use: a service vehicle complies exactly when its device works and is on when,
and only when, there is need. -/
theorem art23_uso_exato (a : AvisadorLuminoso) :
    coimaArt23n6 .paragemOuMarchaLenta a = none ↔
      a.instalado = true ∧ a.funcionaBem = true ∧ a.emUso = a.necessario := by
  obtain ⟨i, f, u, n⟩ := a
  cases i <;> cases f <;> cases u <;> cases n <;> decide

/-- Slow service vehicles may have the light device but not the sound one. -/
theorem avisadores_diferem_iff (v : VeiculoAvisador) :
    podeAvisadorLuminoso v ≠ podeAvisadorSonoro v ↔ v = .paragemOuMarchaLenta := by cases v <;> decide

/-! ## Arts. 24 and 26 — speed and slow driving -/

/-- Source: Lei 72/2013 [anexo] art. 24 n.º 1, 2 e 3 (vigor 1900-01-01). 120 to 600 euros when the speed, given users, road,
vehicle, load, weather, traffic and other relevant circumstances, does not allow foreseeable manoeuvres or stopping in
the free and visible space ahead in safety; or when the driver slows suddenly without first checking that this is not
dangerous to others, except in imminent danger. -/
def coimaArt24 (manobrasEmSeguranca paraNoEspacoVisivel reduziuSubitamente certificouSe perigoIminente : Bool) :
    Option Coima :=
  coimaSe (!(manobrasEmSeguranca && paraNoEspacoVisivel) || (reduziuSubitamente && !certificouSe && !perigoIminente))
    (eur 120 600)

/-- Source: Lei 72/2013 [anexo] art. 26 n.º 1 e 2 (vigor 1900-01-01). 60 to 300 euros for driving so slowly that it hampers
other users without justification, unless a graver sanction applies. -/
def coimaArt26 (embaracoPorLentidao justificado maisGrave : Bool) : Option Coima :=
  if embaracoPorLentidao && !justificado then residual maisGrave (eur 60 300) else none

end Law.Acts.Lei_72_2013.P001
