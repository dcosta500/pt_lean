import Law.Common
import Law.Penal.Frames

/-!
# Lei 14/1979 (election of the Assembleia da República): general count, results map, electoral
# appeal deadlines, prescription and the electoral crimes of arts. 128–153

## Articles formalized
109 (elements of the general count; 48-hour resumption; telegraphic basis in the autonomous regions),
111-A (end of the general count: 10th day; reconvening after adjourned / annulled voting),
113 (acta of the general count; two copies to the CNE within two days),
115 (national map: eight days after the last acta; contents a)–g)),
118 (appeal to the Tribunal Constitucional: 24 h + 24 h + 48 h),
126 (one-year prescription),
128, 129, 130, 135, 136, 137, 139, 140, 141, 142, 149, 150, 151, 152, 153 (crime frames),
132 (coimas on radio / television stations), 133 (suspension of the direito de antena),
134 (procedure of that suspension).

## Modelling choices and readings
* Days are `Nat` day numbers (e.g. `Date.toDays`), hours are `Nat` hour numbers. "até ao 10.º dia posterior
  à eleição" = day ≤ election + 10; "nos dois dias posteriores" = day ≤ conclusion + 2; "nos oito dias
  subsequentes" = day ≤ reception + 8.
* Prison durations use the `Law.Penal.Frames` convention (1 month = 30 days, 1 year = 360 days). A frame
  "prisão até X" has `pmin = 0` (the CP general minimum then applies, `Frames.effLo`). The cumulative fines
  ("e multa de … a …") are kept in **escudos**, as in the DB text; no euro conversion is made (the
  conversion rate is not in the DB).
* Art. 118 n.º 3 "manda notificar imediatamente": the notification hour is an input (`notifiedAt`), the
  24-hour answer period runs from it. Art. 134 n.º 2 likewise.
* Art. 133 n.º 2: "o número de dias que a campanha ainda durar" on campaign day `k` days before the election
  is `k - 1` (the campaign ends at 24 h of the antevéspera, art. 53).
* Art. 152 n.º 3 "Será agravada a pena" gives no measure: the aggravated frame is a parameter, required only
  not to be lighter than the base frame.
* Art. 139 n.º 2 "matéria francamente desactualizada", art. 130 "com o intuito de o prejudicar ou injuriar",
  art. 133 n.º 1 a) "possam constituir crime …" and the gravity grading of art. 133 n.º 2 are `Bool` inputs.
* Art. 137 refers to "os deveres impostos pelo n.º 2 do artigo 65.º e pelo artigo 69.º"; the current art. 65
  n.º 2 (vigor 2011-12-01) states an equal-sharing rule rather than an owner's duty. The breach is an input.

## Theorems
* `reconvene_within_term`: after a new vote under art. 90 n.º 2 b) (same weekday of the following week) the
  art. 111-A n.º 2 reconvening (day + 8) still falls inside the 10-day term of n.º 1;
  `reconvene_can_exceed_term`: after a late recognition of impossibility it does not ("sem prejuízo").
* `acta_to_cne_latest`: in the ordinary case the CNE receives the actas' dispatch by election day + 12.
* `appeal_decision_latest`: with immediate notification the TC decision is due ≤ 96 h after the edital.
* `presc126_always_shorter`: the 1-year electoral prescription is shorter than the CP art. 118 period of any
  crime (≥ 2 years).
* `campaign_reflection_partition`: art. 53 campaign and the art. 141 n.º 1 ban (day of / day before the
  election) are disjoint and contiguous.
* `art141_n2_heavier`: on election day within 500 m, the n.º 2 fine frame strictly dominates n.º 1.
* `art132_tv_double_radio`: the television coima frame is exactly twice the radio frame.
* `voto_plurimo_disjoint`: the AR-election maximum (2 years, art. 149) is the presidential-election
  minimum (DL 319-A/1976 art. 137: 2–8 years) — the same conduct, frames meeting only at 2 years.
* `suspension_max_13`, `suspension_moot_late`: art. 133 suspension is at most 13 days; a request made in
  the last 48 h of the campaign can be decided (art. 134) when no campaign day remains.
* `art142_unreachable`, `art142_time_barred`: art. 142 punishes infringement of art. 60, which Lei 31/91
  art. 16 revoked from 1991-07-25 (art. 142 itself was not revoked); any punishable fact predates that day
  and, by art. 126, its procedure prescribed by 1992-07-25 (FINDING, static reading of the remission).
* `frames_ordered_within_regra`: every frame of the batch is ordered and within the CP art. 41 limits.

## Left out
Art. 113 n.º 1 and art. 115 a)–g) contents are modelled as records without arithmetic checks (the statute
does not state the identities between them; the base of the percentage in al. e) is not stated). The
revoked art. 125 accessory suspension of political rights is not applied. Art. 132 n.º 2 (CNE competence)
is a constant.
-/

namespace Law.Acts.Lei_14_1979.P027

open Law.Penal.Frames (month year presc118 effLo prisonMin prisonMaxRegra)

/-! ## Art. 109 — elements of the general count -/

/-- Source: Lei 14/1979 [decreto] art. 109 n.º 2 (vigor 1900-01-01). When elements of some polling
station are missing, the count starts with what was received and the president sets a new meeting
"dentro das quarenta e oito horas seguintes" (hours). -/
def resumeMeetingOk (startHour meetingHour : Nat) : Prop :=
  startHour ≤ meetingHour ∧ meetingHour ≤ startHour + 48

/-- Source: Lei 14/1979 [decreto] art. 109 n.º 1, n.º 3 (vigor 1900-01-01). Admissible basis of the
general count: the actas, cadernos and accompanying documents always; telegraphic correspondence from the
municipal presidents only in the Açores and Madeira. -/
inductive Basis | actas | telegraph
  deriving DecidableEq, Repr

/-- Source: Lei 14/1979 [decreto] art. 109 n.º 3 (vigor 1900-01-01). Whether a basis may be used. -/
def basisAllowed (autonomousRegion : Bool) : Basis → Bool
  | .actas => true
  | .telegraph => autonomousRegion

/-! ## Art. 111-A — end of the general count -/

/-- Source: Lei 14/1979 [decreto] art. 111-A n.º 1 (vigor 1995-04-12). The general count is concluded
"até ao 10.º dia posterior à eleição". -/
def countTermDay (election : Nat) : Nat := election + 10

/-- Source: Lei 14/1979 [decreto] art. 111-A n.º 2 (vigor 1995-04-12). After an adjourned or annulled
vote, the assembly reconvenes "no dia seguinte ao da votação ou ao do reconhecimento da sua
impossibilidade" (art. 90 n.º 3). `event` = day of the new vote or of the recognition. -/
def reconveneDay (event : Nat) : Nat := event + 1

/-- Source: Lei 14/1979 [decreto] art. 111-A n.º 1–2 (vigor 1995-04-12). Deadline for completing the
count of the circle: day 10, unless n.º 2 applies, then the reconvening day. -/
def countDeadline (election : Nat) (adjournedEvent : Option Nat) : Nat :=
  match adjournedEvent with
  | none => countTermDay election
  | some e => max (countTermDay election) (reconveneDay e)

/-- Art. 90 n.º 2 b): the new vote takes place "no mesmo dia da semana seguinte" (= election + 7).
With it the art. 111-A n.º 2 reconvening (election + 8) stays within the 10-day term. -/
theorem reconvene_within_term (e : Nat) : reconveneDay (e + 7) ≤ countTermDay e := by
  unfold reconveneDay countTermDay; omega

/-- A recognition of impossibility (art. 90 n.º 2 c) on day ≥ 10 pushes the reconvening beyond the
art. 111-A n.º 1 term; n.º 1 yields ("sem prejuízo do disposto no número seguinte"). -/
theorem reconvene_can_exceed_term (e r : Nat) (h : e + 10 ≤ r) :
    countTermDay e < reconveneDay r ∧ countDeadline e (some r) = reconveneDay r := by
  simp only [countDeadline, countTermDay, reconveneDay]; omega

/-! ## Art. 113 — acta of the general count -/

/-- Source: Lei 14/1979 [decreto] art. 113 n.º 1 (vigor 2011-12-01). Contents of the acta, drawn up
"imediatamente": results, reclamações / protestos / contraprotestos (art. 108 n.º 3) and the decisions. -/
structure ActaApuramento where
  results : List (String × Nat)
  complaints : List String
  decisions : List String

/-- Source: Lei 14/1979 [decreto] art. 113 n.º 2 (vigor 2011-12-01). Two copies sent to the CNE "nos
dois dias posteriores àquele em que se concluir o apuramento geral", by registered post or by hand
against receipt. -/
def actaDispatchOk (conclusion dispatch copies : Nat) (registeredOrByHand : Bool) : Prop :=
  conclusion ≤ dispatch ∧ dispatch ≤ conclusion + 2 ∧ copies = 2 ∧ registeredOrByHand = true

/-- Ordinary case: count concluded by day 10, actas dispatched by election day + 12. -/
theorem acta_to_cne_latest (e c d : Nat) (hc : c ≤ countTermDay e) (h : actaDispatchOk c d 2 true) :
    d ≤ e + 12 := by
  unfold actaDispatchOk at h; unfold countTermDay at hc; omega

/-! ## Art. 115 — national map -/

/-- Source: Lei 14/1979 [decreto] art. 115 (vigor 1900-01-01). Per-circle row of the official map,
al. a)–g) (totals are the sums over circles). -/
structure MapRow where
  registered : Nat
  voters : Nat
  blank : Nat
  null : Nat
  votesByList : List (String × Nat)
  seatsByList : List (String × Nat)
  elected : List (String × String)

/-- Source: Lei 14/1979 [decreto] art. 115 (vigor 1900-01-01). The CNE publishes the map in the Diário
da República "nos oito dias subsequentes à recepção das actas de apuramento geral de todos os círculos":
the term runs from the last reception. -/
def mapPublicationOk (receptions : List Nat) (publication : Nat) : Prop :=
  let last := receptions.foldr max 0
  last ≤ publication ∧ publication ≤ last + 8

/-! ## Art. 118 — appeal to the Tribunal Constitucional (hours) -/

/-- Source: Lei 14/1979 [decreto] art. 118 n.º 1 (vigor 2011-12-01). The appeal is lodged "no prazo de
vinte e quatro horas, a contar da afixação do edital a que se refere o artigo 112.º". -/
def appealInTime (edital filed : Nat) : Prop := edital ≤ filed ∧ filed ≤ edital + 24

/-- Source: Lei 14/1979 [decreto] art. 118 n.º 2 (vigor 2011-12-01). Telegraph / telex filing allowed
only for circles of the autonomous regions (evidence sent later). -/
def telegraphFilingAllowed (autonomousRegionCircle : Bool) : Bool := autonomousRegionCircle

/-- Source: Lei 14/1979 [decreto] art. 118 n.º 3 (vigor 2011-12-01). End of the 24-hour answer period
of mandatários, candidates and parties, counted from notification. -/
def answerDeadline (notifiedAt : Nat) : Nat := notifiedAt + 24

/-- Source: Lei 14/1979 [decreto] art. 118 n.º 4 (vigor 2011-12-01). The Plenary decides "nas 48 horas
subsequentes ao termo do prazo previsto no número anterior". -/
def decisionDeadline (notifiedAt : Nat) : Nat := answerDeadline notifiedAt + 48

/-- With immediate notification on filing, the decision is due at most 96 h after the edital. -/
theorem appeal_decision_latest (edital filed : Nat) (h : appealInTime edital filed) :
    decisionDeadline filed ≤ edital + 96 := by
  unfold appealInTime at h; unfold decisionDeadline answerDeadline; omega

/-! ## Art. 126 — prescription -/

/-- Source: Lei 14/1979 [decreto] art. 126 (vigor 1900-01-01). "O procedimento por infracções
eleitorais prescreve no prazo de um ano a contar da prática do facto punível" (years). -/
def prescYears : Nat := 1

/-- Calendar date one year later (same month and day). -/
def plusOneYear (t : Law.Date) : Law.Date := ⟨t.y + 1, t.m, t.d⟩

/-- Source: Lei 14/1979 [decreto] art. 126 (vigor 1900-01-01). The procedure is time-barred on `now`
when one year from the fact has run.

Source: DL 47344/1966 [anexo] arts. 279 c) and 296 (vigor 1900-01-01). The period lasts until
24:00 of the corresponding day. -/
def prescribed (fact now : Law.Date) : Prop := plusOneYear fact < now

/-- The year from a fact of 10 March 2024 ends on 10 March 2025. -/
example :
    ¬ prescribed ⟨2024, 3, 10⟩ ⟨2025, 3, 10⟩ ∧ prescribed ⟨2024, 3, 10⟩ ⟨2025, 3, 11⟩ := by
  simp only [prescribed]
  decide

/-- Every CP art. 118 period (≥ 2 years) is longer than the electoral one; art. 126 is a special
shortening for every frame. -/
theorem presc126_always_shorter (hi : Nat) : prescYears < presc118 hi := by
  unfold prescYears presc118; (repeat' split) <;> omega

/-! ## Penalty frames (arts. 128–153) -/

/-- A criminal frame: prison in days (`pmin = 0` for "até"), cumulative fine in escudos (0/0 if none). -/
structure Frame where
  pmin : Nat
  pmax : Nat
  fmin : Nat
  fmax : Nat
  deriving DecidableEq, Repr

/-- Source: Lei 14/1979 [decreto] art. 128 (vigor 1900-01-01). Accepting candidacy without passive
electoral capacity, with dolo: prison 6 months – 2 years and fine 10000$00–100000$00. -/
def f128 : Frame := ⟨6 * month, 2 * year, 10000, 100000⟩
/-- Source: Lei 14/1979 [decreto] art. 128 (vigor 1900-01-01). Elements of the crime. -/
def c128 (hasPassiveCapacity dolo : Bool) : Bool := !hasPassiveCapacity && dolo

/-- Source: Lei 14/1979 [decreto] art. 129 (vigor 1900-01-01). Breach of the art. 57 neutrality duties:
prison up to 1 year and fine 5000$00–20000$00. -/
def f129 : Frame := ⟨0, 1 * year, 5000, 20000⟩
/-- Source: Lei 14/1979 [decreto] art. 129 (vigor 1900-01-01). Only persons covered by art. 57, and only
from the publication of the decree setting the election (art. 57 n.º 4). -/
def c129 (coveredByArt57 breach afterElectionDecree : Bool) : Bool :=
  coveredByArt57 && breach && afterElectionDecree

/-- Source: Lei 14/1979 [decreto] art. 130 (vigor 1900-01-01). Misuse of a party's name / acronym /
symbol: prison up to 1 year and fine 1000$00–5000$00. -/
def f130 : Frame := ⟨0, 1 * year, 1000, 5000⟩

/-- Campaign days per art. 53: from the 14th day before to the antevéspera (`k` = days before the
election). -/
def inCampaign (k : Nat) : Bool := 2 ≤ k && k ≤ 14

/-- Source: Lei 14/1979 [decreto] art. 130 (vigor 1900-01-01). Only "durante a campanha eleitoral" and
"com o intuito de o prejudicar ou injuriar". -/
def c130 (daysBefore : Nat) (intentToHarm : Bool) : Bool := inCampaign daysBefore && intentToHarm

/-- Source: Lei 14/1979 [decreto] art. 135 (vigor 1900-01-01). Preventing an electoral meeting:
prison 6 months – 1 year and fine 5000$00–50000$00. -/
def f135 : Frame := ⟨6 * month, 1 * year, 5000, 50000⟩

/-- Source: Lei 14/1979 [decreto] art. 136 (vigor 1900-01-01). Promoting meetings in breach of art. 59:
prison up to 6 months, no fine. -/
def f136 : Frame := ⟨0, 6 * month, 0, 0⟩

/-- Source: Lei 14/1979 [decreto] art. 137 (vigor 1900-01-01). Owner / operator of a venue breaching
art. 65 n.º 2 or art. 69: prison up to 6 months and fine 10000$00–50000$00. -/
def f137 : Frame := ⟨0, 6 * month, 10000, 50000⟩
/-- Source: Lei 14/1979 [decreto] art. 137 (vigor 1900-01-01). Subject must be owner or operator. -/
def c137 (ownerOrOperator breach65n2 breach69 : Bool) : Bool := ownerOrOperator && (breach65n2 || breach69)

/-- Source: Lei 14/1979 [decreto] art. 139 n.º 1 (vigor 1900-01-01). Damaging posted propaganda:
prison up to 6 months and fine 1000$00–10000$00. -/
def f139 : Frame := ⟨0, 6 * month, 1000, 10000⟩
/-- Source: Lei 14/1979 [decreto] art. 139 n.º 1–2 (vigor 1900-01-01). Punishable unless the material was
posted on the agent's own house or establishment without consent, or is "francamente desactualizada". -/
def c139 (damaged postedOnOwnPremisesWithoutConsent clearlyOutdated : Bool) : Bool :=
  damaged && !(postedOnOwnPremisesWithoutConsent || clearlyOutdated)

/-- Source: Lei 14/1979 [decreto] art. 140 (vigor 1900-01-01). Postal employee diverting propaganda:
prison up to 1 year and fine 500$00–5000$00. -/
def f140 : Frame := ⟨0, 1 * year, 500, 5000⟩

/-- Source: Lei 14/1979 [decreto] art. 141 n.º 1 (vigor 1900-01-01). Propaganda on election day or the
day before: prison up to 6 months and fine 500$00–5000$00. -/
def f141_1 : Frame := ⟨0, 6 * month, 500, 5000⟩
/-- Source: Lei 14/1979 [decreto] art. 141 n.º 2 (vigor 1900-01-01). Propaganda on election day in or
within 500 m of polling stations: prison up to 6 months and fine 1000$00–10000$00. -/
def f141_2 : Frame := ⟨0, 6 * month, 1000, 10000⟩
/-- Source: Lei 14/1979 [decreto] art. 141 n.º 1 (vigor 1900-01-01). Days covered by n.º 1. -/
def c141_1 (daysBefore : Nat) : Bool := daysBefore ≤ 1
/-- Source: Lei 14/1979 [decreto] art. 141 n.º 2 (vigor 1900-01-01). Election day, distance ≤ 500 m. -/
def c141_2 (daysBefore distanceM : Nat) : Bool := daysBefore == 0 && distanceM ≤ 500

/-- Source: Lei 14/1979 [decreto] art. 142 (vigor 1900-01-01). Infringing art. 60 (polls): prison up to
1 year and fine 5000$00–100000$00. -/
def f142 : Frame := ⟨0, 1 * year, 5000, 100000⟩
/-- Revocation of art. 60 by Lei 31/91 art. 16, "em vigor a partir de 1991-07-25" (DB note on art. 60). -/
def art60RevokedFrom : Law.Date := ⟨1991, 7, 25⟩
/-- Source: Lei 14/1979 [decreto] art. 142 (vigor 1900-01-01). Static remission: the fact must infringe
art. 60 while it was in force. -/
def c142 (fact : Law.Date) (infringesArt60Text : Bool) : Bool :=
  infringesArt60Text && decide (fact < art60RevokedFrom)

/-- Source: Lei 14/1979 [decreto] art. 149 (vigor 1900-01-01). Voting more than once: prison 6 months –
2 years and fine 20000$00–100000$00. -/
def f149 : Frame := ⟨6 * month, 2 * year, 20000, 100000⟩

/-- Source: DL 319-A/1976 [decreto] art. 137 (vigor 1900-01-01). Presidential election, voting more than
once: "prisão maior de dois a oito anos" (no fine). -/
def f149PR : Frame := ⟨2 * year, 8 * year, 0, 0⟩

/-- Source: Lei 14/1979 [decreto] art. 150 (vigor 1900-01-01). Companion of a blind / disabled voter
expressing his will unfaithfully with dolo: prison 6 months – 2 years and fine 5000$00–20000$00. -/
def f150 : Frame := ⟨6 * month, 2 * year, 5000, 20000⟩

/-- Source: Lei 14/1979 [decreto] art. 151 n.º 1 (vigor 1900-01-01). Obtaining revelation of the vote in
or within 500 m of the polling station by coercion / artifice / ascendancy: prison up to 6 months. -/
def f151_1 : Frame := ⟨0, 6 * month, 0, 0⟩
/-- Source: Lei 14/1979 [decreto] art. 151 n.º 2 (vigor 1900-01-01). Revealing one's own vote there:
fine 100$00–1000$00 only. -/
def f151_2 : Frame := ⟨0, 0, 100, 1000⟩
/-- Source: Lei 14/1979 [decreto] art. 151 n.º 1–2 (vigor 1900-01-01). Spatial element: ≤ 500 m. -/
def c151 (distanceM : Nat) : Bool := distanceM ≤ 500

/-- Source: Lei 14/1979 [decreto] art. 152 n.º 1–2 (vigor 1900-01-01). Coercion / fraud on a voter (to
vote for a list or abstain) or on a candidate (to withdraw): prison 6 months – 2 years. -/
def f152 : Frame := ⟨6 * month, 2 * year, 0, 0⟩
/-- Source: Lei 14/1979 [decreto] art. 152 n.º 3 (vigor 1900-01-01). Aggravated when the threat uses a
weapon or the violence is by two or more persons; the measure is not stated, so the aggravated frame is a
parameter `agg`, accepted only if it is not lighter than the base. -/
def f152Applied (agg : Frame) (armedThreat : Bool) (violenceBy : Nat) : Option Frame :=
  if armedThreat || 2 ≤ violenceBy then
    (if f152.pmin ≤ agg.pmin ∧ f152.pmax ≤ agg.pmax then some agg else none)
  else some f152

/-- Source: Lei 14/1979 [decreto] art. 153 (vigor 1900-01-01). Abuse of public functions or of a
minister of religion to steer voters: prison 6 months – 2 years and fine 10000$00–100000$00. -/
def f153 : Frame := ⟨6 * month, 2 * year, 10000, 100000⟩

/-- All prison/fine frames of the batch. -/
def frames : List Frame :=
  [f128, f129, f130, f135, f136, f137, f139, f140, f141_1, f141_2, f142, f149, f150, f151_1, f151_2,
   f152, f153]

/-- Every frame is ordered, and its prison part lies within CP art. 41 n.º 1 (1 month – 20 years). -/
theorem frames_ordered_within_regra :
    frames.all (fun f => f.pmin ≤ f.pmax && f.fmin ≤ f.fmax &&
      (f.pmax == 0 || (prisonMin ≤ effLo f.pmin && f.pmax ≤ prisonMaxRegra))) = true := by
  decide

/-- Art. 53 campaign (days 14…2 before) and the art. 141 n.º 1 ban (days 1, 0) never overlap and
together cover days 0…14 without a gap. -/
theorem campaign_reflection_partition (k : Nat) :
    (k ≤ 14 → (inCampaign k = true ∨ c141_1 k = true)) ∧ ¬(inCampaign k = true ∧ c141_1 k = true) := by
  unfold inCampaign c141_1; constructor <;> intro h <;> simp_all <;> omega

/-- Every n.º 2 case is also a n.º 1 case, and the n.º 2 fine frame is strictly heavier at both ends
(same prison): n.º 2 is the special, aggravated rule. -/
theorem art141_n2_heavier (k d : Nat) (h : c141_2 k d = true) :
    c141_1 k = true ∧ f141_1.pmax = f141_2.pmax ∧ f141_1.fmin < f141_2.fmin ∧ f141_1.fmax < f141_2.fmax := by
  unfold c141_2 at h; unfold c141_1; simp at h
  refine ⟨by simp; omega, rfl, by decide, by decide⟩

/-- AR election: the maximum for voting twice (2 years) is the minimum in the presidential election. -/
theorem voto_plurimo_disjoint : f149.pmax = f149PR.pmin ∧ 3 * f149.pmax < f149PR.pmax ∧ f149PR.fmax = 0 := by
  decide

/-! ## Arts. 132–134 — radio / television -/

/-- Radio or television station. -/
inductive Station | radio | tv
  deriving DecidableEq, Repr

/-- Source: Lei 14/1979 [decreto] art. 132 n.º 1 a)–b) (vigor 1995-08-23). Coima per infraction of
arts. 62–63, in escudos: radio 750000$00–2500000$00; television 1500000$00–5000000$00. -/
def coima132 : Station → Nat × Nat
  | .radio => (750000, 2500000)
  | .tv => (1500000, 5000000)

/-- Source: Lei 14/1979 [decreto] art. 132 n.º 2 (vigor 1995-08-23). Applying authority. -/
def coima132Authority : String := "Comissão Nacional de Eleições"

theorem art132_tv_double_radio :
    (coima132 .tv).1 = 2 * (coima132 .radio).1 ∧ (coima132 .tv).2 = 2 * (coima132 .radio).2 := by decide

/-- Source: Lei 14/1979 [decreto] art. 133 n.º 1 (vigor 1995-04-12). Grounds: a) expressions / images
that may constitute defamation, offence to democratic institutions, call to disorder, incitement …;
b) commercial advertising. -/
def suspensionGround (offensiveContent commercialAdvertising : Bool) : Bool :=
  offensiveContent || commercialAdvertising

/-- Source: Lei 14/1979 [decreto] art. 133 n.º 2 (vigor 1995-04-12). Remaining campaign days on the
day `k` days before the election (campaign ends at 24 h of the antevéspera, art. 53). -/
def remainingCampaignDays (k : Nat) : Nat := k - 1

/-- Source: Lei 14/1979 [decreto] art. 133 n.º 2 (vigor 1995-04-12). Admissible duration: "entre um dia
e o número de dias que a campanha ainda durar"; it covers all stations even if the fault occurred on one. -/
def suspensionDaysOk (k days : Nat) : Prop := 1 ≤ days ∧ days ≤ remainingCampaignDays k

theorem suspension_max_13 (k days : Nat) (hk : inCampaign k = true) (h : suspensionDaysOk k days) :
    days ≤ 13 := by
  unfold inCampaign at hk; unfold suspensionDaysOk remainingCampaignDays at h; simp at hk; omega

/-- Source: Lei 14/1979 [decreto] art. 134 n.º 2, n.º 4 (vigor 1995-04-12). Hours: answer period of
24 h from the (telegraphic) notification, then decision "no prazo de um dia". -/
def suspensionDecisionDeadline (notifiedAt : Nat) : Nat := notifiedAt + 24 + 24

/-- Hours from campaign start (art. 53: 13 days). -/
def campaignHours : Nat := 13 * 24

/-- A request notified in the last 48 h of the campaign may lawfully be decided when the campaign is over:
no admissible suspension (≥ 1 day) remains. -/
theorem suspension_moot_late (n : Nat) (h : campaignHours ≤ n + 48) :
    campaignHours ≤ suspensionDecisionDeadline n := by
  unfold suspensionDecisionDeadline; omega

/-! ## Art. 142 and art. 126 — the orphan crime -/

/-- After the revocation of art. 60 (static reading), art. 142 catches no fact. -/
theorem art142_unreachable (fact : Law.Date) (b : Bool) (h : art60RevokedFrom ≤ fact) :
    c142 fact b = false := by
  unfold c142
  have : ¬ fact < art60RevokedFrom := by
    show ¬ fact.key < art60RevokedFrom.key; exact Nat.not_lt.mpr h
  simp [this]

/-- Any fact still punishable under art. 142 has, by art. 126, prescribed by 1992-07-25 (absent
suspension / interruption). -/
theorem art142_time_barred (fact now : Law.Date) (b : Bool) (h : c142 fact b = true)
    (hnow : (⟨1992, 7, 25⟩ : Law.Date) ≤ now) : prescribed fact now := by
  unfold c142 at h; simp at h
  have h1 : fact.key < art60RevokedFrom.key := h.2
  have h2 : (⟨1992, 7, 25⟩ : Law.Date).key ≤ now.key := hnow
  show (plusOneYear fact).key < now.key
  unfold plusOneYear Law.Date.key at *; unfold art60RevokedFrom at h1; simp at *; omega

end Law.Acts.Lei_14_1979.P027
