import Law.Common

/-!
# LO 1/2001 (Lei Eleitoral dos Órgãos das Autarquias Locais), arts. 193 to 218: crimes, competence for coimas, contra-ordenações

## Articles formalized (LO 1/2001 [anexo])
* Crimes (Secção V of Capítulo II): arts. 193 (n.º 1 and 2), 194, 195, 196 (n.º 1 and 2), 197, 198, 199, 200, 201 and the
  aggravation of art. 202.
* Art. 203 (which organ applies the coima, n.º 1 to 3).
* Contra-ordenações: arts. 204 (n.º 1 to 4), 205 (n.º 1 and 2), 206, 207, 208, 210, 211, 213, 214, 215, 216, 217, 218.

## Modelling choices and readings
* A penalty frame (`Frame`) has an optional prison range in months and an optional fine range in days ("dias de multa").
  "Pena de prisão até 1 ano" is 0 to 12 months; the statute states no lower bound, which comes from the general part of the
  Código Penal and is not in these articles, so it is 0 here. Prison and fine are alternatives ("ou"): a `Sentence` is
  one or the other.
* Art. 193 n.º 2: "a pena não será, em qualquer caso, inferior a 1 ano" is read as raising the minimum of the prison
  range to 12 months while the maximum of n.º 1 (12 months) stays, so the president of the mesa faces exactly 12 months of
  prison and the fine alternative falls away (a fine is not "a pena ... inferior a 1 ano" comparable in days, so it is
  excluded). Under this reading `art193n2_exactly_twelve_months` holds.
* Art. 196 n.º 2: the text says "multa de 120 dias" (without "até"). It is encoded literally as a fine of exactly 120
  days; `art196n2_literal_vs_ate` shows how this differs from the "até 120 dias" of the other articles.
* Art. 202: "agravada de um terço nos seus limites mínimo e máximo" is `x + x/3` with exact floor division (no rounding
  rule is stated). It applies to the "moldura penal", hence to crimes only, not to coimas.
* Coimas are in escudos (`$00`), a separate unit from `Law.Cents` (the statute is in the old currency; no conversion is
  stated here). Both bounds are inclusive ("de ... a ...").
* Offences are encoded as a `Bool` condition over named facts; judgments ("ilegitimamente", "gravemente", "injustificadamente",
  "logo após") are input facts.
* Art. 203: three kinds of offender; the organ is the list of applicable organs. n.º 2 is the residual ("nos demais casos").
* Art. 215 has the only period in days for an act: the impediment is invoked «até três dias antes da
  eleição». By art. 229 n.º 1 («Os prazos previstos na presente lei são contínuos») these are
  consecutive days, Saturdays, Sundays and holidays included. They are counted back from the
  election, so that at least three days are left, and do not move. If the cause arose later, "logo
  após" is an input judgment. Art. 217: times are minutes since midnight; arriving exactly one hour
  before is in time.
* Art. 210 refers to the duties of arts. 57 and 60 n.º 4, art. 213 to arts. 64 and 65; they are abstracted as a Bool
  "failed the duties". Art. 124 (armed force) is abstracted likewise.

## Findings
None.

## Left out
Art. 209 and 212 (not in this batch). The content of the duties referred to in arts. 57, 60, 64, 65, 124 and art. 16 n.º 7.
-/

namespace Law.Acts.LO_1_2001.P035
open Law

/-! ## Penalty frames -/

/-- An inclusive range `(min, max)`. -/
structure Range where
  lo : Nat
  hi : Nat
  deriving DecidableEq, Repr

/-- Penalty frame: optional prison range (months) and optional fine range (days), alternatives. -/
structure Frame where
  prison : Option Range
  fine : Option Range
  deriving DecidableEq, Repr

/-- A sentence is a term of prison in months or a fine in days. -/
inductive Sentence
  | prison (months : Nat)
  | fine (days : Nat)
  deriving DecidableEq, Repr

/-- Whether a sentence lies in the frame. -/
def Frame.admits (f : Frame) : Sentence → Bool
  | .prison m => match f.prison with
      | some r => decide (r.lo ≤ m) && decide (m ≤ r.hi)
      | none => false
  | .fine d => match f.fine with
      | some r => decide (r.lo ≤ d) && decide (d ≤ r.hi)
      | none => false

/-- Frame "prisão até `p` meses ou multa até `d` dias". -/
def upTo (p d : Nat) : Frame := ⟨some ⟨0, p⟩, some ⟨0, d⟩⟩

/-- Source: LO 1/2001 [anexo] art. 202 (vigor 1900-01-01). Aggravation of a third on the minimum and maximum limits of the prison and fine ranges (floor division). -/
def aggravate (f : Frame) : Frame :=
  let g : Range → Range := fun r => ⟨r.lo + r.lo / 3, r.hi + r.hi / 3⟩
  ⟨f.prison.map g, f.fine.map g⟩

/-- The frame applies when the offence holds, and is aggravated when aggravating circumstances concur (art. 202). -/
def frameFor (f : Frame) (aggravating : Bool) : Frame := if aggravating then aggravate f else f

/-! ## Art. 193 -/
namespace Art193

/-- Source: LO 1/2001 [anexo] art. 193 n.º 1 (vigor 1900-01-01). Offence: preventing a party or coalition delegate from entering or leaving a voting or counting assembly, or trying to oppose the exercise of his powers. -/
def offence1 (isPartyOrCoalitionDelegate preventsEntryOrExit triesToOpposeExercise : Bool) : Bool :=
  isPartyOrCoalitionDelegate && (preventsEntryOrExit || triesToOpposeExercise)

/-- Source: LO 1/2001 [anexo] art. 193 n.º 1 (vigor 1900-01-01). Frame: prison up to 1 year or fine up to 120 days. -/
def frame1 : Frame := upTo 12 120

/-- Source: LO 1/2001 [anexo] art. 193 n.º 2 (vigor 1900-01-01). If the victim of the offence is the president of the mesa the penalty is never below 1 year (prison; maximum of n.º 1 kept, fine excluded). -/
def frame2 : Frame := ⟨some ⟨12, 12⟩, none⟩

/-- Source: LO 1/2001 [anexo] art. 193 n.º 1 (vigor 1900-01-01). Frame applicable, given whether the obstructed person is the president of the mesa (n.º 2). -/
def frame (obstructsPresident : Bool) : Frame := if obstructsPresident then frame2 else frame1

/-- Under the reading of the module header, exactly 12 months of prison are admissible for the president. -/
theorem art193n2_exactly_twelve_months (s : Sentence) :
    frame2.admits s = true ↔ s = .prison 12 := by
  cases s with
  | prison m => simp [Frame.admits, frame2] <;> omega
  | fine d => simp [Frame.admits, frame2]

/-- The president's frame is within the general frame of n.º 1 only at the 12-month limit: n.º 2 removes the fine and all lower terms. -/
theorem art193_president_subset (s : Sentence) : frame2.admits s = true → frame1.admits s = true := by
  cases s with
  | prison m => simp [Frame.admits, frame2, frame1, upTo] <;> omega
  | fine d => simp [Frame.admits, frame2]

/-- With the art. 202 aggravation, the president's frame is exactly 16 months. -/
theorem art193_president_aggravated : aggravate frame2 = ⟨some ⟨16, 16⟩, none⟩ := by decide

end Art193

/-! ## Art. 194 -/
namespace Art194

/-- Source: LO 1/2001 [anexo] art. 194 (vigor 1900-01-01). Offence: the president of the mesa of a voting or counting assembly illegitimately refuses to receive a complaint, protest or counter-protest. -/
def offence (isPresident refuses illegitimate : Bool) : Bool := isPresident && refuses && illegitimate

/-- Source: LO 1/2001 [anexo] art. 194 (vigor 1900-01-01). Frame: prison up to 2 years or fine up to 240 days. -/
def frame : Frame := upTo 24 240

end Art194

/-! ## Art. 195 -/
namespace Art195

/-- Source: LO 1/2001 [anexo] art. 195 (vigor 1900-01-01). Offence: in bad faith filing a complaint, appeal, protest or counter-protest, or challenging decisions of electoral organs by a manifestly unfounded appeal. -/
def offence (badFaith filesOrAppeals manifestlyUnfoundedChallenge : Bool) : Bool :=
  (badFaith && filesOrAppeals) || manifestlyUnfoundedChallenge

/-- Source: LO 1/2001 [anexo] art. 195 (vigor 1900-01-01). Frame: fine up to 100 days only (no prison). -/
def frame : Frame := ⟨none, some ⟨0, 100⟩⟩

end Art195

/-! ## Art. 196 -/
namespace Art196

/-- Source: LO 1/2001 [anexo] art. 196 n.º 1 (vigor 1900-01-01). Offence: by violence or taking part in tumult, disorder or uproar, preventing or gravely disturbing the holding, functioning or counting of a voting or counting assembly. -/
def offence1 (violenceOrTumult preventsOrGravelyDisturbs : Bool) : Bool := violenceOrTumult && preventsOrGravelyDisturbs

/-- Source: LO 1/2001 [anexo] art. 196 n.º 1 (vigor 1900-01-01). Frame: prison up to 5 years. -/
def frame1 : Frame := ⟨some ⟨0, 60⟩, none⟩

/-- Source: LO 1/2001 [anexo] art. 196 n.º 2 (vigor 1900-01-01). Offence: entering armed a voting or counting assembly without being duly enabled public force under art. 124. -/
def offence2 (enteredArmed dulyEnabledPublicForce : Bool) : Bool := enteredArmed && !dulyEnabledPublicForce

/-- Source: LO 1/2001 [anexo] art. 196 n.º 2 (vigor 1900-01-01). Frame read literally: prison up to 1 year or a fine of exactly 120 days. -/
def frame2 : Frame := ⟨some ⟨0, 12⟩, some ⟨120, 120⟩⟩

/-- The "até" reading of n.º 2 (fine up to 120 days), for comparison. -/
def frame2Ate : Frame := upTo 12 120

/-- The literal reading and the "até" reading differ exactly on fines below 120 days. -/
theorem art196n2_literal_vs_ate (d : Nat) :
    (frame2Ate.admits (.fine d) = true ∧ frame2.admits (.fine d) = false) ↔ d < 120 := by
  simp [Frame.admits, frame2, frame2Ate, upTo]; omega

/-- The two readings agree on prison. -/
theorem art196n2_prison_same (m : Nat) : frame2.admits (.prison m) = frame2Ate.admits (.prison m) := by
  simp [Frame.admits, frame2, frame2Ate, upTo]

/-- Aggravated, the maximum of n.º 1 becomes 80 months. -/
theorem art196n1_aggravated_max : (aggravate frame1).prison = some ⟨0, 80⟩ := by decide

end Art196

/-! ## Art. 197 -/
namespace Art197

/-- Source: LO 1/2001 [anexo] art. 197 (vigor 1900-01-01). Offence: during voting or counting entering the assembly without the right to, and refusing to leave after being ordered to by the president. -/
def offence (duringOperations enteredWithoutRight orderedByPresident refusedToLeave : Bool) : Bool :=
  duringOperations && enteredWithoutRight && orderedByPresident && refusedToLeave

/-- Source: LO 1/2001 [anexo] art. 197 (vigor 1900-01-01). Frame: prison up to 1 year or fine up to 120 days. -/
def frame : Frame := upTo 12 120

end Art197

/-! ## Art. 198 -/
namespace Art198

/-- Source: LO 1/2001 [anexo] art. 198 (vigor 1900-01-01). Offence: a security-force commander unjustifiably fails the duties of art. 124. -/
def offence (isCommander failedArt124Duties unjustified : Bool) : Bool := isCommander && failedArt124Duties && unjustified

/-- Source: LO 1/2001 [anexo] art. 198 (vigor 1900-01-01). Frame: prison up to 1 year or fine up to 120 days. -/
def frame : Frame := upTo 12 120

end Art198

/-! ## Art. 199 -/
namespace Art199

/-- Source: LO 1/2001 [anexo] art. 199 (vigor 1900-01-01). Offence: wilfully (dolosamente) altering, hiding, replacing, destroying or suppressing a ballot, a minute of a voting or counting assembly or any document of the election operations. -/
def offence (wilful tampers : Bool) : Bool := wilful && tampers

/-- Source: LO 1/2001 [anexo] art. 199 (vigor 1900-01-01). Frame: prison up to 2 years or fine up to 240 days. -/
def frame : Frame := upTo 24 240

end Art199

/-! ## Art. 200 -/
namespace Art200

/-- Source: LO 1/2001 [anexo] art. 200 (vigor 1900-01-01). Offence: a postal employee diverts, retains or does not deliver to the junta de freguesia an early vote. -/
def offence (isPostalEmployee divertsRetainsOrNotDelivers : Bool) : Bool := isPostalEmployee && divertsRetainsOrNotDelivers

/-- Source: LO 1/2001 [anexo] art. 200 (vigor 1900-01-01). Frame: prison up to 2 years or fine up to 240 days. -/
def frame : Frame := upTo 24 240

end Art200

/-! ## Art. 201 -/
namespace Art201

/-- Source: LO 1/2001 [anexo] art. 201 (vigor 1900-01-01). Offence: a physician falsely certifies illness or physical disability. -/
def offence (isPhysician certifiesFalsely : Bool) : Bool := isPhysician && certifiesFalsely

/-- Source: LO 1/2001 [anexo] art. 201 (vigor 1900-01-01). Frame: prison up to 2 years or fine up to 240 days. -/
def frame : Frame := upTo 24 240

end Art201

/-! ## Art. 202 -/
namespace Art202

/-- Aggravation never lowers a limit. -/
theorem aggravate_ge (lo hi : Nat) :
    lo ≤ lo + lo / 3 ∧ hi ≤ hi + hi / 3 := by omega

/-- Every crime frame of this section: prison maximum after aggravation (months). -/
theorem aggravated_maxima :
    (aggravate Art193.frame1).prison = some ⟨0, 16⟩ ∧ (aggravate Art194.frame).prison = some ⟨0, 32⟩ ∧
    (aggravate Art196.frame1).prison = some ⟨0, 80⟩ := by decide

/-- Aggravating the "até 100 dias" fine of art. 195 gives 133 days: the third is rounded down (no rule in the text). -/
theorem art195_aggravated_fine : (aggravate Art195.frame).fine = some ⟨0, 133⟩ := by decide

/-- Aggravation can make a sentence admissible that was not before (strictly widens the maximum for art. 197). -/
theorem aggravation_widens : Art197.frame.admits (.prison 16) = false ∧ (aggravate Art197.frame).admits (.prison 16) = true := by decide

end Art202

/-! ## Art. 203 -/
namespace Art203

/-- Organs competent to apply a coima. -/
inductive Organ
  | cne            -- Comissão Nacional de Eleições (appeal: criminal section of the STJ)
  | presidenteCamara -- presidente da câmara municipal where the offence was committed (appeal: competent court)
  | juizComarca    -- juiz da comarca, process instructed by the Ministério Público (appeal: criminal section of the STJ)
  deriving DecidableEq, Repr

/-- Who committed the contra-ordenação. -/
structure Offender where
  partyCoalitionOrCitizenGroup : Bool
  mediaAdvertisingPollingOrVenueOwnerCompany : Bool
  localElectedInOffice : Bool
  deriving DecidableEq, Repr

/-- Source: LO 1/2001 [anexo] art. 203 n.º 1 (vigor 1900-01-01). The CNE applies coimas on parties, coalitions, citizen groups, and media, advertising, polling or show-room-owning companies. -/
def isCaseN1 (o : Offender) : Bool := o.partyCoalitionOrCitizenGroup || o.mediaAdvertisingPollingOrVenueOwnerCompany

/-- Source: LO 1/2001 [anexo] art. 203 n.º 3 (vigor 1900-01-01). The judge of the comarca applies coimas on local elected officials acting in their functions. -/
def isCaseN3 (o : Offender) : Bool := o.localElectedInOffice

/-- Source: LO 1/2001 [anexo] art. 203 n.º 2 (vigor 1900-01-01). The president of the câmara municipal applies the coima in all other cases (residual). -/
def isCaseN2 (o : Offender) : Bool := !isCaseN1 o && !isCaseN3 o

/-- Source: LO 1/2001 [anexo] art. 203 n.º 1 (vigor 1900-01-01). Organs competent under n.º 1 to 3 for the offender (a list: the text does not say which prevails if two cases apply). -/
def competentOrgans (o : Offender) : List Organ :=
  (if isCaseN1 o then [Organ.cne] else []) ++ (if isCaseN2 o then [Organ.presidenteCamara] else []) ++
    (if isCaseN3 o then [Organ.juizComarca] else [])

/-- Some organ is always competent. -/
theorem competent_nonempty (o : Offender) : competentOrgans o ≠ [] := by
  rcases o with ⟨a, b, c⟩
  cases a <;> cases b <;> cases c <;> decide

/-- The president of the câmara is competent only when neither n.º 1 nor n.º 3 applies. -/
theorem presidente_only_residual (o : Offender) :
    Organ.presidenteCamara ∈ competentOrgans o ↔ (isCaseN1 o = false ∧ isCaseN3 o = false) := by
  rcases o with ⟨a, b, c⟩
  cases a <;> cases b <;> cases c <;> decide

/-- Two organs are competent exactly when a local elected official is also a party, coalition, group or company (n.º 1 and n.º 3 overlap, unresolved by the text). -/
theorem overlap_n1_n3 (o : Offender) :
    (competentOrgans o).length = 2 ↔ (isCaseN1 o = true ∧ isCaseN3 o = true) := by
  rcases o with ⟨a, b, c⟩
  cases a <;> cases b <;> cases c <;> decide

end Art203

/-! ## Coimas (contra-ordenações), in escudos -/

/-- A coima frame in escudos (`$00`), bounds inclusive. -/
structure Coima where
  lo : Nat
  hi : Nat
  deriving DecidableEq, Repr

/-- Whether an amount is a lawful coima in the frame. -/
def Coima.admits (c : Coima) (x : Nat) : Bool := decide (c.lo ≤ x) && decide (x ≤ c.hi)

/-! ## Art. 204 -/
namespace Art204

/-- Source: LO 1/2001 [anexo] art. 204 n.º 1 (vigor 1900-01-01). Coima 200000$00 to 1000000$00 for proposing entities that put forward two or more mutually competing lists for the same local body. -/
def coima1 : Coima := ⟨200000, 1000000⟩

/-- Source: LO 1/2001 [anexo] art. 204 n.º 2 (vigor 1900-01-01). Coima 200000$00 to 1000000$00 for parties that run their own candidacy against a candidacy of a coalition they belong to. -/
def coima2 : Coima := ⟨200000, 1000000⟩

/-- Source: LO 1/2001 [anexo] art. 204 n.º 3 (vigor 1900-01-01). Coima 20000$00 to 200000$00 for citizens who propose mutually competing lists for the same local body. -/
def coima3 : Coima := ⟨20000, 200000⟩

/-- Source: LO 1/2001 [anexo] art. 204 n.º 4 (vigor 1900-01-01). Coima 100000$00 to 500000$00 for accepting to be proposed in two or more lists in breach of art. 16 n.º 7. -/
def coima4 : Coima := ⟨100000, 500000⟩

/-- Source: LO 1/2001 [anexo] art. 204 n.º 1 (vigor 1900-01-01). Coima frame by kind of proponent (1 entity, 2 party against own coalition, 3 citizens, 4 candidate accepting several lists). -/
def coima : Fin 4 → Coima
  | 0 => coima1
  | 1 => coima2
  | 2 => coima3
  | 3 => coima4

/-- The citizens' maximum (n.º 3) equals the minimum for entities (n.º 1): the frames meet at 200000$00. -/
theorem citizens_below_entities : coima3.hi = coima1.lo := by decide

end Art204

/-! ## Art. 205 -/
namespace Art205

/-- Source: LO 1/2001 [anexo] art. 205 n.º 1 (vigor 1900-01-01). Coima 200000$00 to 500000$00 for failing the deadline for sending or delivering elements needed for the voting operations. -/
def coima1 : Coima := ⟨200000, 500000⟩

/-- Source: LO 1/2001 [anexo] art. 205 n.º 2 (vigor 1900-01-01). Coima 500000$00 to 1000000$00 when the non-compliance disturbs the normal course of the electoral process. -/
def coima2 : Coima := ⟨500000, 1000000⟩

/-- Source: LO 1/2001 [anexo] art. 205 n.º 1 (vigor 1900-01-01). Coima frame for the person charged with sending or delivering, given non-compliance in time and whether it disturbs the electoral process. -/
def coima (nonCompliant disturbs : Bool) : Option Coima :=
  if !nonCompliant then none else if disturbs then some coima2 else some coima1

/-- The frames of n.º 1 and n.º 2 share exactly the value 500000$00, so an amount of 500000$00 is lawful in both; the text does not say which applies at the border without a finding on disturbance (it is the disturbance fact that decides). -/
theorem frames_touch (x : Nat) : (coima1.admits x = true ∧ coima2.admits x = true) ↔ x = 500000 := by
  simp [Coima.admits, coima1, coima2]; omega

/-- Disturbing non-compliance never has a lower maximum or minimum than plain non-compliance. -/
theorem disturbance_not_milder : coima1.lo ≤ coima2.lo ∧ coima1.hi ≤ coima2.hi := by decide

end Art205

/-! ## Arts. 206 to 208 -/
namespace Art206

/-- Source: LO 1/2001 [anexo] art. 206 (vigor 1900-01-01). Coima 100000$00 to 500000$00 for carrying out campaign acts without identifying the candidacy. -/
def coima : Coima := ⟨100000, 500000⟩

/-- Source: LO 1/2001 [anexo] art. 206 (vigor 1900-01-01). Offence: campaign acts without identifying the candidacy. -/
def offence (campaignAct identifiesCandidacy : Bool) : Bool := campaignAct && !identifiesCandidacy

end Art206

namespace Art207

/-- Source: LO 1/2001 [anexo] art. 207 (vigor 1900-01-01). Coima 100000$00 to 500000$00 for promoting meetings, rallies, demonstrations or parades in breach of this law. -/
def coima : Coima := ⟨100000, 500000⟩

/-- Source: LO 1/2001 [anexo] art. 207 (vigor 1900-01-01). Offence: promoting a meeting, rally, demonstration or parade in contravention of this law. -/
def offence (promotes contravenesLaw : Bool) : Bool := promotes && contravenesLaw

end Art207

namespace Art208

/-- Source: LO 1/2001 [anexo] art. 208 (vigor 1900-01-01). Coima 10000$00 to 100000$00 for sound or graphic propaganda in breach of this law. -/
def coima : Coima := ⟨10000, 100000⟩

/-- Source: LO 1/2001 [anexo] art. 208 (vigor 1900-01-01). Offence: sound or graphic propaganda in breach of this law. -/
def offence (soundOrGraphicPropaganda contravenesLaw : Bool) : Bool := soundOrGraphicPropaganda && contravenesLaw

end Art208

/-! ## Arts. 210 and 211 -/
namespace Art210

/-- Source: LO 1/2001 [anexo] art. 210 (vigor 1900-01-01). Coima 500000$00 to 3000000$00 for each infraction of the duties of art. 57 and art. 60 n.º 4. -/
def coima : Coima := ⟨500000, 3000000⟩

/-- Source: LO 1/2001 [anexo] art. 210 (vigor 1900-01-01). Total minimum and maximum for `n` separate infractions (each infraction is punished separately: "cada infracção"). -/
def total (n : Nat) : Coima := ⟨n * coima.lo, n * coima.hi⟩

/-- Source: LO 1/2001 [anexo] art. 210 (vigor 1900-01-01). Contra-ordenação: failing the duties of art. 57 or art. 60 n.º 4. -/
def offence (failsArt57 failsArt60n4 : Bool) : Bool := failsArt57 || failsArt60n4

/-- The total for `n` infractions grows with `n`. -/
theorem total_mono {m n : Nat} (h : m ≤ n) : (total m).lo ≤ (total n).lo ∧ (total m).hi ≤ (total n).hi := by
  simp only [total, coima]
  exact ⟨Nat.mul_le_mul_right _ h, Nat.mul_le_mul_right _ h⟩

end Art210

namespace Art211

/-- Source: LO 1/2001 [anexo] art. 211 (vigor 1900-01-01). Coima 200000$00 to 500000$00 for a radio channel that does not record, or does not keep the record of, the broadcast of the right of antenna. -/
def coima : Coima := ⟨200000, 500000⟩

/-- Source: LO 1/2001 [anexo] art. 211 (vigor 1900-01-01). Offence: a radio channel fails to record or to archive the broadcast record of the right of antenna. -/
def offence (isRadioChannel recorded archived : Bool) : Bool := isRadioChannel && (!recorded || !archived)

end Art211

/-! ## Arts. 213 and 214 -/
namespace Art213

/-- Source: LO 1/2001 [anexo] art. 213 (vigor 1900-01-01). Coima 200000$00 to 500000$00 for the owner or operator of show rooms who does not comply with the duties of arts. 64 and 65. -/
def coima : Coima := ⟨200000, 500000⟩

/-- Source: LO 1/2001 [anexo] art. 213 (vigor 1900-01-01). Offence: owner or operator of a show room fails the duties of art. 64 or 65. -/
def offence (ownerOrOperator failsArt64 failsArt65 : Bool) : Bool := ownerOrOperator && (failsArt64 || failsArt65)

end Art213

namespace Art214

/-- Source: LO 1/2001 [anexo] art. 214 (vigor 1900-01-01). Coima 200000$00 to 500000$00 for whoever cedes, and whoever benefits from the cession of, rights to use specific campaign means. -/
def coima : Coima := ⟨200000, 500000⟩

/-- Source: LO 1/2001 [anexo] art. 214 (vigor 1900-01-01). Offence (each side separately): ceding or benefiting from the cession of rights to use specific campaign means. -/
def offence (cedes benefits : Bool) : Bool := cedes || benefits

end Art214

/-! ## Art. 215 -/
namespace Art215

/-- Source: LO 1/2001 [anexo] art. 215 (vigor 1900-01-01). Coima 20000$00 to 100000$00 for the member of a voting-assembly mesa who did not take office with a justifying cause and did not invoke it. -/
def coima : Coima := ⟨20000, 100000⟩

/-- Source: LO 1/2001 [anexo] art. 215 (vigor 1900-01-01). Whether the impediment was invoked in time: if the cause was known by 3 days before the election, the invocation must be on or before that day; otherwise "logo após" the occurrence or knowledge (input judgment `promptly`), and not before the knowledge. -/
def invokedInTime (election known : Date) (invoked : Option Date) (promptly : Bool) : Bool :=
  match invoked with
  | none => false
  | some d =>
    if known.toDays + 3 ≤ election.toDays then decide (d.toDays + 3 ≤ election.toDays)
    else promptly && decide (known.toDays ≤ d.toDays)

/-- Source: LO 1/2001 [anexo] art. 215 (vigor 1900-01-01). Contra-ordenação: not taking office as a member of the mesa, having a justifying cause, and wilfully or negligently not invoking it in time though able to. -/
def offence (tookOffice hadJustifyingCause couldInvoke dolusOrNegligence : Bool)
    (election known : Date) (invoked : Option Date) (promptly : Bool) : Bool :=
  !tookOffice && hadJustifyingCause && couldInvoke && dolusOrNegligence && !invokedInTime election known invoked promptly

/-- Invoking exactly 3 days before the election is in time; 2 days before is not when the cause was known earlier. -/
theorem three_day_boundary :
    invokedInTime ⟨2025, 10, 12⟩ ⟨2025, 9, 1⟩ (some ⟨2025, 10, 9⟩) false = true ∧
    invokedInTime ⟨2025, 10, 12⟩ ⟨2025, 9, 1⟩ (some ⟨2025, 10, 10⟩) true = false := by decide

/-- Never invoking is never in time, so the offence reduces to its other conditions. -/
theorem never_invoked (election known : Date) (p : Bool) : invokedInTime election known none p = false := rfl

/-- Taking office (or lacking a justifying cause) excludes the offence. -/
theorem no_offence_if_took_office (a b c : Bool) (e k : Date) (i : Option Date) (p : Bool) :
    offence true a b c e k i p = false := by simp [offence]

end Art215

/-! ## Arts. 216 to 218 -/
namespace Art216

/-- Source: LO 1/2001 [anexo] art. 216 (vigor 1900-01-01). Coima 10000$00 to 200000$00 for a junta de freguesia member and the head of a health centre or equivalent who does not open their services on election day. -/
def coima : Coima := ⟨10000, 200000⟩

/-- Source: LO 1/2001 [anexo] art. 216 (vigor 1900-01-01). Offence: a junta member or health-centre head does not open the services on election day. -/
def offence (isJuntaMemberOrHealthHead opensOnElectionDay : Bool) : Bool := isJuntaMemberOrHealthHead && !opensOnElectionDay

end Art216

namespace Art217

/-- Source: LO 1/2001 [anexo] art. 217 (vigor 1900-01-01). Coima 10000$00 to 50000$00 for a mesa member who does not show up at the place by one hour before the time set for the start of operations. -/
def coima : Coima := ⟨10000, 50000⟩

/-- Source: LO 1/2001 [anexo] art. 217 (vigor 1900-01-01). Offence: arrival (minutes since midnight, `none` if never) later than one hour before the start time `start` (minutes since midnight); exactly one hour before is in time. -/
def offence (start : Nat) (arrival : Option Nat) : Bool :=
  match arrival with
  | none => true
  | some a => decide (start < a + 60)

/-- Arriving exactly 60 minutes before is in time, 59 minutes before is an offence. -/
theorem boundary (start : Nat) (h : 60 ≤ start) :
    offence start (some (start - 60)) = false ∧ offence start (some (start - 59)) = true := by
  simp [offence]; omega

end Art217

namespace Art218

/-- Source: LO 1/2001 [anexo] art. 218 (vigor 1900-01-01). Coima 10000$00 to 50000$00 for a member of a voting or counting mesa who fails, by negligence, formalities required by this law. -/
def coima : Coima := ⟨10000, 50000⟩

/-- Source: LO 1/2001 [anexo] art. 218 (vigor 1900-01-01). Offence: a mesa member fails (by negligence) legally prescribed formalities. -/
def offence (isMesaMember failsFormality negligence : Bool) : Bool := isMesaMember && failsFormality && negligence

end Art218

/-- Every coima frame in this batch is well formed (minimum at most maximum). -/
theorem coimas_wellformed :
    ∀ c ∈ [Art204.coima1, Art204.coima2, Art204.coima3, Art204.coima4, Art205.coima1, Art205.coima2, Art206.coima,
      Art207.coima, Art208.coima, Art210.coima, Art211.coima, Art213.coima, Art214.coima, Art215.coima, Art216.coima,
      Art217.coima, Art218.coima], c.lo ≤ c.hi := by decide

end Law.Acts.LO_1_2001.P035
