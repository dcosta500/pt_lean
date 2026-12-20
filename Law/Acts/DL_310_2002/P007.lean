import Law.Common

/-!
# DL 310/2002 (licensing of activities by the câmaras municipais), selected articles

## Articles formalized
* 11 n.º 1: identification card of the vendedor ambulante, valid for five years.
* 12: licences valid until 31 December, renewal during January.
* 15: annual licence with a card that must be displayed during the activity; only for those aged 18 or more.
* 25: age rule for amusement machines (16; from 13 if accompanied by a parent) and the mandatory sticker elements.
* 30: noisy activities: bands forbidden 0-9 h; loudspeakers only 9-22 h, with the art. 32 licence and the n.º 3
  restrictions.
* 31: licence requests 15 working days in advance; sports events 30 or 60 days depending on the number of
  municipalities, plus favourable opinion.
* 32: cumulative conditions near dwellings, schools, hospitals, hotels; ban on continuous activity near hospitals
  and schools in session.
* 38: ticket agencies: surcharge ceilings (10 %, 20 % for home delivery), advertising within 100 m, refusal to sell.
* 44: effective covering (100 kg/m2, full obstruction) or guard (80 cm walls or equivalent, 100 kg force).
* 45: 24-hour notice to cover; tripling of the coima and a new deadline of at most 12 hours.
* 47: coima frames of the general offences, community-work substitution, non-exhibition of licences (48-hour
  excuse), negligence and attempt.
* 48: coima frames for amusement machines (some per machine).

## Modelling choices and readings
* Ages are completed years. 25 n.º 1 "tendo mais de 12 anos" is read as at least 13 completed years; 15 n.º 2
  "maiores de 18 anos" as at least 18 (majority).
* Times of day are minutes since midnight (0..1439). 30 n.º 2 "entre as 9 e as 22 horas" includes both ends.
* 31: working-day counting is not done here; the number of working (n.º 1) or calendar (n.º 3) days between the
  request and the event is an input. 31 n.º 3 reads "nunca inferior a 30 ou 60 dias" as calendar days.
* Judgment facts (circunstâncias excepcionais, casos análogos devidamente justificados, motivo atendível,
  compliance with art. 15 n.º 5 of the Regulamento Geral do Ruído) are `Bool` inputs; the RGR is not read here.
* Money in integer cents. 38: a charge equal to PVP + 10 % (or + 20 %) is allowed; only "superior" is forbidden.
* Coima frames are `(min, max)` in cents; "por cada máquina" frames are multiplied by the number of machines.

## Findings
* `tripledFrame_not_chapterXI`, `chapterXI_offence_frame`: art. 45 n.º 2 has the wrong reference. It
  triples «O montante da coima estabelecida nos termos da alínea a) do n.º 1 do artigo 47.º» when
  the cover is not executed in time, but that alínea punishes the duties of art. 8 (revoked by Lei
  105/2015). Art. 45 belongs to chapter XI, whose coima is in alínea n): «O não cumprimento dos
  deveres resultantes do capítulo XI». Only the reference is wrong, a) for n): it is not claimed
  that the increase has no basis.

## Notes
* 47 n.º 1 a)-c) refer to art. 8 and art. 5, both revoked in the DB (guarda-nocturno). 47 n.º 1 b)-c) cite
  "alíneas a), f), g), h) do artigo 5.º", but art. 5 has numbered paragraphs only; obviously meant art. 8. Dead
  clauses, kept as frames only.
* 12: since validity ends 31 December and renewal is done during January, a licence is uncovered from 1 January
  until the averbamento unless renewal happens on 1 January (`renewal_gap`). Kept as a note.
* 25 n.º 2 c) is revoked; the sticker has seven required elements.
* 47 n.º 4 / 48 n.º 2: negligence and attempt are punishable; no reduced frame is given in these articles.

## Left out
11 n.º 2 (register book) and 32 n.º 3 (content of licences) are procedural. Art. 50 (competence, revenue) is
triaged as organisational.
-/

namespace Law.Acts.DL_310_2002.P007

open Law

/-! ## Article 11 n.º 1, 12, 15 -/

/-- Source: DL 310/2002 [corpo] art. 11 n.º 1 (vigor 1900-01-01). The identification card of the vendedor ambulante is valid for five years from issue (years). -/
def cardValidityYears : Nat := 5

/-- Source: DL 310/2002 [corpo] art. 11 n.º 1 (vigor 1900-01-01). Card issued in year `issued` (same day/month) is still valid on date `d`. -/
def cardValid (issued d : Date) : Bool :=
  decide (issued ≤ d) && decide (d < { issued with y := issued.y + cardValidityYears })

/-- Source: DL 310/2002 [corpo] art. 12 (vigor 1900-01-01). A licence granted or renewed for year `y` is valid until 31 December of `y`. -/
def licenceValidOn (y : Nat) (d : Date) : Bool := d.y == y && decide (d ≤ ⟨y, 12, 31⟩)

/-- Source: DL 310/2002 [corpo] art. 12 (vigor 1900-01-01). Renewal for year `y` is requested and annotated during January of `y`. -/
def renewalTimely (y : Nat) (d : Date) : Bool := d.y == y && d.m == 1

/-- Renewal is timely on every January day, yet no January day is covered by the previous year's licence:
the licensee is uncovered from 1 January until the averbamento. -/
theorem renewal_gap (y dd : Nat) :
    renewalTimely (y + 1) ⟨y + 1, 1, dd⟩ = true ∧ licenceValidOn y ⟨y + 1, 1, dd⟩ = false := by
  simp [renewalTimely, licenceValidOn]

/-- Source: DL 310/2002 [corpo] art. 15 n.º 1 (vigor 1900-01-01). Activity is lawful only with an annual licence in force and the card displayed. -/
def activityCompliant (licenceInForce cardDisplayed : Bool) : Bool := licenceInForce && cardDisplayed

/-- Source: DL 310/2002 [corpo] art. 15 n.º 2 (vigor 1900-01-01). Licences may only be granted to those over 18 (aged 18 or more). -/
def licenceAgeOk (age : Nat) : Bool := decide (18 ≤ age)

/-! ## Article 25 -/

/-- Source: DL 310/2002 [corpo] art. 25 n.º 1 (vigor 2012-08-30). Playing is forbidden under 16, except over 12 when accompanied by a parent. -/
def mayPlay (age : Nat) (accompaniedByParent : Bool) : Bool :=
  decide (16 ≤ age) || (decide (12 < age) && accompaniedByParent)

/-- The exception only covers ages 13 to 15; a 12-year-old may never play, even accompanied. -/
theorem mayPlay_iff (age : Nat) (acc : Bool) :
    mayPlay age acc = true ↔ 16 ≤ age ∨ (13 ≤ age ∧ acc = true) := by
  unfold mayPlay; cases acc <;> simp <;> omega

/-- Required sticker elements (art. 25 n.º 2; c) revoked). -/
structure Sticker where
  registo : Bool
  proprietario : Bool
  idade : Bool
  fabricante : Bool
  tema : Bool
  tipo : Bool
  numeroFabrica : Bool
  visivelNaMaquina : Bool

/-- Source: DL 310/2002 [corpo] art. 25 n.º 2 (vigor 2012-08-30). The sticker is on the machine, well visible, with all elements a), b), d)-h). -/
def stickerOk (s : Sticker) : Bool :=
  s.visivelNaMaquina && s.registo && s.proprietario && s.idade && s.fabricante && s.tema && s.tipo && s.numeroFabrica

/-! ## Articles 30, 31, 32 -/

/-- Source: DL 310/2002 [corpo] art. 30 n.º 1 (vigor 2007-02-01). Bands may not perform in public places of urban areas from 0 h to 9 h (`t` minutes since midnight). -/
def bandMayPerform (t : Nat) : Bool := decide (9 * 60 ≤ t)

/-- Source: DL 310/2002 [corpo] art. 30 n.º 2 (vigor 2007-02-01). Loudspeakers projecting to public places: only 9 h-22 h, with the art. 32 licence, and subject to the n.º 3 restrictions. -/
def loudspeakerAllowed (t : Nat) (licence32 festivityOrJustified licenceOverOneMonth rgr15n5Ok : Bool) : Bool :=
  decide (9 * 60 ≤ t ∧ t ≤ 22 * 60) && licence32 && festivityOrJustified &&
    (!licenceOverOneMonth || rgr15n5Ok)

/-- Loudspeakers are never allowed when bands are forbidden. -/
theorem loudspeaker_within_band_window (t : Nat) (a b c d : Bool) :
    loudspeakerAllowed t a b c d = true → bandMayPerform t = true := by
  unfold loudspeakerAllowed bandMayPerform; simp; omega

/-- Source: DL 310/2002 [corpo] art. 31 n.º 1 (vigor 1900-01-01). Licence requests at least 15 working days in advance. -/
def requestTimely (workingDaysAhead : Nat) : Bool := decide (15 ≤ workingDaysAhead)

/-- Source: DL 310/2002 [corpo] art. 31 n.º 3 (vigor 1900-01-01). Sports events on public roads: 30 days ahead in one municipality, 60 in several; favourable opinion required. -/
def sportsEventAuthorisable (municipalities daysAhead : Nat) (favourableOpinion : Bool) : Bool :=
  decide (daysAhead ≥ (if municipalities ≤ 1 then 30 else 60)) && favourableOpinion

/-- Sensitive surroundings of art. 32 n.º 1. -/
structure Surroundings where
  dwelling : Bool
  schoolInSession : Bool
  hospital : Bool
  hotel : Bool

/-- Source: DL 310/2002 [corpo] art. 32 n.º 1-2 (vigor 2007-02-01). Noisy events near sensitive buildings need all of a)-c); continuous activity near hospitals or schools in session is never allowed. -/
def noisyEventAllowed (s : Surroundings) (continuous exceptional specialLicence licenceOverOneMonth rgr15n5Ok : Bool) : Bool :=
  if continuous && (s.hospital || s.schoolInSession) then false
  else if s.dwelling || s.schoolInSession || s.hospital || s.hotel then
    exceptional && specialLicence && (!licenceOverOneMonth || rgr15n5Ok)
  else true

/-- Near a hospital, continuous activity is barred even with all n.º 1 conditions met. -/
theorem hospital_continuous_barred (s : Surroundings) (h : s.hospital = true) (e l o r : Bool) :
    noisyEventAllowed s true e l o r = false := by
  simp [noisyEventAllowed, h]

/-! ## Article 38 -/

/-- Source: DL 310/2002 [corpo] art. 38 a)-b) (vigor 2012-08-30). Highest lawful charge for a ticket of price `pvp` (cents): PVP + 10 %, or + 20 % with home delivery (exact, in units of 1/100 cent). -/
def maxCharge100 (pvp : Cents) (homeDelivery : Bool) : Int :=
  pvp * (if homeDelivery then 120 else 110)

/-- Source: DL 310/2002 [corpo] art. 38 (vigor 2012-08-30). Conduct of an agency is lawful: charge within ceiling, advertising within 100 m mentions the price difference, no refusal to sell. -/
def agencyCompliant (pvp charged : Cents) (homeDelivery : Bool) (adDistanceM : Option Nat)
    (adMentionsDifference refusedSale : Bool) : Bool :=
  decide (charged * 100 ≤ maxCharge100 pvp homeDelivery) &&
  (match adDistanceM with
   | some d => decide (100 < d) || adMentionsDifference
   | none => true) &&
  !refusedSale

/-! ## Articles 44, 45 -/

/-- Source: DL 310/2002 [corpo] art. 44 n.º 1 (vigor 1900-01-01). Effective cover: plate fully obstructing the excavation and resisting 100 kg/m2. -/
def coverEffective (fullyObstructs : Bool) (resistanceKgPerM2 : Nat) : Bool :=
  fullyObstructs && decide (100 ≤ resistanceKgPerM2)

/-- Source: DL 310/2002 [corpo] art. 44 n.º 2-3 (vigor 1900-01-01). Effective guard: surrounding walls at least 80 cm high supporting 100 kg; any opening closed except while strictly needed. -/
def guardEffective (surrounds : Bool) (heightCm forceKg : Nat) (openingsClosed : Bool) : Bool :=
  surrounds && decide (80 ≤ heightCm) && decide (100 ≤ forceKg) && openingsClosed

/-- Source: DL 310/2002 [corpo] art. 45 n.º 1 (vigor 1900-01-01). Maximum deadline fixed in the notice to complete the cover or guard (hours). -/
def firstDeadlineMaxH : Nat := 24

/-- Source: DL 310/2002 [corpo] art. 45 n.º 2 (vigor 1900-01-01). Maximum new deadline after failure (hours). -/
def secondDeadlineMaxH : Nat := 12

/-- Source: DL 310/2002 [corpo] art. 45 n.º 1-2 (vigor 1900-01-01). A notice deadline (hours) is lawful: at most 24 h first, at most 12 h after failure. -/
def deadlineLawful (afterFailure : Bool) (hours : Nat) : Bool :=
  decide (hours ≤ if afterFailure then secondDeadlineMaxH else firstDeadlineMaxH)

/-! ## Articles 47 and 48: coima frames -/

/-- A coima frame in cents. -/
structure Frame where
  lo : Cents
  hi : Cents
  deriving DecidableEq, Repr

def eur (n : Int) : Cents := n * 100

/-- Offences of art. 47. -/
inductive Offence47
  | a_art8 | b_art5afg | c_art5h | d_lotteryNoLicence | e_lotteryDuties | f_carMinder
  | g_camping | h_art29 | i_art30 | k_art38 | l_fire | l_other | n_chapterXI | n3_noExhibition
  deriving DecidableEq, Repr

/-- Source: DL 310/2002 [corpo] art. 47 n.º 1 e 3 (vigor 2012-08-30). Coima frames of the general offences (j) and m) revoked). -/
def frame47 : Offence47 → Frame
  | .a_art8 => ⟨eur 30, eur 170⟩
  | .b_art5afg => ⟨eur 15, eur 120⟩
  | .c_art5h => ⟨eur 30, eur 120⟩
  | .d_lotteryNoLicence => ⟨eur 60, eur 120⟩
  | .e_lotteryDuties => ⟨eur 80, eur 150⟩
  | .f_carMinder => ⟨eur 60, eur 300⟩
  | .g_camping => ⟨eur 150, eur 200⟩
  | .h_art29 => ⟨eur 25, eur 200⟩
  | .i_art30 => ⟨eur 150, eur 220⟩
  | .k_art38 => ⟨eur 60, eur 250⟩
  | .l_fire => ⟨eur 30, eur 1000⟩
  | .l_other => ⟨eur 30, eur 270⟩
  | .n_chapterXI => ⟨eur 80, eur 250⟩
  | .n3_noExhibition => ⟨eur 70, eur 200⟩

/-- Source: DL 310/2002 [corpo] art. 47 n.º 2 (vigor 2012-08-30). Only the car-minder coima (al. f) may be replaced, on request, by community work. -/
def communityWorkSubstitutable (o : Offence47) (requested : Bool) : Bool :=
  o == .f_carMinder && requested

/-- Source: DL 310/2002 [corpo] art. 47 n.º 3 (vigor 2012-08-30). Non-exhibition of the licence is an offence unless temporarily unavailable for a motivo atendível and shown or justified within 48 hours. -/
def noExhibitionOffence (motivoAtendivel : Bool) (hoursToPresentOrJustify : Option Nat) : Bool :=
  !(motivoAtendivel && match hoursToPresentOrJustify with
    | some h => decide (h ≤ 48)
    | none => false)

/-- Source: DL 310/2002 [corpo] art. 45 n.º 2 (vigor 1900-01-01). Literal reading: the frame of art. 47 n.º 1 a), tripled, when the cover is not executed in time. -/
def tripledFrameLiteral : Frame :=
  ⟨3 * (frame47 .a_art8).lo, 3 * (frame47 .a_art8).hi⟩

/-- Source: DL 310/2002 [corpo] art. 47 n.º 1 n) (vigor 2012-08-30). Offence punishing breaches of the duties of chapter XI (covers of excavations, art. 44-45). -/
def chapterXIOffence : Offence47 := .n_chapterXI

/-- The alínea that should be named: breaches of chapter XI are punished under n), not under a). -/
theorem chapterXI_offence_frame : frame47 chapterXIOffence = ⟨eur 80, eur 250⟩ ∧ chapterXIOffence ≠ .a_art8 := by
  decide

/-- Finding: the reference of art. 45 n.º 2 to alínea a) is wrong. The theorem proves that the
triple of the printed alínea (90-510 €) is not the triple of the chapter XI frame (240-750 €); it is
not claimed that the increase has no basis. -/
theorem tripledFrame_not_chapterXI :
    tripledFrameLiteral = ⟨eur 90, eur 510⟩ ∧
    tripledFrameLiteral ≠ ⟨3 * (frame47 .n_chapterXI).lo, 3 * (frame47 .n_chapterXI).hi⟩ := by
  decide

/-- Offences of art. 48 (f)-i) revoked). -/
inductive Offence48
  | a_noRegistration | b_forgery | c_noDocuments | d_noOwnerUpdate | e_unclassified
  | j_underage | k_sticker
  deriving DecidableEq, Repr

/-- Source: DL 310/2002 [corpo] art. 48 n.º 1 (vigor 2012-08-30). Coima frames for amusement machines, and whether they apply per machine. -/
def frame48 : Offence48 → Frame × Bool
  | .a_noRegistration => (⟨eur 1500, eur 2500⟩, true)
  | .b_forgery => (⟨eur 1500, eur 2500⟩, false)
  | .c_noDocuments => (⟨eur 120, eur 200⟩, true)
  | .d_noOwnerUpdate => (⟨eur 120, eur 500⟩, true)
  | .e_unclassified => (⟨eur 500, eur 750⟩, true)
  | .j_underage => (⟨eur 500, eur 2500⟩, false)
  | .k_sticker => (⟨eur 270, eur 1100⟩, true)

/-- Source: DL 310/2002 [corpo] art. 48 n.º 1 (vigor 2012-08-30). Applicable frame for `n` machines. -/
def frame48For (o : Offence48) (n : Nat) : Frame :=
  let (f, perMachine) := frame48 o
  if perMachine then ⟨f.lo * n, f.hi * n⟩ else f

theorem frames47_wellFormed : ∀ o : Offence47, (frame47 o).lo ≤ (frame47 o).hi := by
  intro o; cases o <;> decide

theorem frames48_wellFormed : ∀ o : Offence48, (frame48 o).1.lo ≤ (frame48 o).1.hi := by
  intro o; cases o <;> decide

end Law.Acts.DL_310_2002.P007
