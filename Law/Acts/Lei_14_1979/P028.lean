import Law.Common
import Law.Penal.Frames

/-!
# Lei 14/1979 (election of the Assembleia da República) — electoral crimes (arts. 154–163),
# certificates (art. 169) and end of time limits (art. 171)

## Articles formalized (text from `data/dre.sqlite3`, ctx `decreto`)
* art. 154 (vigor 1900-01-01): dismissal / threat of dismissal or other sanction for voting
  reasons — prison up to 2 years and fine 5000$00–20000$00; sanction void, automatic
  readmission if the dismissal was carried out.
* art. 155 n.ºs 1–2: electoral corruption — offeror and accepting elector, prison up to 2 years
  and fine 5000$00–50000$00; the disguise of the advantage is irrelevant.
* art. 156 n.ºs 1–2: urn not exhibited — fine 1000$00–10000$00, plus prison up to 6 months if
  ballots were inside.
* art. 157: fraudulent insertion of ballots / seizure of urn or ballots — prison 6 months–2 years
  and fine 20000$00–200000$00.
* art. 158 n.ºs 1–2: frauds by members of the polling table or of the general count assembly —
  prison 6 months–2 years and fine 20000$00–100000$00.
* art. 159 n.ºs 1–2: obstruction of list delegates — "pena de prisão" (no limits stated); for the
  table president never below 6 months.
* art. 160: president refusing complaints — prison up to 1 year and fine 1000$00–5000$00.
* art. 161: serious disturbance by a candidate or delegate — prison up to 1 year and fine
  1000$00–10000$00.
* art. 163: commander of the armed force not appearing when required under art. 94 n.º 2 —
  prison up to 1 year.
* art. 169: certificates (candidacy instruction, general count) issued within 3 days of request.
* art. 171 n.ºs 1–2 (vigor 1985-07-21): terms involving public services end at the close of normal
  office hours; court registries' hours for art. 23 (9h30–12h30, 14h–18h).

## Modelling choices
* Durations in days with the `Law.Penal.Frames` convention (1 month = 30, 1 year = 360). A frame
  "prisão até X" has the general minimum of CP art. 41 n.º 1 (`effLo`), as in `Law.Penal.Frames`.
* Fines are the escudo amounts of the 1979 text (plain `Nat` escudos). The conversion to euros is
  not in the DB and is not done. Prison and fine are cumulative ("prisão … e multa …") in every
  article that states both.
* Art. 159 n.º 1 states "pena de prisão" without limits: the maximum is a parameter `genMax`.
  `art159_cp41_reading` shows what the CP art. 41 general frame (1 month – 20 years) would give.
* Judgment terms ("gravemente", "injustificadamente", "ilegitimamente", "fraudulentamente",
  "dolosamente") are `Bool` inputs.
* Art. 157: the window "desde a abertura da assembleia eleitoral até ao apuramento geral" is read
  as qualifying the seizure of ballots (the last limb); insertion is punishable "antes ou depois do
  início da votação" and urn seizure requires ballots "ainda não apurados".
* Art. 169's 3 days are counted as calendar days (`Date.addDays`); the term ends at the close of
  office hours (art. 171 n.º 1).

## Theorems (no findings)
* `art155_disguise_irrelevant`, `art155_acceptor_same_frame`.
* `art154_readmission_only_if_dismissed`.
* `art156_prison_below_157`: the art. 156 n.º 2 prison maximum (6 months) equals the art. 157
  minimum; "sem prejuízo do disposto no artigo seguinte" sends the case of ballot insertion to the
  heavier art. 157 frame.
* `art157_vs_158_fine`: same prison frame, but a mesa member falsifying the count (art. 158) has a
  lower fine maximum (100000$00) than anyone seizing a single ballot (art. 157, 200000$00).
  A gradation choice of the legislator, not reported as a finding.
* `art159_president_nonempty_iff`, `art159_cp41_reading`: under the CP art. 41 reading, obstructing
  a delegate (art. 159) carries up to 20 years, ten times the art. 157/158 maximum; under the
  1979 law the unqualified "prisão" had different general limits, so this depends on the reading.
* `art171_open_within_term`, `art171_lunch_closed`.

## Left out
The procedural consequences (nullity of the election etc.) belong to other articles; the euro
conversion of the escudo fines; aggravation rules of other articles of the law.
-/

namespace Law.Acts.Lei_14_1979.P028

open Law Law.Penal.Frames

/-! ## A cumulative prison + fine frame (1979 escudo fines) -/

/-- Prison limits in days (`pMin = 0`: "até", general minimum of CP art. 41; `pMax = 0`: no prison)
and fine limits in escudos (`fMax = 0`: no fine). -/
structure EFrame where
  pMin : Nat
  pMax : Nat
  fMin : Nat
  fMax : Nat
  deriving DecidableEq, Repr

/-- A concrete sentence (prison days, fine escudos) admissible within the frame. -/
def EFrame.admits (f : EFrame) (prison fine : Nat) : Prop :=
  (if f.pMax = 0 then prison = 0 else effLo f.pMin ≤ prison ∧ prison ≤ f.pMax) ∧
  (if f.fMax = 0 then fine = 0 else f.fMin ≤ fine ∧ fine ≤ f.fMax)

/-- The prison part of the frame is non-empty. -/
def EFrame.prisonNonempty (f : EFrame) : Prop := f.pMax = 0 ∨ effLo f.pMin ≤ f.pMax

/-! ## Art. 154 -/

/-- The acts listed in art. 154. -/
inductive Act154
  | dismiss | threatenDismiss | blockEmployment | threatenBlockEmployment
  | otherSanction | threatenOtherSanction
  deriving DecidableEq, Repr

/-- The motives listed in art. 154 ("a fim de ele votar ou não votar, porque votou ou não votou em
certa lista … ou porque se absteve ou não de participar na campanha eleitoral"). -/
inductive Motive154
  | toMakeVoteOrAbstain | becauseVotedOrNot | becauseCampaignParticipation
  deriving DecidableEq, Repr

/-- Source: Lei 14/1979 [decreto] art. 154 (vigor 1900-01-01). Punishable iff one of the listed acts
was done for one of the listed electoral motives. -/
def crime154 (act : Option Act154) (motive : Option Motive154) : Bool :=
  act.isSome && motive.isSome

/-- Source: Lei 14/1979 [decreto] art. 154 (vigor 1900-01-01). "prisão até dois anos e multa de
5000$00 a 20000$00". -/
def frame154 : EFrame := ⟨0, 2 * year, 5000, 20000⟩

/-- Civil consequences of art. 154. -/
structure Outcome154 where
  sanctionVoid : Bool
  automaticReadmission : Bool
  deriving DecidableEq, Repr

/-- Source: Lei 14/1979 [decreto] art. 154 (vigor 1900-01-01). "sem prejuízo da nulidade da sanção e
da automática readmissão do empregado, se o despedimento tiver chegado a efectuar-se". -/
def outcome154 (act : Option Act154) (motive : Option Motive154) (dismissalCarriedOut : Bool) :
    Outcome154 :=
  { sanctionVoid := crime154 act motive,
    automaticReadmission := crime154 act motive && act == some .dismiss && dismissalCarriedOut }

theorem art154_readmission_only_if_dismissed (a : Option Act154) (m : Option Motive154) (d : Bool)
    (h : (outcome154 a m d).automaticReadmission = true) : a = some .dismiss ∧ d = true := by
  cases a <;> cases m <;> cases d <;> simp_all [outcome154, crime154] <;> exact h

/-! ## Art. 155 -/

/-- Facts of art. 155 n.º 1. -/
structure Bribe155 where
  /-- offer, promise or grant of public or private employment, or another thing or advantage -/
  benefit : Bool
  /-- to one or more electors or, by agreement with them, to a third person -/
  toElectorOrAgreedThird : Bool
  /-- "para persuadir alguém a votar ou deixar de votar em determinada lista" -/
  aimToSwayVote : Bool
  /-- disguised as travel / stay indemnity, food or drink, or campaign expenses -/
  disguised : Bool
  deriving DecidableEq, Repr

/-- Source: Lei 14/1979 [decreto] art. 155 n.º 1 (vigor 1900-01-01). Offeror liable; the disguise
("mesmo quando … dissimuladas") does not matter. -/
def offeror155 (b : Bribe155) : Bool := b.benefit && b.toElectorOrAgreedThird && b.aimToSwayVote

/-- Source: Lei 14/1979 [decreto] art. 155 n.º 2 (vigor 1900-01-01). The elector who accepts any of
the benefits of n.º 1. -/
def acceptor155 (b : Bribe155) (electorAccepted : Bool) : Bool := offeror155 b && electorAccepted

/-- Source: Lei 14/1979 [decreto] art. 155 n.ºs 1–2 (vigor 1900-01-01). "prisão até dois anos e multa
de 5000$00 a 50000$00", the same for the accepting elector. -/
def frame155 : EFrame := ⟨0, 2 * year, 5000, 50000⟩

theorem art155_disguise_irrelevant (b : Bribe155) :
    offeror155 { b with disguised := true } = offeror155 { b with disguised := false } := rfl

theorem art155_acceptor_same_frame (b : Bribe155) (acc : Bool) (h : acceptor155 b acc = true) :
    offeror155 b = true := by
  simp [acceptor155] at h; exact h.1

/-! ## Art. 156 -/

/-- Source: Lei 14/1979 [decreto] art. 156 n.º 1 (vigor 1900-01-01). The table president who does not
exhibit the urn to the electors before voting starts. -/
def crime156 (isPresident exhibitedBeforeStart : Bool) : Bool := isPresident && !exhibitedBeforeStart

/-- Source: Lei 14/1979 [decreto] art. 156 n.ºs 1–2 (vigor 1900-01-01). Fine 1000$00–10000$00; if
ballots were found in the urn, also prison up to 6 months. -/
def frame156 (ballotsInside : Bool) : EFrame :=
  if ballotsInside then ⟨0, 6 * month, 1000, 10000⟩ else ⟨0, 0, 1000, 10000⟩

/-! ## Art. 157 -/

/-- The acts of art. 157. -/
inductive Act157
  /-- fraudulently inserting ballots, before or after voting starts -/
  | insertBallots
  /-- seizing the urn with ballots collected but not yet counted -/
  | seizeUrn
  /-- seizing one or more ballots -/
  | seizeBallots
  deriving DecidableEq, Repr

/-- Source: Lei 14/1979 [decreto] art. 157 (vigor 1900-01-01). Elements of each limb: fraud for
insertion; ballots not yet counted for urn seizure; the period from the opening of the assembly to the
general count for ballot seizure. -/
def crime157 (a : Act157) (fraudulent ballotsNotCounted openingToGeneralCount : Bool) : Bool :=
  match a with
  | .insertBallots => fraudulent
  | .seizeUrn => ballotsNotCounted
  | .seizeBallots => openingToGeneralCount

/-- Source: Lei 14/1979 [decreto] art. 157 (vigor 1900-01-01). "prisão de seis meses a dois anos e
multa de 20000$00 a 200000$00". -/
def frame157 : EFrame := ⟨6 * month, 2 * year, 20000, 200000⟩

theorem art156_prison_below_157 : (frame156 true).pMax = frame157.pMin := rfl

/-! ## Art. 158 -/

/-- Who may commit art. 158. -/
inductive Role158 | pollingTableMember | generalCountMember
  deriving DecidableEq, Repr

/-- Source: Lei 14/1979 [decreto] art. 158 n.ºs 1–2 (vigor 1900-01-01). A member of the polling table
(n.º 1) or of the general count assembly (n.º 2) who intentionally commits one of the listed acts
(false discharge mark, misreading, adding/removing votes, or "por qualquer modo falsear a verdade da
eleição"). -/
def crime158 (role : Option Role158) (intentional falsifyingAct : Bool) : Bool :=
  role.isSome && intentional && falsifyingAct

/-- Source: Lei 14/1979 [decreto] art. 158 n.ºs 1–2 (vigor 1900-01-01). "prisão de seis meses a dois
anos e multa de 20000$00 a 100000$00". -/
def frame158 : EFrame := ⟨6 * month, 2 * year, 20000, 100000⟩

theorem art157_vs_158_fine :
    frame157.pMin = frame158.pMin ∧ frame157.pMax = frame158.pMax ∧ frame158.fMax < frame157.fMax := by
  decide

/-! ## Art. 159 -/

/-- Source: Lei 14/1979 [decreto] art. 159 n.º 1 (vigor 1900-01-01). Preventing entry/exit of list
delegates or trying to oppose the exercise of their powers. -/
def crime159 (preventedEntryOrExit triedToOpposePowers : Bool) : Bool :=
  preventedEntryOrExit || triedToOpposePowers

/-- Source: Lei 14/1979 [decreto] art. 159 n.ºs 1–2 (vigor 1900-01-01). "pena de prisão" (limits not
stated: maximum `genMax`); for the table president "não será, em qualquer caso, inferior a seis
meses". -/
def frame159 (genMax : Nat) (isPresident : Bool) : EFrame :=
  ⟨if isPresident then 6 * month else 0, genMax, 0, 0⟩

theorem art159_president_nonempty_iff (g : Nat) (hg : g ≠ 0) :
    (frame159 g true).prisonNonempty ↔ 6 * month ≤ g := by
  simp [frame159, EFrame.prisonNonempty, effLo, month, hg]

/-- Under the CP art. 41 n.º 1 general frame (max 20 years), obstruction of delegates by anyone
would be punishable ten times more heavily than ballot fraud (arts. 157, 158). -/
theorem art159_cp41_reading :
    (frame159 prisonMaxRegra false).pMax = 10 * frame157.pMax ∧
    (frame159 prisonMaxRegra true).pMin = frame157.pMin := by decide

/-! ## Arts. 160, 161, 163 -/

/-- Source: Lei 14/1979 [decreto] art. 160 (vigor 1900-01-01). The president who illegitimately
refuses to receive a complaint, protest or counter-protest. -/
def crime160 (isPresident refused illegitimate : Bool) : Bool := isPresident && refused && illegitimate

/-- Source: Lei 14/1979 [decreto] art. 160 (vigor 1900-01-01). "prisão até um ano e multa de
1000$00 a 5000$00". -/
def frame160 : EFrame := ⟨0, 1 * year, 1000, 5000⟩

/-- Source: Lei 14/1979 [decreto] art. 161 (vigor 1900-01-01). A candidate or list delegate who
seriously ("gravemente") disturbs the regular functioning of the electoral operations. -/
def crime161 (candidateOrDelegate seriousDisturbance : Bool) : Bool :=
  candidateOrDelegate && seriousDisturbance

/-- Source: Lei 14/1979 [decreto] art. 161 (vigor 1900-01-01). "prisão até um ano e multa de
1000$00 a 10000$00". -/
def frame161 : EFrame := ⟨0, 1 * year, 1000, 10000⟩

/-- Grounds of art. 94 n.º 2 on which the president may requisition the armed force. -/
structure Req94 where
  tumult : Bool
  aggressionOrViolence : Bool
  disobedience : Bool
  /-- requisition by the table president, after consulting the table -/
  requisitionedAfterConsultingTable : Bool
  deriving DecidableEq, Repr

/-- Source: Lei 14/1979 [decreto] art. 163 (vigor 1900-01-01). The commander who, the presence of the
force being necessary in the cases of art. 94 n.º 2, unjustifiably does not appear. -/
def crime163 (r : Req94) (appeared justified : Bool) : Bool :=
  (r.tumult || r.aggressionOrViolence || r.disobedience) && r.requisitionedAfterConsultingTable &&
    !appeared && !justified

/-- Source: Lei 14/1979 [decreto] art. 163 (vigor 1900-01-01). "pena de prisão até um ano". -/
def frame163 : EFrame := ⟨0, 1 * year, 0, 0⟩

/-! ## Arts. 169 and 171 -/

/-- Certificates of art. 169. -/
inductive Cert169 | candidacyInstruction | generalCount
  deriving DecidableEq, Repr

/-- Minutes since midnight. -/
local notation "Minute" => Nat

/-- Source: Lei 14/1979 [decreto] art. 171 n.º 2 (vigor 1985-07-21). Court registry hours for art. 23:
"Das 9 horas e 30 minutos às 12 horas e 30 minutos; Das 14 horas às 18 horas." -/
def registryOpen (m : Minute) : Bool :=
  (570 ≤ m && m ≤ 750) || (840 ≤ m && m ≤ 1080)

/-- Source: Lei 14/1979 [decreto] art. 171 n.ºs 1–2 (vigor 1985-07-21). The term ends at the close of
normal office hours (18h00 for the registries). -/
def closing : Minute := 1080

/-- Source: Lei 14/1979 [decreto] art. 171 n.º 1 (vigor 1985-07-21). An act on day `d` at minute `m`
is within a term whose last day is `last` iff it is before the last day, or on it no later than the
close of office hours. -/
def withinTerm (last d : Date) (m : Minute) : Bool :=
  d.toDays < last.toDays || (d.toDays == last.toDays && m ≤ closing)

/-- Source: Lei 14/1979 [decreto] art. 169 (vigor 1900-01-01). Certificates requested by any interested
party must be issued "no prazo de três dias": last day of the term. -/
def certDue (_ : Cert169) (requested : Date) : Date := requested.addDays 3

/-- Source: Lei 14/1979 [decreto] art. 169 (vigor 1900-01-01). Issue on day `d` at minute `m` complies
(with the art. 171 n.º 1 end of term). -/
def certTimely (c : Cert169) (requested d : Date) (m : Minute) : Bool :=
  withinTerm (certDue c requested) d m

/-- Last day for presenting candidacies (art. 23 n.º 2: "até ao 41.º dia anterior à data prevista
para as eleições"); used with the art. 171 n.º 2 hours. -/
def candidacyLastDay (election : Date) : Date := Date.ofDays (election.toDays - 41)

/-- Source: Lei 14/1979 [decreto] art. 171 n.ºs 1–2 (vigor 1985-07-21). A candidacy for art. 23 is
received on day `d` at minute `m` iff the registry is open and the term has not ended. -/
def candidacyReceivable (election d : Date) (m : Minute) : Bool :=
  registryOpen m && withinTerm (candidacyLastDay election) d m

/-- On the last day, every opening minute is inside the term: n.º 1 and n.º 2 agree. -/
theorem art171_open_within_term (last : Date) (m : Minute) (h : registryOpen m = true) :
    withinTerm last last m = true := by
  simp [registryOpen, withinTerm, closing] at * <;> omega

/-- The lunch interval 12h30–14h is closed, even on the last day. -/
theorem art171_lunch_closed (e : Date) (m : Minute) (h1 : 750 < m) (h2 : m < 840) :
    candidacyReceivable e (candidacyLastDay e) m = false := by
  simp [candidacyReceivable, registryOpen] <;> omega

example : candidacyLastDay ⟨2025, 5, 18⟩ = ⟨2025, 4, 7⟩ := by decide
example : certDue .generalCount ⟨2025, 5, 30⟩ = ⟨2025, 6, 2⟩ := by decide

end Law.Acts.Lei_14_1979.P028
