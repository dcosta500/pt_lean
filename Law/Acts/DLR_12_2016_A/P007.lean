import Law.Common
import Law.Coimas.Frames

/-!
# DLR 12/2016/A — Azores ban on killing companion and stray animals, batch 007

## Articles formalized ([corpo])
4 (lawful abate compulsivo / eutanásia, formalities, 24-month retention), 6 (collection: municipal competence,
mandatory treatment, 15-day presumption of abandonment, cession, fortnightly adoption list, marks),
6-C (commercial breeders' registration within 90 days), 7 (record sheet contents, unique id, ≥ 24 months),
8 (annual municipal programme and its six elements, campaign cadence, 2023–2024 regional campaign, balance by
end of 2024), 9 (sterilisation: under-6-month exception, 8-month deadline, repeat capture, 15 days, 4-day
return), 11 (coima frames), 13 (40 % / 60 % split of coimas), 16 (entry into force, deferred application).

## Data read from the DB in this session (outside the batch text)
* DL 433/1982 art. 17 (RGCO default maxima) — imported from `Law.Coimas.Frames` (`rgcoMaxNat`, `rgcoMaxLeg`).
* DB metadata (`frags.amended_by`): art. 6-C was added by art. 3.º of DLR 13/2023/A (DR 2023-04-14, in force
  2023-05-15); art. 16 was amended by art. 2.º of DLR 6/2021/A (DR 2021-03-29). Publication date of DLR 12/2016/A:
  2016-07-08 (DB act title). DB note on art. 8: its n.º 6 enters into force with the next Regional Budget.

## Modelling choices
* Coimas in integer cents (`Nat`, as in `Law.Coimas.Frames`). Judgment facts (urgency, "risco elevado",
  "condições adequadas", "doença incurável") are `Bool` inputs.
* "não sejam reclamados … no prazo de 15 dias": the presumption arises once more than 15 days have elapsed since
  collection. "até o animal atingir os oito meses": breach once the animal is 8 months old unsterilised.
* "atualização quinzenal" read as at most 15 days between updates; "campanhas semestrais ou anuais, ininterruptas"
  read as at most 12 months between campaigns.
* Art. 13: the municipality's 60 % is floored to the cent and the region keeps the remainder (text silent).
* Art. 11 n.º 1 "abate … fora dos casos previstos no artigo 4.º": a killing is covered when it fits any case of
  art. 4 (n.º 1 abate or n.º 2 eutanásia) with the formalities of n.º 3.

## Findings
* `art6C_literal_deadline_before_article` / `art6C_readings_differ`: depends on the reading. Art.
  6-C (added in 2023) gives breeders 90 days «a contar da data da publicação do presente diploma».
  The act does not say which publication that is. DLR 13/2023/A, which added the article, is not in
  the DB, so its transitional rules were not read.
  - "Presente diploma" is DLR 12/2016/A (published 2016-07-08), where the article now stands: the
    deadline (2016-10-06) expired more than six years before the article came into force, and every
    unregistered commercial breeder was in breach (coima of at least 3 000 € under art. 11 n.º 2 d))
    from 2023-05-15, with no grace period.
  - "Presente diploma" is the amending act (published 2023-04-14): the deadline is 2023-07-13, after
    the entry into force. No defect.

## Notes (not findings)
* Art. 11: for natural persons the n.º 2 frame (record-keeping, treatment, programme, registration: 3 000–4 740 €)
  lies strictly above the n.º 1 frame for the gravest offence, unlawful killing (2 000–3 740 €)
  (`singular_lesser_offences_punished_harder`); for legal persons n.º 2's maximum is lower. A policy oddity.
  N.º 1 maxima are just below the RGCO defaults; n.º 2's natural-person maximum exceeds the RGCO default
  (`art11_vs_rgco`), which art. 17 allows ("se o contrário não resultar de lei").
* Art. 11 n.º 2 c) punishes "a violação do disposto no artigo 8.º", whose only addressees are the municipalities and
  the Regional Government.
* Art. 4 n.º 3 calls n.º 1 b) "eutanásia compulsiva" although n.º 1 speaks of "abate compulsivo"; the reference
  still points to the right alínea. N.º 3 imposes the vet / written-opinion formalities on n.º 1 b) but not on
  n.º 1 c), which has a parallel disease ground (`abateC_without_vet_lawful`).
* Art. 9 n.º 8 (under-6-month animals may be adopted before sterilisation) is a special exception to the
  unconditional wording of art. 6 n.ºs 3 and 6 (`under6_exception_to_art6`); cession under art. 6 n.º 9 still
  requires sterilisation.
* Art. 16 n.º 2 is the text of DLR 6/2021/A merged into art. 16 ("presente decreto legislativo regional"). Read as
  DLR 12/2016/A it would date the application of arts. 3, 4 and 11 n.º 1 before the act's own entry into force
  (`art16_literal_n2_before_entry`); read as DLR 6/2021/A it is 2021-05-29. Both dates are past.
* Art. 8 n.ºs 6–7 are tied to 2023–2024 (spent); the rest of art. 8 is permanent, so the article is formalized.

## Left out
* Art. 6 n.ºs 2, 5, 7, 8 and art. 7 n.º 4 beyond the mark rule (descriptive / database integration).
-/

namespace Law.Acts.DLR_12_2016_A.P007

open Law

/-! ## Art. 4 — exceptions to the ban on killing -/

/-- Facts of a proposed abate compulsivo (art. 4 n.º 1). -/
structure AbateCase where
  urgentSafety : Bool          -- "medidas urgentes de segurança de pessoas e bens, bem como de outros animais"
  captureImpossible : Bool     -- "esteja impossibilitada a recolha ou captura"
  byPolice : Bool              -- "realizado por entidades policiais"
  declaredZoonosis : Bool      -- zoonose declared by the regional veterinary directorate
  noTherapy : Bool             -- no applicable therapy to attenuate symptoms and contagion
  nonRemissiveInfectious : Bool
  highRiskAfterIsolation : Bool
  deriving Repr

/-- Formalities of art. 4 n.º 3. -/
structure Formalities where
  byVet : Bool
  writtenReasonedOpinion : Bool
  examsApplicable : Bool
  examsAttached : Bool
  deriving Repr

/-- Source: DLR 12/2016/A [corpo] art. 4 n.º 3 (vigor 2023-05-15). Vet, written reasoned opinion, exams when applicable. -/
def formalitiesMet (f : Formalities) : Bool :=
  f.byVet && f.writtenReasonedOpinion && (!f.examsApplicable || f.examsAttached)

/-- Source: DLR 12/2016/A [corpo] art. 4 n.º 1 (vigor 2023-05-15). Grounds a), b) (with n.º 3 formalities), c). -/
def abateLawful (c : AbateCase) (f : Formalities) : Bool :=
  (c.urgentSafety && c.captureImpossible && c.byPolice) ||
  (c.declaredZoonosis && c.noTherapy && formalitiesMet f) ||
  (c.nonRemissiveInfectious && c.highRiskAfterIsolation)

/-- Facts of a proposed eutanásia (art. 4 n.º 2). -/
structure EuthCase where
  atCentre : Bool              -- CRO or veterinary care centre
  incurableInfectious : Bool
  endangersWelfare : Bool      -- of the animal itself or of other animals
  incurableSuffering : Bool    -- suffering and evident loss of quality of life
  acuteIrreversibleMotorLoss : Bool
  finalCourtOrder : Bool       -- "sentença judicial transitada em julgado"
  deriving Repr

/-- Source: DLR 12/2016/A [corpo] art. 4 n.º 2 (vigor 2023-05-15). Place, vet, one of a)–d), and n.º 3 formalities. -/
def euthLawful (e : EuthCase) (f : Formalities) : Bool :=
  e.atCentre && formalitiesMet f &&
  ((e.incurableInfectious && e.endangersWelfare) || e.incurableSuffering ||
    e.acuteIrreversibleMotorLoss || e.finalCourtOrder)

/-- Source: DLR 12/2016/A [corpo] art. 4 n.º 3 (vigor 2023-05-15). Opinion and exams kept for 24 months after the act. -/
def art4RecordsMustBeKept (monthsSinceAct : Nat) : Bool := monthsSinceAct < 24

/-- Ground a) requires police: the same emergency handled by anyone else is not covered. -/
theorem abateA_needs_police (c : AbateCase) (f : Formalities)
    (hp : c.byPolice = false) (hz : c.declaredZoonosis = false) (hn : c.nonRemissiveInfectious = false) :
    abateLawful c f = false := by
  simp [abateLawful, hp, hz, hn]

/-- Ground c) is lawful with no vet and no written opinion (n.º 3 covers only n.º 1 b)). -/
theorem abateC_without_vet_lawful :
    ∃ c f, abateLawful c f = true ∧ f.byVet = false ∧ f.writtenReasonedOpinion = false :=
  ⟨⟨false, false, false, false, false, true, true⟩, ⟨false, false, false, false⟩, rfl, rfl, rfl⟩

/-! ## Art. 6 — collection of animals -/

/-- Source: DLR 12/2016/A [corpo] art. 6 n.º 1 (vigor 2023-05-15). Municipal duty to collect arises on public-health or safety grounds. -/
def municipalCollectionDuty (publicHealthOrSafety : Bool) : Bool := publicHealthOrSafety

/-- Treatment received by a collected animal. -/
structure Treatment where
  electronicId : Bool
  registered : Bool
  sterilized : Bool
  vaccinated : Bool
  dewormed : Bool
  deriving Repr

/-- All five treatments of art. 6 n.º 3. -/
def treatmentDone (t : Treatment) : Bool :=
  t.electronicId && t.registered && t.sterilized && t.vaccinated && t.dewormed

/-- Source: DLR 12/2016/A [corpo] art. 6 n.º 3 (vigor 2023-05-15). All collected animals treated, save art. 4 cases. -/
def art6n3Compliant (art4Case : Bool) (t : Treatment) : Bool := art4Case || treatmentDone t

/-- Source: DLR 12/2016/A [corpo] art. 6 n.º 6 (vigor 2023-05-15). Unclaimed > 15 days after collection: presumed abandoned. -/
def presumedAbandoned (daysSinceCollection : Nat) (claimed : Bool) : Bool :=
  !claimed && 15 < daysSinceCollection

/-- Source: DLR 12/2016/A [corpo] art. 6 n.º 6 (vigor 2023-05-15). No indemnity to a keeper who appears after the 15 days. -/
def keeperIndemnity (dayKeeperAppears : Nat) : Bool := dayKeeperAppears ≤ 15

/-- Source: DLR 12/2016/A [corpo] art. 6 n.º 4 (vigor 2023-05-15). Cats may be returned once n.º 3 is complied with. -/
def catMayBeReturned (isCat : Bool) (t : Treatment) : Bool := isCat && treatmentDone t

/-- Source: DLR 12/2016/A [corpo] art. 6 n.º 9 (vigor 2023-05-15). Cession after the n.º 6 period, n.º 3 done, vet opinion, adequate conditions. -/
def mayBeCeded (daysSinceCollection : Nat) (claimed : Bool) (t : Treatment)
    (municipalVetOpinion adequateConditions : Bool) : Bool :=
  presumedAbandoned daysSinceCollection claimed && treatmentDone t && municipalVetOpinion && adequateConditions

/-- Source: DLR 12/2016/A [corpo] art. 6 n.º 10 (vigor 2023-05-15). Fortnightly update of the public adoption list. -/
def adoptionListUpToDate (daysSinceLastUpdate : Nat) : Bool := daysSinceLastUpdate ≤ 15

inductive Species | cat | dog | other
  deriving DecidableEq, Repr

inductive Mark | leftEarTip | specialCollar
  deriving DecidableEq, Repr

/-- Source: DLR 12/2016/A [corpo] art. 6 n.º 2 (vigor 2023-05-15). Mark on returned strays: felids ear-tip, canids collar (also art. 9 n.º 2). -/
def sterilizedMark : Species → Option Mark
  | .cat => some .leftEarTip
  | .dog => some .specialCollar
  | .other => none

/-! ## Art. 6-C — breeders' registration -/

/-- Publication of DLR 12/2016/A (DB act title, DR n.º 130/2016 of 2016-07-08). -/
def pubOriginal : Date := ⟨2016, 7, 8⟩
/-- Publication of DLR 13/2023/A, which added art. 6-C (DB `amended_by` of art. 6-C). -/
def pubAmend2023 : Date := ⟨2023, 4, 14⟩
/-- Art. 6-C in force (DB vigor of art. 6-C). -/
def art6CInForce : Date := ⟨2023, 5, 15⟩

/-- Source: DLR 12/2016/A [corpo] art. 6-C (vigor 2023-05-15). Registration deadline: 90 days after publication of "o presente diploma". -/
def art6CDeadline (presenteDiplomaPub : Date) : Date := presenteDiplomaPub.addDays 90

/-- Source: DLR 12/2016/A [corpo] art. 6-C (vigor 2023-05-15). Unregistered commercial breeder in breach on `today` (art. 6-C in force and deadline passed). -/
def breederInBreach (presenteDiplomaPub today : Date) (commercialBreeder registered : Bool) : Bool :=
  commercialBreeder && !registered && decide (art6CInForce ≤ today) &&
  decide (art6CDeadline presenteDiplomaPub < today)

/-- Finding that depends on the reading: if "presente diploma" is DLR 12/2016/A, the 90-day deadline
ended on 2016-10-06, before art. 6-C existed. If it is the amending act, there is no defect
(`art6C_readings_differ`). -/
theorem art6C_literal_deadline_before_article :
    art6CDeadline pubOriginal = ⟨2016, 10, 6⟩ ∧ art6CDeadline pubOriginal < art6CInForce := by
  decide +kernel

/-- The two readings of art. 6-C: on the very day it enters into force, an unregistered breeder is
already in breach if "presente diploma" is DLR 12/2016/A, but not if it is the amending act
(deadline 2023-07-13). -/
theorem art6C_readings_differ :
    breederInBreach pubOriginal art6CInForce true false = true ∧
    breederInBreach pubAmend2023 art6CInForce true false = false ∧
    art6CDeadline pubAmend2023 = ⟨2023, 7, 13⟩ := by
  decide +kernel

/-! ## Art. 7 — record of collected animals -/

/-- The record sheet of art. 7 n.º 2 (presence of each element). -/
structure Ficha where
  photo : Bool
  entryDate : Bool
  idNumber : Bool
  species : Bool
  breed : Bool
  sex : Bool
  colour : Bool
  approxAge : Bool
  origin : Bool
  currentLocation : Bool
  adopted : Bool
  adopterDetails : Bool       -- k) full identification, residence, contacts
  diedOtherCause : Bool
  vetDeathReport : Bool       -- l)
  killed : Bool
  killingOpinionAndExams : Bool -- m)
  deriving Repr

/-- Source: DLR 12/2016/A [corpo] art. 7 n.º 2 (vigor 2023-05-15). Elements a)–j) always; k)–m) when the event occurred. -/
def fichaComplete (f : Ficha) : Bool :=
  f.photo && f.entryDate && f.idNumber && f.species && f.breed && f.sex && f.colour && f.approxAge &&
  f.origin && f.currentLocation &&
  (!f.adopted || f.adopterDetails) && (!f.diedOtherCause || f.vetDeathReport) &&
  (!f.killed || f.killingOpinionAndExams)

/-- Source: DLR 12/2016/A [corpo] art. 7 n.º 1 (vigor 2023-05-15). Each collected animal has a unique identification number. -/
def idsUnique (ids : List Nat) : Prop := ids.Nodup

/-- Source: DLR 12/2016/A [corpo] art. 7 n.º 3 (vigor 2023-05-15). Ficha kept for at least 24 months. -/
def fichaMayBeDestroyed (monthsSinceCreation : Nat) : Bool := 24 ≤ monthsSinceCreation

/-! ## Art. 8 — sterilisation programme -/

/-- The annual municipal programme (art. 8 n.º 2). -/
structure Programme where
  objectives : Bool
  sterilizationsPlanned : Option Nat
  means : Bool
  welfareAwareness : Bool
  adoptionAwareness : Bool
  volunteerProject : Bool
  deriving Repr

/-- Source: DLR 12/2016/A [corpo] art. 8 n.º 2 (vigor 2023-05-15). The programme contains the six elements a)–f). -/
def programmeComplete (p : Programme) : Bool :=
  p.objectives && p.sterilizationsPlanned.isSome && p.means && p.welfareAwareness &&
  p.adoptionAwareness && p.volunteerProject

/-- Source: DLR 12/2016/A [corpo] art. 8 n.º 1 (vigor 2023-05-15). Every municipality, with or without a CRO, needs a programme for each year. -/
def programmeDutyMet (_hasCRO : Bool) (programmeForYear : Option Programme) : Bool :=
  match programmeForYear with
  | some p => programmeComplete p
  | none => false

/-- Source: DLR 12/2016/A [corpo] art. 8 n.º 5 (vigor 2023-05-15). Free sterilisation campaigns, semiannual or annual: gap ≤ 12 months. -/
def campaignCadenceOk (monthsBetweenCampaigns : Nat) : Bool := monthsBetweenCampaigns ≤ 12

/-- Source: DLR 12/2016/A [corpo] art. 8 n.º 6 (vigor 2023-05-15). Regional free campaign runs in 2023 and 2024. -/
def regionalCampaignYear (y : Nat) : Bool := y == 2023 || y == 2024

/-- Source: DLR 12/2016/A [corpo] art. 8 n.º 7 (vigor 2023-05-15). Balance of the regional campaign due by end of 2024. -/
def balanceDeadline : Date := ⟨2024, 12, 31⟩

/-- Programme lacking any element fails the duty, CRO or not. -/
theorem no_cro_no_exemption (p : Programme) (h : p.volunteerProject = false) (cro : Bool) :
    programmeDutyMet cro (some p) = false := by
  simp [programmeDutyMet, programmeComplete, h]

/-! ## Art. 9 — sterilisation practice -/

/-- Source: DLR 12/2016/A [corpo] art. 9 n.º 8 (vigor 2023-05-15). Animals under six months may go to adoption before sterilisation. -/
def mayAdoptUnsterilized (ageMonths : Nat) : Bool := ageMonths < 6

/-- Source: DLR 12/2016/A [corpo] art. 9 n.º 8–9 (vigor 2023-05-15). Adopter in breach once the animal is 8 months old unsterilised (CRO may recall it). -/
def adopterInBreach (ageMonths : Nat) (sterilized : Bool) : Bool := !sterilized && 8 ≤ ageMonths

/-- Source: DLR 12/2016/A [corpo] art. 9 n.º 7 (vigor 2023-05-15). Unclaimed > 15 days: sterilise before adoption (save n.º 8). -/
def mustSterilizeBeforeAdoption (daysSinceEntry : Nat) (claimed : Bool) (ageMonths : Nat) : Bool :=
  presumedAbandoned daysSinceEntry claimed && !mayAdoptUnsterilized ageMonths

/-- Source: DLR 12/2016/A [corpo] art. 9 n.º 6 (vigor 2023-05-15). Owned dog/cat captured more than once: sterilised at the CRO at the keeper's expense. -/
def repeatCaptureSterilization (s : Species) (hasKeeper : Bool) (captures : Nat) : Bool :=
  (s == .cat || s == .dog) && hasKeeper && 1 < captures

/-- Source: DLR 12/2016/A [corpo] art. 9 n.º 10 (vigor 2023-05-15). Wild animal returned within four days after sterilisation. -/
def wildReturnTimely (daysAfterSterilization : Nat) : Bool := daysAfterSterilization ≤ 4

/-- An unclaimed 3-month-old may be adopted unsterilised although art. 6 n.º 6 says unclaimed animals are
"obrigatoriamente esterilizados e encaminhados para adoção"; it may not, however, be ceded under art. 6 n.º 9. -/
theorem under6_exception_to_art6 (t : Treatment) (ht : t.sterilized = false) :
    presumedAbandoned 20 false = true ∧ mustSterilizeBeforeAdoption 20 false 3 = false ∧
    mayBeCeded 20 false t true true = false := by
  simp [presumedAbandoned, mustSterilizeBeforeAdoption, mayAdoptUnsterilized, mayBeCeded, treatmentDone, ht]

/-- The two windows connect: an animal adopted at 5 months leaves the adopter at least 3 months. -/
theorem adoption_window (a : Nat) (h : mayAdoptUnsterilized a = true) : adopterInBreach a false = false := by
  simp [mayAdoptUnsterilized, adopterInBreach] at *; omega

/-! ## Art. 11 — contraordenações -/

inductive Agent | singular | coletiva
  deriving DecidableEq, Repr

inductive Offence
  | killingOutsideArt4  -- n.º 1
  | art6n3              -- n.º 2 a)
  | art7                -- n.º 2 b)
  | art8                -- n.º 2 c)
  | art6C               -- n.º 2 d)
  deriving DecidableEq, Repr

/-- Source: DLR 12/2016/A [corpo] art. 11 n.º 1–2 (vigor 2023-05-15). Coima frame (min, max) in cents. -/
def frame : Offence → Agent → Nat × Nat
  | .killingOutsideArt4, .singular => (200000, 374000)
  | .killingOutsideArt4, .coletiva => (200000, 4489000)
  | _, .singular => (300000, 474000)
  | _, .coletiva => (300000, 2100000)

/-- Source: DLR 12/2016/A [corpo] art. 11 n.º 1 (vigor 2023-05-15). A killing is an offence unless covered by art. 4. -/
def killingIsOffence (isEuthanasia : Bool) (c : AbateCase) (e : EuthCase) (f : Formalities) : Bool :=
  if isEuthanasia then !euthLawful e f else !abateLawful c f

def coimaAllowed (o : Offence) (a : Agent) (x : Nat) : Bool :=
  (frame o a).1 ≤ x && x ≤ (frame o a).2

/-- For natural persons every n.º 2 offence has both bounds strictly above the gravest offence (killing). -/
theorem singular_lesser_offences_punished_harder (o : Offence) (h : o ≠ .killingOutsideArt4) :
    (frame .killingOutsideArt4 .singular).1 < (frame o .singular).1 ∧
    (frame .killingOutsideArt4 .singular).2 < (frame o .singular).2 ∧
    (frame o .coletiva).2 < (frame .killingOutsideArt4 .coletiva).2 := by
  cases o <;> simp_all [frame]

/-- n.º 1 maxima sit just below the RGCO defaults; n.º 2's natural-person maximum exceeds the default. -/
theorem art11_vs_rgco :
    (frame .killingOutsideArt4 .singular).2 < Law.Coimas.rgcoMaxNat ∧
    (frame .killingOutsideArt4 .coletiva).2 < Law.Coimas.rgcoMaxLeg ∧
    Law.Coimas.rgcoMaxNat < (frame .art7 .singular).2 := by
  decide

/-! ## Art. 13 — allocation of coimas -/

/-- Source: DLR 12/2016/A [corpo] art. 13 b) (vigor 1900-01-01). 60 % to the municipality (floored to the cent). -/
def municipalShare (total : Nat) : Nat := total * 60 / 100

/-- Source: DLR 12/2016/A [corpo] art. 13 a) (vigor 1900-01-01). 40 % to the Region (it keeps the rounding remainder). -/
def regionShare (total : Nat) : Nat := total - municipalShare total

theorem shares_exhaust (t : Nat) : municipalShare t + regionShare t = t := by
  unfold regionShare municipalShare; have : t * 60 / 100 ≤ t := by omega
  omega

theorem region_at_least_40pc (t : Nat) : 40 * t ≤ 100 * regionShare t := by
  unfold regionShare municipalShare; omega

/-! ## Art. 16 — entry into force -/

/-- Source: DLR 12/2016/A [corpo] art. 16 n.º 1 (vigor 2021-03-30). In force 90 days after publication (2016-07-08). -/
def entryIntoForce : Date := pubOriginal.addDays 90

/-- Publication of DLR 6/2021/A, which amended art. 16 (DB `amended_by`). -/
def pubAmend2021 : Date := ⟨2021, 3, 29⟩

/-- Same day, `k` months later (valid for the dates used here). -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  ⟨t.y + m0 / 12, m0 % 12 + 1, t.d⟩

/-- Source: DLR 12/2016/A [corpo] art. 16 n.º 2 (vigor 2021-03-30). Arts. 3, 4 and 11 n.º 1 apply two months after publication of "o presente decreto legislativo regional". -/
def art16n2Application (presentePub : Date) : Date := addMonths presentePub 2

/-- Literal reading (DLR 12/2016/A) dates the deferred application before entry into force; the amending-act
reading gives 2021-05-29. -/
theorem art16_literal_n2_before_entry :
    entryIntoForce = ⟨2016, 10, 6⟩ ∧ art16n2Application pubOriginal = ⟨2016, 9, 8⟩ ∧
    art16n2Application pubOriginal < entryIntoForce ∧
    art16n2Application pubAmend2021 = ⟨2021, 5, 29⟩ := by
  decide +kernel

end Law.Acts.DLR_12_2016_A.P007
