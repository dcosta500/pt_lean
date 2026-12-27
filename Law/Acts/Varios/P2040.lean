import Law.Common
import Law.Idades.Ages
import Law.Prazos.Counting

/-!
# Varios batch 2040 — CNE (Lei 71/78), identification duty (Lei 5/95), patient transport
(Lei 12/97), war prisoners (Lei 34/98), prison report (Lei 170/99), economia comum (Lei 6/2001),
Representante da República pay (Lei 30/2008), blood donors (Lei 37/2012), campaign subsidies
(Lei 4/2017), DORA attempt/negligence (Lei 73/2025)

## Articles formalized (text read from `data/dre.sqlite3`)
* `Lei 71/1978 [corpo]` art. 3 (designation by day 30 of the legislature, posse in the following 30
  days, members stay until the new posse), art. 4 (loss of mandate on candidacy, 30-day filling of
  vacancies, co-optation while the AR is dissolved, attendance fee = 1/75 of the deputies' monthly
  subsidy), art. 6 (8-day publication of the electoral calendar), art. 8 (quorum, majority with
  casting vote).
* `Lei 5/1995 [corpo]` art. 2 (duty to carry ID above 16, documents by nationality, fallback of
  n.º 3 and n.º 4), art. 3 (identification procedure: trigger, 2-hour cap, auto, copies,
  communications, destruction of prints).
* `Lei 12/1997 [corpo]` art. 2 (the seven communications to INEM and INEM's 30-day notice).
* `Lei 34/1998 [corpo]` art. 4 (captivity counted with +100 %, quota-free, unless identical
  benefits elsewhere).
* `Lei 170/1999 [corpo]` art. 7 (annual report by 30 April).
* `Lei 6/2001 [corpo]` arts. 1, 2 (economia comum: > 2 years, ≥ 2 persons, one adult), art. 5
  (5-year real right of habitation and preference, and its three exclusions).
* `Lei 30/2008 [corpo]` art. 11 (65 % of the PR's salary, 40 % representation allowance,
  complementary salary in June and November prorated with the < 15-day exclusion, pension option).
* `Lei 37/2012 [corpo]` art. 6 n.ºs 2 and 4 (keeping and losing the donor's benefits).
* `Lei 4/2017 [corpo]` art. 1 (−10 % party subsidy, −20 % campaign subsidy and spending limits,
  n.º 4 for local elections).
* `Lei 73/2025 [corpo]` art. 9 (negligence halves the maximum; attempt = consummated frame
  specially attenuated).

## Modelling choices
* Day counts are `Nat` inputs (days elapsed since the trigger the text names); none of these
  texts says "dias úteis". Periods in years use `addYears` (same day, clamped to the month end).
* Ages / durations use `Law.Idades.Ages.Age` (completed years, days since anniversary).
  "maiores de 16 anos" (Lei 5/95 art. 2) follows reading R1 of `Ages` (completed 16);
  "há mais de dois anos" (Lei 6/2001) is read strictly (`olderR2 2`): two years and one day.
* Lei 37/2012 art. 6 n.º 4 "por mais de 24 meses": the interruption is counted from the day it
  began to the day of assessment, or to the day donations resumed, from date to date (DL 47344/1966
  [anexo] art. 279 c)): from the day after the one on which the 24 months end.
* Money in cents, percentages exact by cross-multiplication or in 10⁻⁵ cent (`Law.scaled`).
* Judgment facts (impossibility of identification, motivo justificado, absolute need, ...) are
  `Bool` inputs.
* Lei 71/78 art. 3 n.º 1 "tomam posse ... nos trinta dias posteriores ao termo do prazo de
  designação" is read two ways: a window (days 31–60) or only a deadline (by day 60)
  (`posse_readings_differ`).
* Lei 4/2017 art. 1 n.º 4 is read two ways: the 20 % cut is realised by using the already reduced
  art. 20 n.º 2 limit inside the 150 % product (reading A, total cut 20 %), or applied again on top
  of that product (reading B, total cut 36 %) (`local_A_is_twenty_percent`, `local_readings_differ`).
  We take A: it matches n.º 2's "reduzido em 20 %".
* Lei 73/2025 art. 9 n.º 3: what "especialmente atenuada" means is left to the subsidiary regimes of
  art. 13 (RGICSF, CVM, ASF regimes), so the attenuation is a parameter.

## Theorems
* `posse_readings_differ`, `old_cne_until_new_posse`.
* `fee_75_days_one_subsidy`; `ep_candidacy_keeps_mandate` (note below).
* `casting_vote_only_on_tie`.
* `third_country_no_fallback`, `under_16_never_obliged`.
* `refusal_always_auto`, `auto_iff`, `detention_cap`.
* `captivity_doubles`, `captivity_excluded`.
* `economia_comum_two_years_cliff`, `union_de_facto_irrelevant`, `no_group_of_minors`.
* `habitation_excluded_by_family`, `habitation_needs_both_cohab_and_wish`.
* `representation_is_26_percent`, `annual_is_1222_percent`, `complement_cliff_15`.
* `donor_readings_differ` (note below), `temporarily_impeded_keeps`.
* `campaign_cut_twice_party_cut`, `local_A_is_twenty_percent`, `local_readings_differ`.
* `negligent_frames_nonempty`, `negligent_max_le`.

## Findings
None.

## Notes (not findings)
* Lei 71/78 art. 4 n.º 2: loss of mandate covers candidacies to "órgãos de soberania, das regiões
  autónomas ou do poder local"; read literally, a candidacy to the European Parliament is not
  listed (`ep_candidacy_keeps_mandate`). Whether another law fills this was not checked in the DB, so
  it is recorded as a note.
* Lei 71/78 art. 4 n.º 5 writes "Comissão Nacional de Eleição" (singular): a typo, no effect.
* Lei 37/2012 art. 6: n.º 2 keeps the benefits of an impeded donor only with ≥ 10 donations in the
  last five years; n.º 4 removes them only after > 24 months of interruption "sem motivo
  justificado". For an impeded donor with fewer than 10 donations, an a contrario reading of n.º 2
  removes the benefits while n.º 4 (impediment = justified motive) keeps them
  (`donor_readings_differ`). It depends on reading n.º 2 a contrario, so it is a note.
* Lei 4/2017 art. 1 n.º 4 says "artigo 20.º desta lei", but Lei 4/2017's art. 1 is about Lei
  19/2003's art. 20 (cited in n.º 3); a drafting slip with no effect.
* Lei 73/2025 art. 9 n.º 2: the halving applies to "o limite máximo da coima prevista"; whether it
  also applies to the art. 11 n.º 2 raised maximum is not settled by the text; here the maximum is an
  input. The art. 11 n.º 1 frames are restated locally only to show the halved frames stay non-empty.

## Left out
* Lei 37/2012 art. 6 n.ºs 1 and 3 (a list of rights and a privacy requirement, nothing to compute).
* Lei 71/78 art. 8 n.º 3 (own regimento) and art. 4 n.º 1 (independence).
-/

namespace Law.Acts.Varios.P2040

open Law Law.Idades.Ages

/-- Same day `k` years later, clamped to the month end (29 Feb → 28 Feb). -/
def addYears (t : Date) (k : Nat) : Date :=
  ⟨t.y + k, t.m, min t.d (Date.daysInMonth (t.y + k) t.m)⟩

/-! ## Lei 71/1978 — Comissão Nacional de Eleições -/

/-- Source: Lei 71/1978 [corpo] art. 3 n.º 1 (vigor 1900-01-01). Members are designated "até ao
trigésimo dia após o início de cada legislatura"; `d` = days since the legislature began. -/
def designationOnTime (d : Nat) : Prop := d ≤ 30

/-- Source: Lei 71/1978 [corpo] art. 3 n.º 1 (vigor 1900-01-01). Posse "nos trinta dias posteriores
ao termo do prazo de designação", reading W: a window, days 31–60 of the legislature. -/
def posseOnTimeWindow (p : Nat) : Prop := 30 < p ∧ p ≤ 60

/-- Source: Lei 71/1978 [corpo] art. 3 n.º 1 (vigor 1900-01-01). Reading D: only a deadline, by day
60, and not before the designation `d`. -/
def posseOnTimeDeadline (d p : Nat) : Prop := d ≤ p ∧ p ≤ 60

/-- Members designated on day 10 who take posse on day 20 comply under D but not under W. -/
theorem posse_readings_differ :
    designationOnTime 10 ∧ posseOnTimeDeadline 10 20 ∧ ¬ posseOnTimeWindow 20 := by
  unfold designationOnTime posseOnTimeDeadline posseOnTimeWindow; omega

/-- Source: Lei 71/1978 [corpo] art. 3 n.º 2 (vigor 1900-01-01). The outgoing CNE stays in office
until the posse of the new one (`t`, `newPosse` as day numbers). -/
def oldCneInOffice (t newPosse : Nat) : Prop := t < newPosse

theorem old_cne_until_new_posse (newPosse : Nat) :
    ∀ t, (oldCneInOffice t newPosse ∨ newPosse ≤ t) := by
  intro t; unfold oldCneInOffice; omega

inductive Election | presidente | assembleia | regioes | autarquias | parlamentoEuropeu
  deriving DecidableEq, Repr

/-- Source: Lei 71/1978 [corpo] art. 4 n.º 2 (vigor 1900-01-01). A candidacy "em quaisquer eleições
para órgãos de soberania, das regiões autónomas ou do poder local" ends the mandate. -/
def losesMandate : Election → Bool
  | .presidente | .assembleia | .regioes | .autarquias => true
  | .parlamentoEuropeu => false

/-- Note: the European Parliament is not a sovereignty organ, so literally such a candidacy is
not a cause of loss of mandate. -/
theorem ep_candidacy_keeps_mandate : losesMandate .parlamentoEuropeu = false := rfl

/-- How a vacancy is filled (art. 4 n.ºs 3–4). -/
inductive Filling | byArt2Criteria | coOptation
  deriving DecidableEq, Repr

/-- Source: Lei 71/1978 [corpo] art. 4 n.ºs 3 e 4 (vigor 1900-01-01). Vacancies are filled under
art. 2 criteria within 30 days of the vacancy (`days`); if the AR is dissolved in that period, the
members it designates are replaced by co-optation of the members in office until the new AR meets. -/
def vacancyFilling (arDesignated arDissolved : Bool) : Filling :=
  if arDesignated && arDissolved then .coOptation else .byArt2Criteria

/-- Source: Lei 71/1978 [corpo] art. 4 n.º 3 (vigor 1900-01-01). 30-day filling deadline. -/
def vacancyFilledOnTime (days : Nat) : Prop := days ≤ 30

/-- Source: Lei 71/1978 [corpo] art. 4 n.º 5 (vigor 1900-01-01). Attendance fee per meeting day
"correspondente a um setenta e cinco avos do subsídio mensal dos Deputados"; `fee75 = 75 × total`
(exact, cents × 75) for `days` meeting days and deputies' monthly subsidy `subsidy` (parameter). -/
def attendanceFee75 (days : Nat) (subsidy : Cents) : Int := days * subsidy

theorem fee_75_days_one_subsidy (s : Cents) : attendanceFee75 75 s = 75 * s := by
  unfold attendanceFee75; simp

/-- Source: Lei 71/1978 [corpo] art. 6 (vigor 1900-01-01). The calendar map is published "nos oito
dias subsequentes" to the setting of the election date; `d` = days since that act. -/
def calendarOnTime (d : Nat) : Prop := d ≤ 8

/-- Source: Lei 71/1978 [corpo] art. 8 n.º 1 (vigor 1900-01-01). Plenary quorum: majority of the
`n` members present (`p`). -/
def cneQuorum (n p : Nat) : Prop := 2 * p > n

/-- Source: Lei 71/1978 [corpo] art. 8 n.º 2 (vigor 1900-01-01). Decision by majority with the
president's casting vote: `f` for, `a` against, `presFor` the president's vote. -/
def cnePasses (n p f a : Nat) (presFor : Bool) : Prop :=
  cneQuorum n p ∧ (f > a ∨ (f = a ∧ presFor = true))

theorem casting_vote_only_on_tie (n p f a : Nat) (h : f ≠ a) :
    cnePasses n p f a true ↔ cnePasses n p f a false := by
  unfold cnePasses; constructor <;> rintro ⟨hq, h2⟩ <;> refine ⟨hq, ?_⟩ <;> omega

/-! ## Lei 5/1995 — identification -/

inductive Nationality | portuguese | eu | thirdCountry
  deriving DecidableEq, Repr

inductive Doc | bi | passport | residence | biForeigner | otherPhotoDoc | passportSubstitute
  deriving DecidableEq, Repr

/-- Source: Lei 5/1995 [corpo] art. 2 n.º 1 (vigor 1900-01-01). Duty to carry ID for "cidadãos maiores
de 16 anos" in public places, places open to the public or under police watch (reading R1). -/
def mustCarryId (a : Age) (publicPlace : Bool) : Prop := completed 16 a ∧ publicPlace = true

/-- Source: Lei 5/1995 [corpo] art. 2 n.ºs 2 a)–c), 3 e 4 (vigor 1900-01-01). Accepted documents:
the n.º 2 list by nationality; for a) and b), when those cannot be shown, an original or certified
copy with full name, signature and photograph (n.º 3); the passport substitutes of DL 59/93 art. 5
n.º 2 for everyone (n.º 4). -/
def acceptedDoc (nat : Nationality) (d : Doc) (n2Impossible : Bool) : Bool :=
  match nat, d with
  | _, .passportSubstitute => true
  | .portuguese, .bi | .portuguese, .passport => true
  | .eu, .residence | .eu, .bi | .eu, .passport => true
  | .thirdCountry, .residence | .thirdCountry, .biForeigner | .thirdCountry, .passport => true
  | .portuguese, .otherPhotoDoc | .eu, .otherPhotoDoc => n2Impossible
  | _, _ => false

/-- n.º 3 is limited to alíneas a) and b): third-country nationals have no photo-document fallback. -/
theorem third_country_no_fallback (b : Bool) :
    acceptedDoc .thirdCountry .otherPhotoDoc b = false := rfl

theorem under_16_never_obliged (a : Age) (p : Bool) (h : a.y < 16) : ¬ mustCarryId a p := by
  unfold mustCarryId completed; omega

/-- Inputs of the identification procedure (art. 3). -/
structure IdCase where
  impossible : Bool        -- identification impossible under art. 2
  refused : Bool
  minutesHeld : Nat
  dispensationAsked : Bool -- person asks that no auto be drawn
  suspicionConfirmed : Bool
  presumedMinor : Bool
  asksTrustedPerson : Bool

/-- Source: Lei 5/1995 [corpo] art. 3 n.º 1 (vigor 1900-01-01). Procedure only on impossibility or
refusal; stay at the post "que não poderá, em caso algum, exceder duas horas". -/
def procedureLawful (c : IdCase) : Prop :=
  (c.impossible = true ∨ c.refused = true) ∧ c.minutesHeld ≤ 120

/-- Source: Lei 5/1995 [corpo] art. 3 n.º 3 (vigor 1900-01-01). Auto compulsory on refusal; in the
other cases dispensed at the request of the person. -/
def autoDrawn (c : IdCase) : Bool := c.refused || !c.dispensationAsked

/-- Source: Lei 5/1995 [corpo] art. 3 n.ºs 2, 4, 5 e 6 (vigor 1900-01-01). Duties: destroy prints
and photos if the suspicion is not confirmed; copy of the auto to the person and the MP; contact those
responsible for a presumed minor; inform a trusted person on request. -/
structure IdDuties where
  destroyPrints : Bool
  copiesToPersonAndMP : Bool
  contactGuardians : Bool
  informTrusted : Bool
  deriving DecidableEq, Repr

/-- Source: Lei 5/1995 [corpo] art. 3 n.ºs 2, 4, 5 e 6 (vigor 1900-01-01). -/
def idDuties (c : IdCase) : IdDuties :=
  { destroyPrints := !c.suspicionConfirmed
    copiesToPersonAndMP := autoDrawn c
    contactGuardians := c.presumedMinor
    informTrusted := c.asksTrustedPerson }

theorem refusal_always_auto (c : IdCase) (h : c.refused = true) : autoDrawn c = true := by
  simp [autoDrawn, h]

theorem auto_iff (c : IdCase) (h : c.refused = false) :
    autoDrawn c = true ↔ c.dispensationAsked = false := by
  cases hd : c.dispensationAsked <;> simp [autoDrawn, h, hd]

theorem detention_cap (c : IdCase) (h : procedureLawful c) : c.minutesHeld ≤ 120 := h.2

/-! ## Lei 12/1997 — patient transport -/

/-- The seven communications of art. 2 n.º 1 a)–g). -/
structure Comms where
  homologation : Bool   -- a) (or not applicable)
  area : Bool           -- b)
  nature : Bool         -- c)
  vehicles : Bool       -- d)
  posse : Bool          -- e)
  fleetManager : Bool   -- f)
  courses : Bool        -- g)

/-- Source: Lei 12/1997 [corpo] art. 2 n.º 1 (vigor 2013-02-05). Compliance needs all seven items. -/
def commsComplete (c : Comms) : Bool :=
  c.homologation && c.area && c.nature && c.vehicles && c.posse && c.fleetManager && c.courses

/-- Source: Lei 12/1997 [corpo] art. 2 n.º 2 (vigor 2013-02-05). When any item is missing INEM must
notify the supervising bodies within 30 days (`d` = days elapsed). -/
def inemNoticeOnTime (c : Comms) (noticed : Bool) (d : Nat) : Prop :=
  commsComplete c = false → noticed = true ∧ d ≤ 30

/-! ## Lei 34/1998 — captivity time -/

/-- Source: Lei 34/1998 [corpo] art. 4 n.ºs 1–3 (vigor 1900-01-01). Service time for reserve,
retirement or pension (days): other service plus captivity "com o acréscimo de 100 %", quota-free;
nothing under this article if the person has or may have identical benefits elsewhere (n.º 3). -/
def countedTime (otherService captivity : Nat) (identicalElsewhere : Bool) : Nat :=
  if identicalElsewhere then otherService else otherService + 2 * captivity

/-- Source: Lei 34/1998 [corpo] art. 4 n.º 1 (vigor 1900-01-01). No quotas due on the counted time. -/
def quotasDue (_captivity : Nat) (identicalElsewhere : Bool) : Bool := identicalElsewhere

theorem captivity_doubles (o c : Nat) : countedTime o c false - o = 2 * c := by
  simp [countedTime]

theorem captivity_excluded (o c : Nat) : countedTime o c true = o := by simp [countedTime]

/-! ## Lei 170/1999 art. 7 — report -/

/-- Source: Lei 170/1999 [corpo] art. 7 (vigor 1900-01-01). The yearly report is presented "até 30 de
Abril" of year `y`. -/
def reportOnTime (y : Nat) (presented : Date) : Prop := presented ≤ ⟨y, 4, 30⟩

/-! ## Lei 6/2001 — economia comum -/

/-- Source: Lei 6/2001 [corpo] art. 2 n.º 1 (vigor 1900-01-01) and art. 1 n.º 1 (vigor 1900-01-01).
Comunhão de mesa e habitação "há mais de dois anos" (strictly) plus mutual help or sharing. -/
def economiaComumBond (duration : Age) (mesaHabitacao entreajuda : Bool) : Prop :=
  olderR2 2 duration ∧ mesaHabitacao = true ∧ entreajuda = true

/-- Source: Lei 6/2001 [corpo] art. 2 n.º 2 (vigor 1900-01-01) and art. 1 n.º 3 (vigor 1900-01-01).
The regime applies to households of two or more persons with at least one adult; cohabitation in
união de facto does not prevent it (`unionDeFacto` is deliberately ignored). -/
def protected6 (members : List Age) (duration : Age) (mesa ajuda _unionDeFacto : Bool) : Prop :=
  2 ≤ members.length ∧ (∃ m ∈ members, ¬ minor m) ∧ economiaComumBond duration mesa ajuda

theorem economia_comum_two_years_cliff :
    ¬ economiaComumBond ⟨2, 0⟩ true true ∧ economiaComumBond ⟨2, 1⟩ true true := by
  simp [economiaComumBond, olderR2]

theorem union_de_facto_irrelevant (ms : List Age) (d : Age) (a b : Bool) :
    protected6 ms d a b true ↔ protected6 ms d a b false := Iff.rfl

theorem no_group_of_minors (ms : List Age) (d : Age) (a b u : Bool)
    (h : ∀ m ∈ ms, m.y < 18) : ¬ protected6 ms d a b u := by
  rintro ⟨_, ⟨m, hm, hmin⟩, _⟩
  exact hmin (h m hm)

/-- Survivors and will (art. 5 n.ºs 2–3). -/
structure Estate where
  /-- descendants or ascendants who lived with the deceased for at least one year -/
  familyCohabYears : Nat
  familyWantsToStay : Bool
  contraryWill : Bool
  /-- non-cohabiting minor descendants showing absolute need of housing -/
  minorInNeed : Bool

/-- Source: Lei 6/2001 [corpo] art. 5 n.ºs 2 e 3 (vigor 1900-01-01). Exclusions of n.º 1. -/
def habitationExcluded (e : Estate) : Bool :=
  (decide (1 ≤ e.familyCohabYears) && e.familyWantsToStay) || e.contraryWill || e.minorInNeed

/-- Boolean form of `olderR2 2` ("há mais de dois anos"). -/
def bondOver2 (b : Age) : Bool := decide (2 < b.y) || (decide (b.y = 2) && decide (0 < b.d))

theorem bondOver2_iff (b : Age) : bondOver2 b = true ↔ olderR2 2 b := by
  simp [bondOver2, olderR2]

/-- Source: Lei 6/2001 [corpo] art. 5 n.º 1 (vigor 1900-01-01). On the death of the owner of the
common home, those in economia comum with him "há mais de dois anos" get a real right of habitation
and a right of preference on its sale for five years; returns the end date, if any. -/
def habitationUntil (death : Date) (bond : Age) (owner : Bool) (e : Estate) : Option Date :=
  if owner && bondOver2 bond && !habitationExcluded e then some (addYears death 5)
  else none

theorem habitation_excluded_by_family (d : Date) (b : Age) (o : Bool) (e : Estate)
    (h1 : 1 ≤ e.familyCohabYears) (h2 : e.familyWantsToStay = true) :
    habitationUntil d b o e = none := by
  simp [habitationUntil, habitationExcluded, h1, h2]

/-- A cohabiting relative who does not want to stay does not exclude the right. -/
theorem habitation_needs_both_cohab_and_wish (d : Date) :
    habitationUntil d ⟨3, 0⟩ true ⟨5, false, false, false⟩ = some (addYears d 5) := by
  simp [habitationUntil, habitationExcluded, bondOver2]

/-! ## Lei 30/2008 art. 11 — Representante da República -/

/-- Source: Lei 30/2008 [corpo] art. 11 n.º 1 (vigor 2022-08-13). Monthly salary = 65 % of the
President's salary `pr` (parameter), in 10⁻⁵ cent. -/
def rrMonthlyScaled (pr : Cents) : Int := scaled pr 65000

/-- Source: Lei 30/2008 [corpo] art. 11 n.º 2 (vigor 2022-08-13). Representation allowance = 40 % of
the RR's own salary, in 10⁻⁵ cent. -/
def rrRepresentationScaled (pr : Cents) : Int := rrMonthlyScaled pr * 40 / 100

theorem representation_is_26_percent (pr : Cents) : rrRepresentationScaled pr = scaled pr 26000 := by
  unfold rrRepresentationScaled rrMonthlyScaled scaled
  rw [show pr * 65000 * 40 = (pr * 26000) * 100 by simp only [Int.mul_assoc]; rfl]
  exact Int.mul_ediv_cancel _ (by decide)

/-- Source: Lei 30/2008 [corpo] art. 11 n.ºs 1–3 (vigor 2022-08-13). Yearly amount for a full-year
holder: 12 salaries + June and November complements + 12 allowances; or the pension if opted (n.º 5). -/
def rrAnnualScaled (pr : Cents) (pension : Cents) (optsPension : Bool) : Int :=
  if optsPension then scaled pension 100000
  else 14 * rrMonthlyScaled pr + 12 * rrRepresentationScaled pr

theorem annual_is_1222_percent (pr p : Cents) :
    rrAnnualScaled pr p false = scaled pr 1222000 := by
  simp only [rrAnnualScaled, representation_is_26_percent, rrMonthlyScaled, scaled]
  simp only [Bool.false_eq_true, if_false]
  omega

/-- Source: Lei 30/2008 [corpo] art. 11 n.º 4 (vigor 2022-08-13). Days that count for sharing the
complementary salary: "não se considerando períodos inferiores a 15 dias". -/
def countedDays (d : Nat) : Nat := if d < 15 then 0 else d

/-- Source: Lei 30/2008 [corpo] art. 11 n.º 4 (vigor 2022-08-13). Share of holder `i` of the
complement `comp` among holders who served `days` in the year, as numerator over
`Σ countedDays` (exact). -/
def complementShareNum (comp : Cents) (days : List Nat) (i : Nat) : Int :=
  comp * countedDays (days.getD i 0)

def complementShareDen (days : List Nat) : Nat := (days.map countedDays).foldl (· + ·) 0

theorem complement_cliff_15 (c : Cents) (rest : List Nat) (hc : 0 < c) :
    complementShareNum c (14 :: rest) 0 = 0 ∧ 0 < complementShareNum c (15 :: rest) 0 := by
  unfold Cents at *; simp [complementShareNum, countedDays]; omega

/-! ## Lei 37/2012 art. 6 — blood donors -/

structure Donor where
  donationsLast5y : Nat
  permanentlyImpeded : Bool   -- clinical reasons or age limit (n.º 2 a))
  temporarilyImpeded : Bool   -- proven clinical or non-imputable reasons (n.º 2 b))
  interruptedSince : Option Date   -- `none`: no interruption
  today : Date                     -- the day of assessment, or the day donations resumed
  justifiedMotive : Bool

/-- Source: Lei 37/2012 [corpo] art. 6 n.º 2 (vigor 1900-01-01). Impeded donors keep the rights with
"o mínimo de 10 dádivas, nos últimos cinco anos". -/
def keepsByN2 (d : Donor) : Bool :=
  (d.permanentlyImpeded || d.temporarilyImpeded) && decide (10 ≤ d.donationsLast5y)

/-- Source: Lei 37/2012 [corpo] art. 6 n.º 4 (vigor 1900-01-01). Benefits lost on interruption "sem
motivo justificado e por mais de 24 meses". -/
def losesByN4 (d : Donor) : Bool :=
  !d.justifiedMotive &&
    d.interruptedSince.any fun s => decide (Law.Prazos.addMonths s 24 < d.today)

/-- Interrupted since 10 January 2024: the benefits are lost from 11 January 2026 on. -/
example : [10, 11].map (fun d => losesByN4
    ⟨0, false, false, some ⟨2024, 1, 10⟩, ⟨2026, 1, d⟩, false⟩) = [false, true] := by decide

/-- Source: Lei 37/2012 [corpo] art. 6 n.ºs 2 e 4 (vigor 1900-01-01). Literal reading: only n.º 4
removes benefits, and n.º 2 overrides it. -/
def hasBenefitsLiteral (d : Donor) : Bool := keepsByN2 d || !losesByN4 d

/-- Source: Lei 37/2012 [corpo] art. 6 n.ºs 2 e 4 (vigor 1900-01-01). A contrario reading of n.º 2:
an impeded donor without 10 donations loses the benefits. -/
def hasBenefitsContrario (d : Donor) : Bool :=
  if d.permanentlyImpeded || d.temporarilyImpeded then keepsByN2 d else !losesByN4 d

theorem donor_readings_differ :
    let d : Donor := ⟨9, true, false, some ⟨2024, 1, 10⟩, ⟨2026, 7, 10⟩, true⟩
    hasBenefitsLiteral d = true ∧ hasBenefitsContrario d = false := by decide

theorem temporarily_impeded_keeps (d : Donor) (h1 : d.temporarilyImpeded = true)
    (h2 : 10 ≤ d.donationsLast5y) : hasBenefitsLiteral d = true ∧ hasBenefitsContrario d = true := by
  simp [hasBenefitsLiteral, hasBenefitsContrario, keepsByN2, h1, h2]

/-! ## Lei 4/2017 art. 1 — subsidies and limits -/

/-- Source: Lei 4/2017 [corpo] art. 1 n.º 1 (vigor 1900-01-01). Party subsidy (Lei 19/2003 art. 5
n.º 2 amount, parameter) "definitivamente reduzido em 10 %", in 10⁻⁵ cent. -/
def partySubsidyScaled (base : Cents) : Int := scaled base 90000

/-- Source: Lei 4/2017 [corpo] art. 1 n.ºs 2 e 3 (vigor 1900-01-01). Campaign subsidy (Lei 19/2003
art. 17 n.ºs 4–5) and spending limits (art. 20 n.ºs 1–3) "reduzidos em 20 %", in 10⁻⁵ cent. -/
def campaignReducedScaled (base : Cents) : Int := scaled base 80000

theorem campaign_cut_twice_party_cut (b : Cents) :
    scaled b 100000 - campaignReducedScaled b = 2 * (scaled b 100000 - partySubsidyScaled b) := by
  unfold campaignReducedScaled partySubsidyScaled scaled; omega

/-- Source: Lei 19/2003 [corpo] art. 17 n.º 5 (vigor 2011-01-01). Local-election subsidy = 150 % of
the municipality's spending limit of art. 20 n.º 2 (`L`); here in 10⁻⁴ cent (percent × percent). -/
def localSubsidyOriginal (L : Cents) : Int := L * 150 * 100

/-- Source: Lei 4/2017 [corpo] art. 1 n.º 4 (vigor 1900-01-01). Reading A: 150 % × (limit already
reduced by 20 %), in 10⁻⁴ cent. -/
def localSubsidyA (L : Cents) : Int := L * 150 * 80

/-- Source: Lei 4/2017 [corpo] art. 1 n.º 4 (vigor 1900-01-01). Reading B: a further 20 % cut on that
product (150 % × 80 % × 80 % = 150 × 64 per 10 000), in 10⁻⁴ cent. -/
def localSubsidyB (L : Cents) : Int := L * 150 * 64

theorem local_A_is_twenty_percent (L : Cents) :
    100 * localSubsidyA L = 80 * localSubsidyOriginal L := by
  unfold localSubsidyA localSubsidyOriginal; omega

theorem local_readings_differ (L : Cents) (h : 0 < L) : localSubsidyB L < localSubsidyA L := by
  unfold Cents at *; unfold localSubsidyB localSubsidyA; omega

/-! ## Lei 73/2025 art. 9 — attempt and negligence -/

/-- Source: Lei 73/2025 [corpo] art. 11 n.º 1 (vigor 1900-01-01). The six coima frames (min, max), in
cents, restated to check the halved maxima. -/
def frames73 : List (Cents × Cents) :=
  [(1000000, 500000000), (500000, 250000000), (300000, 250000000), (100000, 50000000),
   (250000, 50000000), (40000, 50000000)]

/-- Source: Lei 73/2025 [corpo] art. 9 n.ºs 1 e 2 (vigor 1900-01-01). Negligence is punishable and
"o limite máximo da coima prevista para a infração é reduzido a metade": `c` is admissible iff
`lo ≤ c` and `2c ≤ hi` (exact). -/
def negligentAllows (lo hi c : Cents) : Prop := lo ≤ c ∧ 2 * c ≤ hi

/-- Source: Lei 73/2025 [corpo] art. 9 n.ºs 1 e 3 (vigor 1900-01-01). Attempt is punishable with the
consummated frame "especialmente atenuada"; the attenuation comes from the subsidiary regime (art. 13)
and is a parameter. -/
def attemptFrame (attenuate : Cents × Cents → Cents × Cents) (consummated : Cents × Cents) :
    Cents × Cents := attenuate consummated

theorem negligent_frames_nonempty :
    ∀ f ∈ frames73, negligentAllows f.1 f.2 f.1 := by
  intro f hf
  simp only [frames73, List.mem_cons, List.mem_nil_iff, or_false] at hf
  unfold negligentAllows
  rcases hf with h | h | h | h | h | h <;> subst h <;> decide

theorem negligent_max_le (lo hi c : Cents) (h0 : 0 ≤ c) (h : negligentAllows lo hi c) : c ≤ hi := by
  unfold negligentAllows at h; unfold Cents at *; omega

end Law.Acts.Varios.P2040
