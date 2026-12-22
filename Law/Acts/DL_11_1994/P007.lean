import Law.Common

/-!
# DL 11/1994 (gas servitudes): content of servitudes, liability, vistoria, notification, publicity, arbitration, extinction

## Articles formalized
7 (safety distances: 10 m for hazardous deposits, unless special law demands more; 5 m for straw and combustible shrubs;
works under the technical regulations with prior contact of the concessionaire), 8 (duties of the owners; when an owner
is exempt from liability for damage caused by works; who is compensated), 10 (exercise of the servitude does not wait for
the indemnity; vistoria ad perpetuam rei memoriam, 10-day request period from three triggers), 11 (designation of the
perito, 10-day period to perform the vistoria, notice to the owner, costs), 12 (contents of the notification, 30-day
minimum antecedence, 30-day period for the registries, publication for unknown owners), 13 (editais for at least 30 days,
announcements, 10-day comment period, 10-day forwarding period, fiction of n.º 4), 14 (15-day DGE period; silence means
"não aceite"), 17 (arbitration: appointment, 30-day start, decision by majority or by the closest laudos), 24 (caducity,
duties on cessation, 30-day registration period, no further indemnity).

## Modelling choices and readings
* Days are abstract day numbers (`Nat`). The decree gives no counting rule, so periods are counted nominally as
  `trigger + n`, inclusive of the last day; the start day is excluded by using `t + n` as last day. This is a modelling
  choice; any CPA/CC refinement only shifts the end days.
* Distances are in centimetres (`Nat`), so 10 m = `1000`, 5 m = `500`.
* "Sem prejuízo de legislação específica ... distâncias superiores" (art. 7 n.º 1 a)) is a parameter `specialMinCm`
  (0 if none) and the effective minimum is `max 1000 specialMinCm`.
* Judgement facts (whether a material "possa prejudicar a segurança", compliance with the technical regulations, whether
  reposition is "razoavelmente possível", whether factual elements may disappear) are `Bool` inputs.
* Art. 8 n.º 3: the five days have no stated trigger; we count them from the concessionaire's receipt of the registered
  letter of n.º 2. The exemption needs the letter to have been sent.
* Art. 14 n.º 1: the 15 days have no stated trigger; we count them from the DGE's receipt of the forwarded exposições.
* Art. 17 n.º 5: laudos are in cents (`Int`); the decision is returned doubled (`decision2`) so that the arithmetic mean
  of two laudos stays exact. "Maioria" is read as two laudos with the same value.

## Findings
* Art. 17 n.os 2, 4 and 7: depends on the reading. The third arbitrator is chosen «por acordo de
  ambas, ou, na falta deste, pela DGE» (n.º 2), but the relator is «o árbitro designado pela DGE»
  (n.º 4), and n.º 7 splits the costs of the same arbitrator. Read literally, when the parties
  agree on the third arbitrator the DGE designates nobody, so the tribunal has no relator and
  n.º 7 has no object (`agreed_third_no_relator_literal`). If «o árbitro designado pela DGE» names
  the third arbitrator, as opposed to the two that the parties designate, he is the relator in
  both cases and there is no gap.

## Notes (not findings)
* Art. 17 n.º 5: the closest-laudos rule is not monotone and is discontinuous: with laudos 0, 1000 and 1900 cents the
  decision is 1450; raising the highest laudo to 2000 gives 1000, and to 2100 gives 500 (`decision_not_monotone`).
  The majority branch agrees with the closest-pair rule whenever exactly two laudos coincide (`majority_consistent`),
  and the decision always lies between the lowest and the highest laudo (`decision_between`). It is symmetric in the
  three laudos (`decision_symm`). This is a property of the method, not an inconsistency.
* Art. 10 n.º 2 wants the vistoria "previamente ao exercício" of the servitude, but the designation of the perito by the
  president of the relação (art. 11 n.º 3) has no period. With the 30-day antecedence of art. 12 n.º 2 the vistoria is
  guaranteed to precede the exercise only if postal transit plus designation delay is under 10 days
  (`vistoria_before_exercise`, `vistoria_after_exercise_possible`). Art. 12 n.º 2's antecedence covers the letter; the
  publication of art. 12 n.º 6 (trigger b) of art. 10 n.º 3) has no antecedence of its own.
* Art. 13–14: with announcements made on the day the letter is sent exactly 30 days ahead, a comment sent on the 10th
  day, forwarded on the 10th day after receipt and decided on the 15th day ends at least 5 days after the exercise began
  (`dge_window_after_exercise`). Nothing says the DGE must decide before the exercise, so this is a note.
* Art. 13 n.º 4 deems the 30-day posting of editais done once the DGE proves it sent the elements, whatever the
  municipalities did (`edital_fiction`).
* Art. 8 n.º 3: silence of the concessionaire for five days exempts the owner from liability "em tais condições", read
  literally whatever the care taken in executing the works (`silence_exempts`).
* Art. 24 n.º 2 d): the 30 days run from the date of the communication in c) of the safe conditions of a), and a) has no
  period, so nothing bounds the registration from the date of cessation. N.º 2 applies when "alguma" activity ceases,
  while n.º 1 makes the servitudes caduce only on cessation of "todas"; d) is read as covering the encargos of the ceased
  activity.

## Left out
Art. 8 n.º 6 (value fixed "nos termos previstos no presente diploma") and art. 17 n.º 6 (appeal under the Código das
Expropriações) are references. The contents of DL 374/89, the technical regulations of Portarias 695/90 and 788/90 and
art. 16 are not read here; art. 24 n.º 3's ceiling is a parameter.
-/

namespace Law.Acts.DL_11_1994.P007

open Law

/-! ## Art. 7 — content of the servitudes -/

/-- Source: DL 11/1994 [corpo] art. 7 n.º 1 a) (vigor 1900-01-01). Minimum distance of hazardous deposits from the infrastructure: 10 m (in cm). -/
def depositMinCm : Nat := 1000

/-- Source: DL 11/1994 [corpo] art. 7 n.º 1 c) (vigor 1900-01-01). Minimum distance of straw, hay or combustible shrub stacks: 5 m (in cm). -/
def stackMinCm : Nat := 500

/-- Source: DL 11/1994 [corpo] art. 7 n.º 1 a) (vigor 1900-01-01). A deposit is allowed if its material cannot harm the infrastructure, or if it lies at least 10 m away, or farther when special law requires a larger distance. -/
def depositAllowed (hazardous : Bool) (distCm specialMinCm : Nat) : Bool :=
  !hazardous || decide (max depositMinCm specialMinCm ≤ distCm)

/-- Source: DL 11/1994 [corpo] art. 7 n.º 1 c) (vigor 1900-01-01). Stacks of straw, hay or combustible shrubs must lie at least 5 m away. -/
def stackAllowed (distCm : Nat) : Bool := decide (stackMinCm ≤ distCm)

/-- Source: DL 11/1994 [corpo] art. 7 n.º 1 b), n.º 2 (vigor 1900-01-01). Railways, roads, poles, lines, pipes, cables and similar works comply only if they observe the technical regulations and the promoter contacted the concessionaire beforehand. -/
def worksCompliant (observesRegulations contactedBefore : Bool) : Bool :=
  observesRegulations && contactedBefore

/-- Special law can only tighten art. 7 n.º 1 a): a special minimum below 10 m changes nothing. -/
theorem special_only_tightens (h : Bool) (d s : Nat) (hs : s ≤ depositMinCm) :
    depositAllowed h d s = depositAllowed h d 0 := by
  simp only [depositMinCm] at hs
  simp [depositAllowed, depositMinCm, Nat.max_eq_left hs]

/-! ## Art. 8 — liability of the owners and of third parties -/

/-- Facts of a case of works on a property crossed by a gas servitude (art. 8 n.os 2–5). -/
structure WorksCase where
  /-- the owner sent the registered letter with acknowledgement of receipt (n.º 2) -/
  letterSent : Bool
  /-- a representative of the concessionaire was present -/
  repPresent : Bool
  /-- the owner observed the representative's determinations on how to execute the works -/
  followedDeterminations : Bool
  /-- day (counted from receipt of the letter) of the concessionaire's express reply, if any -/
  replyDay : Option Nat
  deriving Repr

/-- Source: DL 11/1994 [corpo] art. 8 n.º 3 (vigor 1900-01-01). Period for the concessionaire's express reply: five days. -/
def replyPeriod : Nat := 5

/-- Source: DL 11/1994 [corpo] art. 8 n.º 3 (vigor 1900-01-01). The concessionaire did not reply expressly within five days. -/
def silent (c : WorksCase) : Bool :=
  match c.replyDay with
  | none => true
  | some d => decide (replyPeriod < d)

/-- Source: DL 11/1994 [corpo] art. 8 n.os 2–3 (vigor 1900-01-01). After the registered request, the owner is exempt from liability for damage to the infrastructure if the representative was present and his determinations were observed, or if the concessionaire did not reply within five days. -/
def ownerExempt (c : WorksCase) : Bool :=
  c.letterSent && ((c.repPresent && c.followedDeterminations) || silent c)

/-- Source: DL 11/1994 [corpo] art. 8 n.º 5 (vigor 1900-01-01). The concessionaire is compensated for damage caused by persons outside its services, except in the cases of n.os 2 and 3. -/
def concessionaireCompensated (byOutsider : Bool) (c : WorksCase) : Bool :=
  byOutsider && !ownerExempt c

/-- Source: DL 11/1994 [corpo] art. 8 n.º 4 (vigor 1900-01-01). The owner is compensated for damage caused by the representative's determinations on how to execute the works. -/
def ownerCompensated (c : WorksCase) (damageFromDeterminations : Bool) : Bool :=
  c.repPresent && damageFromDeterminations

/-- Source: DL 11/1994 [corpo] art. 8 n.º 1 b) (vigor 1900-01-01). The owner must report to the authorities, the concessionaire, the DGE or the regional delegations facts he knows that may be infringements of DL 374/89 art. 10 or of this decree. -/
def reportDue (knows mayBeInfringement : Bool) : Bool := knows && mayBeInfringement

/-- Without the registered letter of n.º 2 the owner is never exempt. -/
theorem no_letter_no_exemption (c : WorksCase) (h : c.letterSent = false) : ownerExempt c = false := by
  simp [ownerExempt, h]

/-- Silence of the concessionaire beyond five days exempts the owner whatever he did on site. -/
theorem silence_exempts (c : WorksCase) (hl : c.letterSent = true) (hs : silent c = true) :
    ownerExempt c = true ∧ concessionaireCompensated true c = false := by
  simp [ownerExempt, concessionaireCompensated, hl, hs]

/-- A reply on day 5 keeps the owner liable if no representative came. -/
theorem reply_day5_keeps_liability :
    ownerExempt ⟨true, false, false, some 5⟩ = false ∧ ownerExempt ⟨true, false, false, some 6⟩ = true := by
  decide

/-! ## Art. 10 — vistoria ad perpetuam rei memoriam: request -/

/-- Source: DL 11/1994 [corpo] art. 10 n.º 1 (vigor 1900-01-01). The servitude powers may be exercised whatever the state of the indemnity process. -/
def exerciseAllowed (_indemnityStarted _indemnityPaid : Bool) : Bool := true

/-- Triggers of the 10-day period of art. 10 n.º 3. -/
inductive Trigger
  /-- receipt of the personal notification of art. 12 n.º 1 -/
  | notification (day : Nat)
  /-- publication of the map of art. 12 n.º 6 -/
  | publication (day : Nat)
  /-- later discovery of the factual elements of n.º 2 -/
  | discovery (day : Nat)
  deriving Repr, DecidableEq

/-- Source: DL 11/1994 [corpo] art. 10 n.º 3 a)–c) (vigor 1900-01-01). Day from which the period runs. -/
def Trigger.day : Trigger → Nat
  | .notification d | .publication d | .discovery d => d

/-- Source: DL 11/1994 [corpo] art. 10 n.º 3 (vigor 1900-01-01). Request period: 10 days. -/
def requestPeriod : Nat := 10

/-- Source: DL 11/1994 [corpo] art. 10 n.os 2–3 (vigor 1900-01-01). A request for a vistoria is admissible if it concerns factual elements that may disappear and matter to the indemnity, is in writing to the president of the relação, and is made within 10 days of the trigger. -/
def requestAdmissible (perishable relevant inWriting : Bool) (t : Trigger) (requestDay : Nat) : Bool :=
  perishable && relevant && inWriting && decide (t.day ≤ requestDay ∧ requestDay ≤ t.day + requestPeriod)

/-- Source: DL 11/1994 [corpo] art. 10 n.º 2 (vigor 1900-01-01). The vistoria is to precede the exercise of the servitude powers. -/
def vistoriaPrior (vistoriaDay exerciseStart : Nat) : Bool := decide (vistoriaDay < exerciseStart)

/-! ## Art. 11 — vistoria: perito, period, notice, costs -/

/-- Source: DL 11/1994 [corpo] art. 11 n.º 4 (vigor 1900-01-01). The perito performs the vistoria within 10 days of his designation. -/
def vistoriaPeriod : Nat := 10

/-- Source: DL 11/1994 [corpo] art. 11 n.º 4 (vigor 1900-01-01). The vistoria is on time if held within 10 days of the designation. -/
def vistoriaTimely (designation vistoriaDay : Nat) : Bool :=
  decide (designation ≤ vistoriaDay ∧ vistoriaDay ≤ designation + vistoriaPeriod)

/-- The parties to the servitude. -/
inductive Party | concessionaire | owner
  deriving Repr, DecidableEq

/-- Source: DL 11/1994 [corpo] art. 11 n.º 7 (vigor 1900-01-01). The costs of the vistoria are borne by the party that requested it. -/
def vistoriaCostBearer (requester : Party) : Party := requester

/-- Source: DL 11/1994 [corpo] art. 11 n.º 5 (vigor 1900-01-01). If the concessionaire requested the vistoria it must notify the owner of the date in writing, when he is or can be identified. -/
def ownerNoticeDue (requester : Party) (identifiable : Bool) : Bool :=
  decide (requester = .concessionaire) && identifiable

/-! ## Art. 12 — communication to the interested parties -/

/-- Source: DL 11/1994 [corpo] art. 12 n.º 2 (vigor 1900-01-01). Minimum antecedence of the communication: 30 days before the exercise of the servitude powers. -/
def antecedence : Nat := 30

/-- Source: DL 11/1994 [corpo] art. 12 n.º 2 (vigor 1900-01-01). The communication is dispatched at least 30 days before the exercise begins. -/
def communicationTimely (dispatch exerciseStart : Nat) : Bool := decide (dispatch + antecedence ≤ exerciseStart)

/-- Contents of the communication (art. 12 n.º 1 a)–g)). -/
structure Communication where
  area : Bool
  encargos : Bool
  indemnityProposal : Bool
  agreementProposal : Bool
  diligences : Bool
  contacts : Bool
  vistoriaInfo : Bool
  deriving Repr

/-- Source: DL 11/1994 [corpo] art. 12 n.º 1 a)–g) (vigor 1900-01-01). The communication is complete if it has items a), b), d), e), f), g), and c) whenever an indemnity proposal is possible. -/
def communicationComplete (c : Communication) (proposalPossible : Bool) : Bool :=
  c.area && c.encargos && (c.indemnityProposal || !proposalPossible) && c.agreementProposal &&
    c.diligences && c.contacts && c.vistoriaInfo

/-- Source: DL 11/1994 [corpo] art. 12 n.º 4 (vigor 1900-01-01). The tax office and the land registry answer within 30 days. -/
def registryPeriod : Nat := 30

/-- Source: DL 11/1994 [corpo] art. 12 n.º 4 (vigor 1900-01-01). The registries' answer is on time if given within 30 days of the request. -/
def registryTimely (requestDay answerDay : Nat) : Bool := decide (answerDay ≤ requestDay + registryPeriod)

/-- Source: DL 11/1994 [corpo] art. 12 n.º 6 (vigor 1900-01-01). Publication in the Diário da República by the DGE suffices to notify unknown owners once the diligences of n.º 3 were made and some owner remains unidentified. -/
def publicationSuffices (diligencesDone allIdentified : Bool) : Bool := diligencesDone && !allIdentified

/-- With the 30-day antecedence, the vistoria on trigger a) precedes the exercise when postal transit plus the
designation delay is under 10 days (every act on its last permitted day included). -/
theorem vistoria_before_exercise (dispatch transit delta req desig vist start : Nat)
    (hc : communicationTimely dispatch start = true)
    (hr : requestAdmissible true true true (.notification (dispatch + transit)) req = true)
    (hd : desig = req + delta) (hv : vistoriaTimely desig vist = true) (hs : transit + delta < 10) :
    vistoriaPrior vist start = true := by
  simp [communicationTimely, requestAdmissible, vistoriaTimely, vistoriaPrior, Trigger.day,
    antecedence, requestPeriod, vistoriaPeriod] at *
  omega

/-- Without a period for the designation, timely acts can put the vistoria after the start of the exercise. -/
theorem vistoria_after_exercise_possible :
    communicationTimely 0 30 = true ∧ requestAdmissible true true true (.notification 3) 13 = true ∧
      vistoriaTimely 20 30 = true ∧ vistoriaPrior 30 30 = false := by
  decide

/-! ## Art. 13 — publicity -/

/-- Source: DL 11/1994 [corpo] art. 13 n.º 1 a) (vigor 1900-01-01). Editais are posted for at least 30 days. -/
def editalMinDays : Nat := 30

/-- Source: DL 11/1994 [corpo] art. 13 n.º 1 a), n.º 4 (vigor 1900-01-01). The editais requirement is met if they were posted for at least 30 days, and is deemed met on proof that the DGE sent the elements. -/
def editalMet (postedDays : Nat) (dgeRemittanceProved : Bool) : Bool :=
  dgeRemittanceProved || decide (editalMinDays ≤ postedDays)

/-- Source: DL 11/1994 [corpo] art. 13 n.º 1 b) (vigor 1900-01-01). The newspaper announcements are contemporaneous with the dispatch of the communication of art. 12 n.º 2. -/
def announcementTimely (announcement dispatch : Nat) : Bool := decide (announcement = dispatch)

/-- Source: DL 11/1994 [corpo] art. 13 n.º 2 (vigor 1900-01-01). Comment period: 10 days from the announcements. -/
def commentPeriod : Nat := 10

/-- Source: DL 11/1994 [corpo] art. 13 n.º 2 (vigor 1900-01-01). A comment on the legality of the encargos is on time if sent by registered letter to the concessionaire within 10 days of the announcement. -/
def commentTimely (announcement sent : Nat) (registered : Bool) : Bool :=
  registered && decide (announcement ≤ sent ∧ sent ≤ announcement + commentPeriod)

/-- Source: DL 11/1994 [corpo] art. 13 n.º 3 (vigor 1900-01-01). The concessionaire forwards every comment to the DGE within 10 days of its receipt. -/
def forwardPeriod : Nat := 10

/-- Source: DL 11/1994 [corpo] art. 13 n.º 3 (vigor 1900-01-01). Forwarding on time. -/
def forwardTimely (receipt forwarded : Nat) : Bool := decide (receipt ≤ forwarded ∧ forwarded ≤ receipt + forwardPeriod)

/-- Proof of the DGE remittance satisfies the editais requirement even if nothing was posted. -/
theorem edital_fiction : editalMet 0 true = true ∧ editalMet 29 false = false := by decide

/-! ## Art. 14 — powers of the DGE on the comments -/

/-- Source: DL 11/1994 [corpo] art. 14 n.º 1 (vigor 1900-01-01). The DGE may issue recommendations or determinations within 15 days. -/
def dgePeriod : Nat := 15

/-- Source: DL 11/1994 [corpo] art. 14 n.os 1–2 (vigor 1900-01-01). Without a pronouncement within 15 days (counted, by our reading, from receipt) the comments are deemed not accepted. -/
def deemedNotAccepted (dgeReceipt : Nat) (pronounced : Option Nat) : Bool :=
  match pronounced with
  | none => true
  | some d => decide (dgeReceipt + dgePeriod < d)

/-- With the letter sent exactly 30 days ahead and each act on its last day, the DGE period ends at least 5 days
after the exercise began. -/
theorem dge_window_after_exercise (dispatch transit start : Nat) (hs : dispatch + antecedence = start) :
    let sent := dispatch + commentPeriod
    let fwd := sent + transit + forwardPeriod
    announcementTimely dispatch dispatch = true ∧ commentTimely dispatch sent true = true ∧
      forwardTimely (sent + transit) fwd = true ∧ start + 5 ≤ fwd + dgePeriod := by
  simp [announcementTimely, commentTimely, forwardTimely, commentPeriod, forwardPeriod, dgePeriod,
    antecedence] at *
  omega

/-! ## Art. 17 — arbitration -/

/-- Who appointed an arbitrator. -/
inductive Appointer | partyA | partyB | agreement | dge
  deriving Repr, DecidableEq

/-- Source: DL 11/1994 [corpo] art. 17 n.º 2 (vigor 1900-01-01). One arbitrator per party; the third by agreement of both or, failing it, by the DGE. -/
def appointers (agreedOnThird : Bool) : List Appointer :=
  [.partyA, .partyB, if agreedOnThird then .agreement else .dge]

/-- Source: DL 11/1994 [corpo] art. 17 n.º 4, n.º 7 (vigor 1900-01-01). The relator (and the
arbitrator whose costs both parties bear) is the arbitrator designated by the DGE, if there is
one: the literal reading. -/
def hasRelator (agreedOnThird : Bool) : Bool := (appointers agreedOnThird).contains .dge

/-- Source: DL 11/1994 [corpo] art. 17 n.º 3 (vigor 1900-01-01). The arbitrators start within 30 days of their nomination. -/
def startPeriod : Nat := 30

/-- Source: DL 11/1994 [corpo] art. 17 n.º 3 (vigor 1900-01-01). The arbitrators' start is on time. -/
def startTimely (nomination start : Nat) : Bool := decide (start ≤ nomination + startPeriod)

/-- Twice the closest-pair rule on sorted laudos `lo ≤ mid ≤ hi`: the mean of the two closest, or the middle laudo
if the differences are equal. -/
def pick (lo mid hi : Int) : Int :=
  if mid - lo < hi - mid then lo + mid
  else if hi - mid < mid - lo then mid + hi
  else 2 * mid

/-- Source: DL 11/1994 [corpo] art. 17 n.º 5 (vigor 1900-01-01). Twice the arbitral decision on three laudos (cents): the majority value if two laudos coincide; otherwise the mean of the two closest laudos, or the middle laudo if the two differences are equal. -/
def decision2 (x y z : Int) : Int :=
  if x = y then 2 * x else if x = z then 2 * x else if y = z then 2 * y else
  pick (min x (min y z)) (x + y + z - min x (min y z) - max x (max y z)) (max x (max y z))

/-- The closest-pair rule alone (art. 17 n.º 5 without the majority branch), doubled. -/
def closest2 (x y z : Int) : Int :=
  pick (min x (min y z)) (x + y + z - min x (min y z) - max x (max y z)) (max x (max y z))

/-- **Finding (depends on the reading).** When the parties agree on the third arbitrator, the DGE
designates none, so read literally n.º 4 (relator) and n.º 7 (costs) have no object. If those
words name the third arbitrator, there is no gap. -/
theorem agreed_third_no_relator_literal :
    hasRelator true = false ∧ hasRelator false = true := by decide

/-- The majority branch never contradicts the closest-pair rule. -/
theorem majority_consistent (x y z : Int) : decision2 x y z = closest2 x y z := by
  unfold decision2 closest2
  by_cases h1 : x = y
  · subst h1; simp only [if_true]; unfold pick; split <;> (try split) <;> omega
  by_cases h2 : x = z
  · subst h2; simp only [h1, if_false, if_true]; unfold pick; split <;> (try split) <;> omega
  by_cases h3 : y = z
  · subst h3; simp only [h1, if_false, if_true]; unfold pick; split <;> (try split) <;> omega
  simp only [h1, h2, h3, if_false]

/-- The decision lies between the lowest and the highest laudo. -/
theorem decision_between (x y z : Int) :
    2 * min x (min y z) ≤ decision2 x y z ∧ decision2 x y z ≤ 2 * max x (max y z) := by
  rw [majority_consistent]
  unfold closest2 pick
  split <;> (try split) <;> omega

/-- The decision does not depend on which arbitrator gave which laudo. -/
theorem decision_symm (x y z : Int) :
    decision2 x y z = decision2 y x z ∧ decision2 x y z = decision2 x z y := by
  simp only [majority_consistent]
  unfold closest2
  constructor <;> congr 1 <;> omega

/-- Not monotone, not continuous: raising the highest laudo from 19 € to 20 € to 21 € lowers the decision from
14,50 € to 10 € to 5 €. -/
theorem decision_not_monotone :
    decision2 0 1000 1900 = 2 * 1450 ∧ decision2 0 1000 2000 = 2 * 1000 ∧ decision2 0 1000 2100 = 2 * 500 := by
  decide

/-! ## Art. 24 — extinction of the servitudes -/

/-- Source: DL 11/1994 [corpo] art. 24 n.º 1 (vigor 1900-01-01). The servitudes caduce on definitive cessation of all the activities that grounded them. -/
def servitudesCaduce (activitiesCeased : List Bool) : Bool := activitiesCeased.all id

/-- Source: DL 11/1994 [corpo] art. 24 n.º 2 (vigor 1900-01-01). The duties of n.º 2 arise when any of the activities ceases definitively. -/
def cessationDutiesArise (activitiesCeased : List Bool) : Bool := activitiesCeased.any id

/-- Source: DL 11/1994 [corpo] art. 24 n.º 2 d) (vigor 1900-01-01). Registration of the extinction within 30 days of the date communicated under c). -/
def registrationPeriod : Nat := 30

/-- Source: DL 11/1994 [corpo] art. 24 n.º 2 a)–d) (vigor 1900-01-01). The operator complied: risks eliminated, reposition where reasonably possible, registered letter on the safe date, registration within 30 days of that date. -/
def cessationCompliant (risksEliminated reposed repositionPossible letterSent : Bool)
    (safeDate registration : Nat) : Bool :=
  risksEliminated && (reposed || !repositionPossible) && letterSent &&
    decide (registration ≤ safeDate + registrationPeriod)

/-- Source: DL 11/1994 [corpo] art. 24 n.º 3 (vigor 1900-01-01). On extinction the owners receive nothing beyond the counterpart provided in the final part of art. 16 n.º 1 (a parameter here). -/
def extinctionCompensation (art16FinalPart : Cents) : Cents := art16FinalPart

/-- Partial cessation triggers the duties of n.º 2 without the servitudes caducing under n.º 1. -/
theorem partial_cessation : cessationDutiesArise [true, false] = true ∧ servitudesCaduce [true, false] = false := by
  decide

end Law.Acts.DL_11_1994.P007
