import Law.Common
import Law.Prazos.Counting

/-!
# Lei n.º 27/2007 (Lei da Televisão e dos Serviços Audiovisuais a Pedido) — batch 003

## Formalized
Arts. 76 and 77 (frames of the coimas for grave and very grave offences, which provisions fall in each class, the
reductions for local services and for negligence, the suspension of 1 to 10 days, the retransmission rule of art. 77
n.º 2), 79 (accessory suspension of the right of antenna), 80 (special attenuation and dispensation), 81 (special
aggravation), 82 (revocation of the licence), 83 (suspension of the execution), 84 (abridged procedure, 20 days of
defence), 86-C n.ºs 2 and 3 (transmission of information and the two-month answer), 93 n.º 3 (split of the coimas),
93-A (triennial report), 94 (reserve of capacity and its 60-day deadline).

## Modelling choices
* Money is in cents (`Cents`). A frame (`Frame`) keeps its bounds over a denominator, so "reduzidos para um terço", "a
  metade", "em um terço" and "para o dobro" are exact and compose without rounding: the amount `x` is admissible when
  `minN ≤ x * den ≤ maxN`. The statute fixes only the frame; the amount inside it is for the Conselho Regulador.
* An infringed provision is a `Disp` (article, suffix letter, number, alínea, and an `aspect` where one article number
  holds two duties, e.g. the deadline and the right of art. 66 n.º 1). The lists of arts. 76 and 77 are tables of
  `Entry` (a missing number list means the whole article). `classify` says grave, very grave, or neither (light or
  outside this batch).
* The reductions are multiplicative, so their order does not matter. Art. 76 n.º 3 and 77 n.º 5 apply "aos números
  anteriores", which is read as including the local reduction of art. 76 n.º 2 and 77 n.º 4.
* Art. 80 n.º 1 a) refers to art. 18 n.º 3 of DL 433/82 (RGCO), whose text in the DB says that on special attenuation the
  maximum and minimum limits are reduced to half; that is what is used for grave offences. For very grave offences art.
  80 n.º 1 b) reduces by one third (limits times 2/3).
* "Circumstances from which the general law makes depend" the special attenuation, the dispensation, or the suspension
  of the execution, and "motivos atendíveis", are `Bool` inputs.
* Dates: "há menos de um ano" (arts. 81, 83) and "dois anos" (art. 82 n.º 2) are counted in calendar months with
  `Law.Prazos.addMonths`; day periods (arts. 84, 94) are calendar days from the starting day, the starting day excluded.
* Art. 82 n.º 2 is modelled as a chain: each earlier condemnation counts only if the next one came within two years of
  it (`chainLen`). The other reading (every earlier condemnation within two years of the new one, `countWithin`) is also
  defined, and `chain_vs_within` gives a case where they differ.
* Art. 93-A: "até 30 de novembro de 2022 e, posteriormente, de três em três anos" is read as due dates 30 November of
  2022, 2025, 2028, ...

## Findings
None. `graves_muitoGraves_disjoint` shows that no provision appears in both lists; `frames_overlap` shows that the frames
of grave and very grave offences overlap (so the amount does not reveal the class), which is a design choice rather than
an inconsistency.

## Left out
Art. 80 n.º 1 a) for light offences (frame of light offences is in another batch). Art. 82 n.º 3 and 5 only as "pode"
conditions (the gravity and "reiterada" judgments are inputs). Art. 84: the content of the defence and of the evidence.
Art. 86-C n.º 1 (duty to cooperate; no decidable condition). Art. 93 n.ºs 1 and 2 (competence).
-/

namespace Law.Acts.Lei_27_2007.P003

open Law Law.Date Law.Prazos

/-- Euros to cents. -/
def eur (x : Int) : Cents := 100 * x

/-! ## Frames -/

/-- A coima frame: the bounds are `minN / den` and `maxN / den` cents. -/
structure Frame where
  minN : Int
  maxN : Int
  den : Nat
  deriving DecidableEq, Repr

/-- The amount `x` (cents) lies within the frame. -/
def Frame.admissible (f : Frame) (x : Cents) : Bool :=
  decide (f.minN ≤ x * f.den) && decide (x * f.den ≤ f.maxN)

/-- Multiply both bounds by `num / d`. -/
def Frame.scale (f : Frame) (num : Nat) (d : Nat) : Frame := ⟨f.minN * num, f.maxN * num, f.den * d⟩

/-- Gravity of an offence (light offences are in another batch). -/
inductive Gravidade
  | grave
  | muitoGrave
  deriving DecidableEq, Repr

/-- Source: Lei 27/2007 [corpo] art. 76 n.º 1 (vigor 2021-02-17). Grave offences: coima from 20 000 to 150 000 euros. -/
def frameGrave : Frame := ⟨eur 20000, eur 150000, 1⟩

/-- Source: Lei 27/2007 [corpo] art. 77 n.º 1 (vigor 2021-02-17). Very grave offences: coima from 75 000 to 375 000
euros. -/
def frameMuitoGrave : Frame := ⟨eur 75000, eur 375000, 1⟩

/-- Source: Lei 27/2007 [corpo] art. 76 n.º 1 (vigor 2021-02-17). Base frame of each gravity. -/
def frameBase : Gravidade → Frame
  | .grave => frameGrave
  | .muitoGrave => frameMuitoGrave

/-- Source: Lei 27/2007 [corpo] art. 76 n.º 2 (vigor 2021-02-17). Local-coverage programme services: both limits reduced
to a third (art. 77 n.º 4 says the same for very grave offences). -/
def Frame.local (f : Frame) : Frame := f.scale 1 3

/-- Source: Lei 27/2007 [corpo] art. 76 n.º 3 (vigor 2021-02-17). Negligence is punishable, with both limits reduced to
half (art. 77 n.º 5 says the same for very grave offences). -/
def Frame.negligent (f : Frame) : Frame := f.scale 1 2

/-- Source: Lei 27/2007 [corpo] art. 80 n.º 1 (vigor 1900-01-01). Special attenuation: a grave offence has its limits
halved (art. 18 n.º 3 RGCO, by reference); a very grave offence has its limits reduced by one third. -/
def Frame.attenuated (f : Frame) : Gravidade → Frame
  | .grave => f.scale 1 2
  | .muitoGrave => f.scale 2 3

/-- Source: Lei 27/2007 [corpo] art. 81 (vigor 1900-01-01). Special aggravation: minimum and maximum of the coima are
doubled. -/
def Frame.aggravated (f : Frame) : Frame := f.scale 2 1

/-- The circumstances that change the frame. -/
structure Circ where
  /-- Programme service of local coverage (art. 76 n.º 2, 77 n.º 4). -/
  localCoverage : Bool := false
  /-- The offence is negligent (art. 76 n.º 3, 77 n.º 5). -/
  negligence : Bool := false
  /-- Circumstances of the special attenuation are present (art. 80 n.º 1). -/
  attenuation : Bool := false
  /-- Special aggravation of art. 81 applies. -/
  aggravation : Bool := false

/-- Source: Lei 27/2007 [corpo] art. 76 n.º 1 a 3 (vigor 2021-02-17). Frame of the coima of an offence of the given
gravity after the reductions of arts. 76 n.ºs 2, 3, 77 n.ºs 4, 5, 80 n.º 1 and the aggravation of art. 81. -/
def frame (g : Gravidade) (c : Circ) : Frame :=
  let f := frameBase g
  let f := if c.localCoverage then f.local else f
  let f := if c.negligence then f.negligent else f
  let f := if c.attenuation then f.attenuated g else f
  if c.aggravation then f.aggravated else f

/-- Source: Lei 27/2007 [corpo] art. 77 n.º 1 (vigor 2021-02-17). Whether `x` cents is a lawful coima. -/
def coimaAdmissible (g : Gravidade) (c : Circ) (x : Cents) : Bool := (frame g c).admissible x

/-! ## Which provisions are grave and very grave (arts. 76 and 77) -/

/-- An infringed provision. `suf`: 0 none, 1 = A, 2 = B, 3 = C, 4 = D. -/
structure Disp where
  art : Nat
  suf : Nat := 0
  n : Option Nat := none
  al : Option Char := none
  aspect : Option String := none
  deriving DecidableEq, Repr

/-- A row of the lists of arts. 76 and 77; `none` means "the whole article / number". -/
structure Entry where
  art : Nat
  suf : Nat := 0
  ns : Option (List Nat) := none
  als : Option (List Char) := none
  aspect : Option String := none

/-- The row covers the provision. -/
def Entry.covers (e : Entry) (d : Disp) : Bool :=
  e.art == d.art && e.suf == d.suf &&
  (match e.ns with
    | none => true
    | some l => match d.n with | some n => l.contains n | none => false) &&
  (match e.als with
    | none => true
    | some l => match d.al with | some a => l.contains a | none => false) &&
  (match e.aspect with
    | none => true
    | some a => d.aspect == some a)

private def overlapL {α : Type} [BEq α] : Option (List α) → Option (List α) → Bool
  | some a, some b => a.any (fun x => b.contains x)
  | _, _ => true

/-- Two rows may cover a common provision. -/
def Entry.overlaps (e e' : Entry) : Bool :=
  e.art == e'.art && e.suf == e'.suf && overlapL e.ns e'.ns && overlapL e.als e'.als &&
  (match e.aspect, e'.aspect with | some a, some b => a == b | _, _ => true)

/-- Source: Lei 27/2007 [corpo] art. 76 n.º 1 (vigor 2021-02-17). The provisions whose breach is a grave offence:
alínea a) (the long list), b) art. 68 n.º 1 (omission of the information), c) art. 20, art. 60 n.º 1 second part, the
deadlines of arts. 66 n.º 1 and 68 n.º 6, d) the conditions of art. 41-D n.º 1, e) arts. 30 n.º 3 and 34-A n.ºs 2, 4
(for television and on-demand operators), f) art. 10-A (integrity of programmes). -/
def graves : List Entry :=
  [ { art := 25, ns := some [1, 6, 8, 9] }, { art := 27, ns := some [4, 10] },
    { art := 30, ns := some [1, 3] }, { art := 32, ns := some [5] }, { art := 33, ns := some [4, 5] },
    { art := 35 }, { art := 36 }, { art := 37 }, { art := 40 }, { art := 40, suf := 1 },
    { art := 40, suf := 2, ns := some [1, 2, 3, 4, 5] }, { art := 41 }, { art := 41, suf := 1 },
    { art := 41, suf := 2, ns := some [1, 3] }, { art := 41, suf := 4, ns := some [2, 3] },
    { art := 43 }, { art := 44, ns := some [1, 2, 3] }, { art := 49 }, { art := 59, ns := some [4] },
    { art := 61, ns := some [1, 4] }, { art := 64, ns := some [2, 3] }, { art := 69 },
    { art := 69, suf := 2, ns := some [1], als := some ['d', 'e', 'f', 'g', 'h', 'i', 'j'] },
    { art := 92, ns := some [1] },
    { art := 68, ns := some [1], aspect := some "omissão" },
    { art := 20 }, { art := 60, ns := some [1], aspect := some "segunda parte" },
    { art := 66, ns := some [1], aspect := some "prazo" },
    { art := 68, ns := some [6], aspect := some "prazo" },
    { art := 41, suf := 4, ns := some [1], aspect := some "condições" },
    { art := 34, suf := 1, ns := some [2, 4] }, { art := 10, suf := 1 } ]

/-- Source: Lei 27/2007 [corpo] art. 77 n.º 1 (vigor 2021-02-17). The provisions whose breach is a very grave offence
(alínea a), the right of art. 66 n.º 1 (alínea c), and the denial of the right of antenna of art. 59 n.º 1 (alínea e)). -/
def muitoGraves : List Entry :=
  [ { art := 4, suf := 2, ns := some [3, 4] }, { art := 7, ns := some [2] }, { art := 11 }, { art := 12 },
    { art := 21, ns := some [1] }, { art := 25, ns := some [2, 3] }, { art := 27, ns := some [2, 3, 5] },
    { art := 31 }, { art := 32, ns := some [2, 6] }, { art := 33, ns := some [1, 3] },
    { art := 34, suf := 1, ns := some [5] }, { art := 39, ns := some [1] }, { art := 60, ns := some [2] },
    { art := 69, suf := 1 },
    { art := 69, suf := 2, ns := some [1], als := some ['a', 'b', 'c'] },
    { art := 69, suf := 2, ns := some [2, 3] }, { art := 69, suf := 3 },
    { art := 30, ns := some [2] }, { art := 66, ns := some [1], aspect := some "direito" },
    { art := 59, ns := some [1], aspect := some "negação" } ]

/-- An offence: a provision, or one of the two alíneas of art. 77 n.º 1 that name no article. -/
inductive Infracao
  | disp (d : Disp)
  /-- art. 77 n.º 1 b): breach of the coverage guarantees and phasing obligations. -/
  | coberturaFaseamento
  /-- art. 77 n.º 1 d): exploitation of a television programme service by someone other than the licence holder. -/
  | exploracaoPorOutraEntidade
  deriving DecidableEq

/-- Source: Lei 27/2007 [corpo] art. 76 n.º 1 (vigor 2021-02-17). The offence is in the list of grave offences. -/
def isGrave : Infracao → Bool
  | .disp d => graves.any (·.covers d)
  | _ => false

/-- Source: Lei 27/2007 [corpo] art. 77 n.º 1 (vigor 2021-02-17). The offence is in the list of very grave offences. -/
def isMuitoGrave : Infracao → Bool
  | .disp d => muitoGraves.any (·.covers d)
  | _ => true

/-- Source: Lei 27/2007 [corpo] art. 77 n.º 1 (vigor 2021-02-17). Gravity of an offence, `none` when it is in neither
list (light, or outside this batch). -/
def classify (i : Infracao) : Option Gravidade :=
  if isMuitoGrave i then some .muitoGrave else if isGrave i then some .grave else none

/-- Source: Lei 27/2007 [corpo] art. 77 n.º 2 (vigor 2021-02-17). Retransmission of services or programmes that breach
art. 27 n.ºs 2 and 3 is punishable with the coima of n.º 1 when (a) the rights were acquired knowing their nature, or
(b) the content comes from a non-EU country, the breach is manifest and notorious, and the distributor does not make
access impossible. -/
def retransmissaoPunivel (viola27 conhecimento extraUE manifesta distribuidorImpossibilita : Bool) : Bool :=
  viola27 && (conhecimento || (extraUE && manifesta && !distribuidorImpossibilita))

/-- Source: Lei 27/2007 [corpo] art. 77 n.º 3 (vigor 2021-02-17). Days of suspension (minimum, maximum) that accompany
the coima of n.º 1: 1 to 10, the licence or authorisation of the programme service or the transmission of the
programme (a), or the availability of the whole catalogue or programme of an on-demand service (b). -/
def suspensaoDias : Nat × Nat := (1, 10)

/-- Source: Lei 27/2007 [corpo] art. 77 n.º 3 (vigor 2021-02-17). The suspension is mandatory with a very grave coima
(it is the consequence of "a aplicação das coimas previstas no n.º 1"); under special attenuation it may be left out
(art. 80 n.º 1 b)). -/
def suspensaoObrigatoria (g : Gravidade) (atenuacaoEspecial : Bool) : Bool :=
  g == .muitoGrave && !atenuacaoEspecial

/-- Source: Lei 27/2007 [corpo] art. 81 (vigor 1900-01-01). The suspension limits are doubled as well. -/
def suspensaoLimites (aggravation : Bool) : Nat × Nat :=
  if aggravation then (2 * suspensaoDias.1, 2 * suspensaoDias.2) else suspensaoDias

/-- Source: Lei 27/2007 [corpo] art. 77 n.º 3 (vigor 2021-02-17). The number of days lies within the limits. -/
def suspensaoAdmissible (aggravation : Bool) (dias : Nat) : Bool :=
  decide ((suspensaoLimites aggravation).1 ≤ dias) && decide (dias ≤ (suspensaoLimites aggravation).2)

/-! ## Art. 79 -/

/-- The provisions of art. 77 n.º 1 a) named by art. 79: art. 27 n.ºs 2 and 3, art. 60 n.º 2. -/
def violaAntena (d : Disp) : Bool :=
  d.art == 27 && d.suf == 0 && (d.n == some 2 || d.n == some 3) ||
  d.art == 60 && d.suf == 0 && d.n == some 2

/-- Source: Lei 27/2007 [corpo] art. 79 (vigor 1900-01-01). Accessory sanction: when the breach of art. 27 n.ºs 2, 3 or
art. 60 n.º 2 is committed in the exercise of the right of antenna, the right is suspended for 3 to 12 months (6 to 12
months on recidivism), according to gravity, besides other sanctions. `none` when it does not apply. -/
def suspensaoDireitoAntena (d : Disp) (noExercicioDoDireito reincidente : Bool) : Option (Nat × Nat) :=
  if violaAntena d && noExercicioDoDireito then some (if reincidente then (6, 12) else (3, 12)) else none

/-! ## Art. 80 -/

/-- Source: Lei 27/2007 [corpo] art. 80 n.º 2 (vigor 1900-01-01). For a light offence the agent may be dispensed from
the coima if the circumstances from which the general penal law makes the dispensation depend are present. -/
def podeDispensarCoimaLeve (leve circunstanciasDispensa : Bool) : Bool := leve && circunstanciasDispensa

/-- Source: Lei 27/2007 [corpo] art. 80 n.º 3 (vigor 1900-01-01). The operator may be dispensed from the coima for
exceeding the advertising limits of art. 40 when the excess occurred occasionally, for exceptional and duly justified
reasons (e.g. unforeseen delay or extension of the broadcast), and the cumulative limit over that hour, the previous
and the next was respected. -/
def podeDispensarPublicidade (violaLimiteArt40 pontual motivoExcepcionalJustificado limiteAcumuladoRespeitado : Bool) :
    Bool :=
  violaLimiteArt40 && pontual && motivoExcepcionalJustificado && limiteAcumuladoRespeitado

/-! ## Art. 81 -/

/-- Source: Lei 27/2007 [corpo] art. 81 (vigor 1900-01-01). Special aggravation: the operator commits an offence after
having been sanctioned, less than a year ago, for another offence under this law (`anterior` is the date of that
sanction, `cometida` the date of the new offence). -/
def agravacaoEspecial (anterior : Option Date) (cometida : Date) : Bool :=
  match anterior with
  | none => false
  | some p => decide (p < cometida) && decide (cometida < addMonths p 12)

/-! ## Art. 82 -/

/-- Source: Lei 27/2007 [corpo] art. 82 n.º 1 (vigor 1900-01-01). Provisions whose breach, in a television service
already the object of two other offences of the same gravity, may lead to revocation. -/
def lista82 : List Entry :=
  [ { art := 7, ns := some [2] }, { art := 21, ns := some [1] }, { art := 25, ns := some [2, 3] },
    { art := 27, ns := some [2, 3] }, { art := 31 }, { art := 32, ns := some [2, 6] },
    { art := 33, ns := some [1] }, { art := 39, ns := some [1] }, { art := 59, ns := some [1] },
    { art := 60, ns := some [2] }, { art := 66, ns := some [1] } ]

/-- The offence is one of art. 82 n.º 1 (including breach of coverage and phasing obligations). -/
def listada82 : Infracao → Bool
  | .disp d => lista82.any (·.covers d)
  | .coberturaFaseamento => true
  | .exploracaoPorOutraEntidade => false

/-- Source: Lei 27/2007 [corpo] art. 82 n.º 2 (vigor 1900-01-01). Number of earlier condemnations that still count,
read as a chain: `cur` is the date of the condemnation for the latest offence, `priors` the dates of the earlier
condemnations of the same gravity, latest first. An offence stops counting (and so do all older ones) when more than two
years passed between its condemnation and the next. -/
def chainLen : Date → List Date → Nat
  | _, [] => 0
  | cur, p :: rest => if cur ≤ addMonths p 24 then 1 + chainLen p rest else 0

/-- Source: Lei 27/2007 [corpo] art. 82 n.º 2 (vigor 1900-01-01). Second reading: each earlier condemnation counts when
it is within two years of the new one. -/
def countWithin (cur : Date) (priors : List Date) : Nat :=
  (priors.filter (fun p => decide (cur ≤ addMonths p 24))).length

/-- Source: Lei 27/2007 [corpo] art. 82 n.º 1 (vigor 1900-01-01). Revocation of the licence or authorisation of a
television programme service is possible for a listed breach when two other offences of the same gravity are still
counted (art. 82 n.º 2). -/
def podeRevogarReincidencia (i : Infracao) (servicoTelevisivo : Bool) (cur : Date) (priors : List Date) : Bool :=
  servicoTelevisivo && listada82 i && decide (2 ≤ chainLen cur priors)

/-- Source: Lei 27/2007 [corpo] art. 82 n.º 3 (vigor 1900-01-01). Breach of art. 12 or art. 30 n.º 2 may, given the
gravity of the offence, lead to revocation (the gravity judgment is `gravidadeJustifica`). -/
def podeRevogarArt12ou30 (d : Disp) (gravidadeJustifica : Bool) : Bool :=
  gravidadeJustifica && (d.art == 12 && d.suf == 0 || d.art == 30 && d.suf == 0 && d.n == some 2)

/-- Source: Lei 27/2007 [corpo] art. 82 n.º 4 (vigor 1900-01-01). After a breach of art. 20 the ERC may fix a new
deadline for the start of broadcasting; once it has passed (`hoje` after it) without the broadcasts having started by
then, the licence or authorisation "é revogada". -/
def revogadaPorFaltaDeInicio (novoPrazo : Date) (inicio : Option Date) (hoje : Date) : Bool :=
  decide (novoPrazo < hoje) &&
  (match inicio with | none => true | some i => decide (novoPrazo < i))

/-- Source: Lei 27/2007 [corpo] art. 82 n.º 5 e 6 (vigor 1900-01-01). Revocation may follow repeated breach of art. 73
n.º 1 a), b) or c), or a breach of art. 73 n.º 1 d) (one breach is enough). `reiterada` is the judgment of repetition. -/
def podeRevogarArt73 (alinea : Char) (reiterada : Bool) : Bool :=
  (['a', 'b', 'c'].contains alinea && reiterada) || alinea == 'd'

/-! ## Art. 83 -/

/-- Source: Lei 27/2007 [corpo] art. 83 n.º 1 (vigor 1900-01-01). The execution of the suspension may be suspended if the
conditions of the general penal law for suspending sentences are met and the operator was not sanctioned for an offence
within the year before the decision (`ultima` is the date of the last sanction). -/
def podeSuspenderExecucao (pressupostosPenais : Bool) (ultima : Option Date) (decisao : Date) : Bool :=
  pressupostosPenais &&
  (match ultima with | none => true | some u => decide (addMonths u 12 ≤ decisao))

/-- Source: Lei 27/2007 [corpo] art. 83 n.º 1 (vigor 1900-01-01). The suspension of execution lasts from three months to a
year. -/
def periodoSuspensaoExecucaoAdmissible (meses : Nat) : Bool := decide (3 ≤ meses) && decide (meses ≤ 12)

/-- Source: Lei 27/2007 [corpo] art. 83 n.º 2 (vigor 1900-01-01). The good-conduct bond that may be required: from 20 000 to
150 000 euros (its place in the frame depends on the length of the suspension). -/
def caucao : Frame := ⟨eur 20000, eur 150000, 1⟩

/-- Source: Lei 27/2007 [corpo] art. 83 n.º 3 (vigor 1900-01-01). The suspension of execution is always revoked when,
during its period, the offender commits a very grave offence. -/
def execucaoRevogada (inicio : Date) (meses : Nat) (g : Gravidade) (cometida : Date) : Bool :=
  g == .muitoGrave && decide (inicio ≤ cometida) && decide (cometida ≤ addMonths inicio meses)

/-- The effect of revocation of the suspension of execution. -/
structure Efeito83 where
  cumpreSuspensao : Bool
  caucaoPerdida : Bool
  deriving DecidableEq, Repr

/-- Source: Lei 27/2007 [corpo] art. 83 n.º 4 (vigor 1900-01-01). Revocation means the suspension whose execution had been
suspended is served and the bond is forfeited (if one was given). -/
def efeitoRevogacao (revogada temCaucao : Bool) : Efeito83 := ⟨revogada, revogada && temCaucao⟩

/-! ## Art. 84 -/

/-- Source: Lei 27/2007 [corpo] art. 84 n.º 1 (vigor 1900-01-01). The abridged procedure applies to a breach of art. 40
n.ºs 1 and 2, and to any other where the ERC has a recording or other automated record of the facts. -/
def processoAbreviado (viola40n1ou2 temRegistoAutomatizado : Bool) : Bool := viola40n1ou2 || temRegistoAutomatizado

/-- Source: Lei 27/2007 [corpo] art. 84 n.º 1 (vigor 1900-01-01). The notification must give (a) the facts, (b) the law
infringed, (c) the applicable sanctions and (d) the time allowed for the defence. -/
def notificacaoCompleta (factos legislacao sancoes prazoDefesa : Bool) : Bool :=
  factos && legislacao && sancoes && prazoDefesa

/-- Source: Lei 27/2007 [corpo] art. 84 n.º 2 (vigor 1900-01-01). Last day for the written defence: 20 days from the
notification. -/
def ultimoDiaDefesa (notificacao : Date) : Date := notificacao.addDays 20

/-- Source: Lei 27/2007 [corpo] art. 84 n.º 2 (vigor 1900-01-01). The defence is on time. -/
def defesaTempestiva (notificacao apresentacao : Date) : Bool :=
  decide (notificacao ≤ apresentacao) && decide (apresentacao ≤ ultimoDiaDefesa notificacao)

/-! ## Art. 86-C -/

/-- Source: Lei 27/2007 [corpo] art. 86-C n.º 2 (vigor 2021-02-17). The ERC must pass the information to the regulator of
the targeted Member State when the audiovisual media provider is under Portuguese jurisdiction and the service is
directed wholly or mainly at the public of another Member State. -/
def deveTransmitirInformacao (jurisdicaoPortuguesa dirigidoAOutroEstado : Bool) : Bool :=
  jurisdicaoPortuguesa && dirigidoAOutroEstado

/-- Source: Lei 27/2007 [corpo] art. 86-C n.º 3 (vigor 2021-02-17). The ERC answers a request from another Member State's
regulator within two months, unless bound by a shorter deadline. -/
def prazoRespostaERC (recebido : Date) (prazoMaisCurto : Option Date) : Date :=
  let base := addMonths recebido 2
  match prazoMaisCurto with
  | none => base
  | some p => if p < base then p else base

/-! ## Art. 93 -/

/-- Source: Lei 27/2007 [corpo] art. 93 n.º 3 (vigor 2021-02-17). Shares of the proceeds of coimas, in hundredths of a cent
(`total * pct`, exact): 60 % to the State. -/
def quotaEstado (total : Cents) : Int := total * 60

/-- Source: Lei 27/2007 [corpo] art. 93 n.º 3 (vigor 2021-02-17). 40 % to the ERC (hundredths of a cent). -/
def quotaERC (total : Cents) : Int := total * 40

/-! ## Art. 93-A -/

/-- Source: Lei 27/2007 [corpo] art. 93-A (vigor 2021-02-17). Due date of the `k`-th media-literacy report: 30 November
2022 and every three years after. -/
def relatorioDevido (k : Nat) : Date := ⟨2022 + 3 * k, 11, 30⟩

/-- Source: Lei 27/2007 [corpo] art. 93-A (vigor 2021-02-17). The `k`-th report is published (and sent to the member of the
Government) on or before its due date. -/
def relatorioTempestivo (k : Nat) (publicado : Date) : Bool := decide (publicado ≤ relatorioDevido k)

/-! ## Art. 94 -/

/-- Source: Lei 27/2007 [corpo] art. 94 n.º 2 (vigor 1900-01-01). Last day to claim the reserved capacity: 60 days after
the grant of the right to use the frequencies. -/
def ultimoDiaReserva (atribuicao : Date) : Date := atribuicao.addDays 60

/-- Source: Lei 27/2007 [corpo] art. 94 n.ºs 1 and 2 (vigor 1900-01-01). An operator that held, at the entry into force of
the law, an analogue terrestrial television programme service keeps a right to reserved transmission capacity in the
national free digital terrestrial service, lapsing if not claimed from the ERC within the 60 days. Art. 94 n.º 3: not
exercising it does not affect art. 25 n.ºs 2 and 3. -/
def reservaCapacidadeMantida (titularAnalogico : Bool) (exercidoEm : Option Date) (atribuicao : Date) : Bool :=
  titularAnalogico &&
  (match exercidoEm with
   | none => false
   | some d => decide (atribuicao ≤ d) && decide (d ≤ ultimoDiaReserva atribuicao))

/-! ## Theorems -/

/-- No provision is in both the list of grave and the list of very grave offences, so `classify` never has to choose
(arts. 76 n.º 1 and 77 n.º 1). -/
theorem graves_muitoGraves_disjoint :
    graves.all (fun e => muitoGraves.all (fun e' => !e.overlaps e')) = true := by decide

/-- Every provision of art. 82 n.º 1 is a very grave offence (with the aspect named in art. 66 n.º 1 / 59 n.º 1 that
art. 77 uses), so the revocation rule of n.º 1 never applies to a grave offence by listing. -/
theorem lista82_muitoGrave :
    ([ { art := 7, n := some 2 }, { art := 21, n := some 1 }, { art := 25, n := some 2 }, { art := 25, n := some 3 },
       { art := 27, n := some 2 }, { art := 27, n := some 3 }, { art := 31, n := some 1 },
       { art := 32, n := some 2 }, { art := 32, n := some 6 }, { art := 33, n := some 1 },
       { art := 39, n := some 1 }, { art := 59, n := some 1, aspect := some "negação" },
       { art := 60, n := some 2 }, { art := 66, n := some 1, aspect := some "direito" } ] : List Disp).all
      (fun d => classify (.disp d) == some .muitoGrave) = true := by decide

/-- Art. 66 n.º 1 holds two duties of different gravity: the deadline is grave (art. 76 n.º 1 c)), the right is very grave
(art. 77 n.º 1 c)). -/
theorem art66_two_gravities :
    classify (.disp { art := 66, n := some 1, aspect := some "prazo" }) = some .grave ∧
    classify (.disp { art := 66, n := some 1, aspect := some "direito" }) = some .muitoGrave := by decide

/-- The frames of grave and very grave offences overlap: 100 000 euros is lawful for both, so the amount does not reveal the
gravity (arts. 76 n.º 1, 77 n.º 1). -/
theorem frames_overlap :
    frameGrave.admissible (eur 100000) = true ∧ frameMuitoGrave.admissible (eur 100000) = true := by decide

/-- The minimum coima of a local, negligent, very grave offence is exactly 75 000 / 6 = 12 500 euros, below the minimum of
a grave offence in the ordinary case (arts. 77 n.ºs 4, 5). -/
theorem muitoGrave_local_negligent_min :
    (frame .muitoGrave { localCoverage := true, negligence := true }).admissible (eur 12500) = true ∧
    (frame .muitoGrave { localCoverage := true, negligence := true }).admissible (eur 12499) = false := by decide

/-- The reductions are exact: a grave local negligent offence has `x` admissible iff `120000 ≤ 6 x ≤ 900000` in cents
(arts. 76 n.ºs 2, 3). -/
theorem grave_local_negligent (x : Cents) :
    (frame .grave { localCoverage := true, negligence := true }).admissible x = true ↔
      (eur 20000 ≤ 6 * x ∧ 6 * x ≤ eur 150000) := by
  simp [frame, frameBase, frameGrave, Frame.admissible, Frame.local, Frame.negligent, Frame.scale, eur]
  rw [Int.mul_comm 6 x]

/-- The aggravation of art. 81 doubles both bounds of the frame, whatever the other circumstances (arts. 81, 76, 77). -/
theorem aggravated_doubles (g : Gravidade) (c : Circ) :
    (frame g { c with aggravation := true }).minN = 2 * (frame g { c with aggravation := false }).minN ∧
    (frame g { c with aggravation := true }).maxN = 2 * (frame g { c with aggravation := false }).maxN ∧
    (frame g { c with aggravation := true }).den = (frame g { c with aggravation := false }).den := by
  simp [frame, Frame.aggravated, Frame.scale]
  omega

/-- Art. 81 does not apply on the day of the earlier sanction, applies up to the day before the anniversary, and stops
at the anniversary ("há menos de um ano"). -/
theorem agravacao_boundary :
    agravacaoEspecial (some ⟨2024, 3, 10⟩) ⟨2024, 3, 10⟩ = false ∧
    agravacaoEspecial (some ⟨2024, 3, 10⟩) ⟨2025, 3, 9⟩ = true ∧
    agravacaoEspecial (some ⟨2024, 3, 10⟩) ⟨2025, 3, 10⟩ = false := by decide

/-- Art. 83 n.º 1 and art. 81 use the same year but opposite sides: on the day a year after the last sanction the special
aggravation no longer applies and the suspension of execution becomes available (no gap and no overlap, taking the date
of the offence and of the decision as the same day). -/
theorem art81_art83_complementary (p d : Date) (h : p < d) :
    agravacaoEspecial (some p) d = !podeSuspenderExecucao true (some p) d := by
  simp [agravacaoEspecial, podeSuspenderExecucao, h]
  have key : (addMonths p 12 ≤ d) ↔ ¬ (d < addMonths p 12) := Iff.symm Nat.not_lt
  by_cases h' : d < addMonths p 12 <;> simp [h', key]

/-- Two readings of art. 82 n.º 2 differ: with condemnations 18 and 36 months before the new one, the chain reading counts
both (each is within two years of the next) while the "within two years of the new one" reading counts only one. Hence
revocation is possible under the first and not under the second. -/
theorem chain_vs_within :
    chainLen ⟨2024, 1, 1⟩ [⟨2022, 7, 1⟩, ⟨2021, 1, 1⟩] = 2 ∧
    countWithin ⟨2024, 1, 1⟩ [⟨2022, 7, 1⟩, ⟨2021, 1, 1⟩] = 1 := by decide

/-- A gap of more than two years before the latest earlier condemnation cuts the whole chain, however many older ones
there are (art. 82 n.º 2). -/
theorem chain_cut (cur p : Date) (rest : List Date) (h : ¬ cur ≤ addMonths p 24) : chainLen cur (p :: rest) = 0 := by
  simp [chainLen, h]

/-- The chain never counts more than the earlier condemnations given. -/
theorem chainLen_le (cur : Date) (priors : List Date) : chainLen cur priors ≤ priors.length := by
  induction priors generalizing cur with
  | nil => simp [chainLen]
  | cons p rest ih =>
    simp only [chainLen]
    split
    · have := ih p; simp; omega
    · simp

/-- The state and ERC shares together are the whole proceeds (art. 93 n.º 3). -/
theorem quotas_sum (total : Cents) : quotaEstado total + quotaERC total = total * 100 := by
  simp [quotaEstado, quotaERC]; omega

/-- The reports fall every three years on 30 November (art. 93-A), and each date is a valid calendar date. -/
theorem relatorio_every_three_years (k : Nat) :
    (relatorioDevido (k + 1)).y = (relatorioDevido k).y + 3 ∧ (relatorioDevido k).m = 11 ∧
    (relatorioDevido k).d = 30 ∧ (relatorioDevido k).valid = true := by
  simp [relatorioDevido, Date.valid, Date.daysInMonth]; omega

/-- The reserved-capacity right is lost the day after the sixtieth day (art. 94 n.º 2). -/
theorem reserva_boundary :
    reservaCapacidadeMantida true (some ⟨2024, 3, 31⟩) ⟨2024, 1, 31⟩ = true ∧
    reservaCapacidadeMantida true (some ⟨2024, 4, 1⟩) ⟨2024, 1, 31⟩ = false := by decide

/-- The answer deadline of art. 86-C n.º 3 never exceeds two months. -/
theorem prazoResposta_le (r : Date) (p : Option Date) : prazoRespostaERC r p ≤ addMonths r 2 := by
  unfold prazoRespostaERC
  cases p with
  | none => exact Nat.le_refl _
  | some q =>
    simp only
    split
    · rename_i h; exact Nat.le_of_lt h
    · exact Nat.le_refl _

end Law.Acts.Lei_27_2007.P003
