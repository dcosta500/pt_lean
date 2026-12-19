import Law.Common
import Law.Prazos.Counting

/-!
# DL 323-F/2000 (labelling of bovine meat), batch 007: arts. 2, 3, 6, 7, 9, 12, 17, 18

## Articles formalized
* art. 2: pre-packaged vs non-pre-packaged meat (a), b)); the two kinds of *lote* (c)): cut meat with identical
  mandatory mentions, capped at one day's production of the cutting establishment, or minced meat from such groups
  minced the same day and from the same slaughter country.
* art. 3: which mandatory mentions the label carries, by date and product: n.º 1 a)–c) base mentions; the
  derogations of n.º 5 (minced meat with more than 50 % bovine → art. 14 Reg. 1760/2000; third-country meat →
  art. 15); the origin mentions of n.º 2 (from 2002-01-01); the «Origem» shortcut of n.º 3 and its Portuguese start
  date of n.º 4 (2001-01-01).
* art. 6: presentation of the mentions — letter/number height at least 6 mm leaving the slaughterhouse, 2 mm leaving
  the cutting room or mincing establishment (n.º 2 a)); national symbol at most one eighth of the label (n.º 2 b));
  retail must meet those minima with the mentions highlighted (n.º 3); country names in full and upper case (n.º 4);
  indelible, visible, not covered (n.º 1); PT model by despacho (n.º 5) as an input.
* art. 7: duty of records (n.ºs 1–3) and retention for three years with inspection at any time until then (n.º 4).
* art. 9 n.º 2: prior DGDR opinion for the GPPAA acts of n.º 1 a) and b), within 15 business days of receipt.
* art. 12: opposition within 15 days of publication of the specification summary (n.º 1); publication of
  recognition and its revocation (n.º 2).
* art. 17: publicity of final decisions on especially grave infractions at the infractor's expense, edital for at
  least 30 days (n.ºs 1–2); withdrawal of the approval (n.º 3); accessory sanctions, suspension for two years from
  the final decision (n.º 4).

Triaged: art. 18 (organisational: competence of ASAE, and a pointer to the RJCE for the split of the proceeds).
Art. 9 n.º 1 (list of GPPAA competences) is organisational; only n.º 2 carries a decidable period.

## Modelling choices and readings
* Dates are `Law.Date`; day counts are day numbers (`Date.toDays`). The 15 «dias úteis» of art. 9 n.º 2 and the 15
  days of art. 12 n.º 1 are both administrative-procedure periods and are counted with the CPA regime
  (`Law.Prazos.cpaEnd`, start day excluded, Saturdays/Sundays/holidays suspended), for any holiday calendar.
* Art. 7 n.º 4 does not say from when the three years run; read as from the date of the record entry. Years are
  counted as 36 months with `Law.Prazos.addMonths` (CC 279 c)).
* Art. 17 n.º 4 d) suspension: two years (24 months) from the date of the final decision; the sanction lasts
  exactly that, as worded («pelo prazo de dois anos»).
* Art. 3 n.º 5 a): pure minced bovine meat is always within the derogation; for a mixture of species the bovine share
  must exceed 50 %. A minced mixture with at most 50 % bovine is, read literally, outside n.º 5 a) and therefore
  under n.º 1. When both derogations of n.º 5 apply (third-country minced meat), both regimes are listed.
* Art. 6 n.º 3: retail must meet «as exigências mínimas referidas no número anterior»; read as the height minimum of
  the last stage the meat went through before retail (a parameter `Stage`).
* Heights are in micrometres (µm), areas in any common unit. Judgment-type requirements (indelible, clear, visible,
  highlighted, PT model) are `Bool` inputs.

## Findings
None.

## Notes (not findings)
* Art. 3 n.º 4 makes the «Origem» shortcut of n.º 3 available for Portuguese meat from 2001-01-01, but n.º 3 is an
  alternative to the origin mentions of n.º 2, which are only required from 2002-01-01. The earlier date therefore
  changes nothing in what must be on the label (`art3_n4_no_effect_on_required`); it only permits an optional
  «Origem» indication in 2001. Both dates are spent today.
* Art. 2 a)/b) are not exhaustive: meat packaged before being offered for sale in a packaging that can be opened
  without breaking it is neither «pré-embalada» nor «não pré-embalada» (`art2_classification_gap`). Nothing in this
  batch turns on the distinction, so this is noted only.
* Art. 7 n.º 3 refers to «n.º 3 do artigo 1.º» (restaurants, hotels, hospitals, canteens): read from the DB, correct.
-/

namespace Law.Acts.DL_323_F_2000.P007

open Law

/-! ## Art. 2 — definitions -/

/-- How the meat is presented for sale. -/
inductive Presentation
  /-- Packed before being offered for sale; `tamperEvident` = cannot be altered without breaking the packaging. -/
  | packedBeforeOffer (tamperEvident : Bool)
  /-- Sold loose to the final consumer. -/
  | loose
  /-- Packed at the point of sale at the buyer's request. -/
  | packedAtSaleOnRequest
  deriving DecidableEq, Repr

/-- Source: DL 323-F/2000 [corpo] art. 2 a) (vigor 1900-01-01). «Carne pré-embalada»: packed before presentation
for sale so that it cannot be altered without breaking the packaging. -/
def prePackaged : Presentation → Bool
  | .packedBeforeOffer te => te
  | _ => false

/-- Source: DL 323-F/2000 [corpo] art. 2 b) (vigor 1900-01-01). «Carne não pré-embalada»: sold loose or packed at
the point of sale at the buyer's request. -/
def notPrePackaged : Presentation → Bool
  | .loose | .packedAtSaleOnRequest => true
  | _ => false

theorem art2_disjoint (p : Presentation) : ¬ (prePackaged p = true ∧ notPrePackaged p = true) := by
  cases p <;> simp [prePackaged, notPrePackaged]

/-- Non-tamper-evident packaging before the offer falls under neither definition. -/
theorem art2_classification_gap :
    prePackaged (.packedBeforeOffer false) = false ∧ notPrePackaged (.packedBeforeOffer false) = false := by
  decide

/-- A group of animals whose carcasses or meat were cut in an approved cutting establishment. -/
structure CutGroup where
  cutInApprovedEstablishment : Bool
  /-- The mandatory mentions of art. 13 n.ºs 2 b), c) and 5 Reg. 1760/2000 are identical within the group. -/
  identicalMentions : Bool
  /-- Size of the group, in the same unit as `dailyProduction`. -/
  size : Nat
  /-- One day's production of that establishment. -/
  dailyProduction : Nat

/-- Source: DL 323-F/2000 [corpo] art. 2 c) (vigor 1900-01-01). First kind of lot: identical mandatory mentions,
cut in approved establishments, the group never exceeding one day's production of the establishment. -/
def cutLot (g : CutGroup) : Bool :=
  g.cutInApprovedEstablishment && g.identicalMentions && decide (g.size ≤ g.dailyProduction)

/-- Minced meat produced from such groups. -/
structure MincedBatch where
  approvedMincingEstablishment : Bool
  sources : List CutGroup
  mincedSameDay : Bool
  sameSlaughterCountry : Bool

/-- Source: DL 323-F/2000 [corpo] art. 2 c) (vigor 1900-01-01). Second kind of lot: minced meat in an approved
establishment from groups of the first kind, minced the same day and from the same country of slaughter. -/
def mincedLot (b : MincedBatch) : Bool :=
  b.approvedMincingEstablishment && b.sources.all cutLot && b.mincedSameDay && b.sameSlaughterCountry

/-! ## Art. 3 — mandatory mentions -/

inductive Mention
  | referenceCode        -- n.º 1 a)
  | slaughterhouse       -- n.º 1 b) «Abatido em: … (n.º aprovação)»
  | cuttingPlant         -- n.º 1 c) «Desmancha em: … (n.º aprovação)»
  | art14Regulation      -- n.º 5 a): minced meat regime of art. 14 Reg. 1760/2000
  | art15Regulation      -- n.º 5 b): third-country regime of art. 15 Reg. 1760/2000
  | birthCountry         -- n.º 2 a)
  | fatteningCountries   -- n.º 2 b)
  | slaughterCountry     -- n.º 2 c)
  | origin               -- n.º 3 «Origem: …»
  deriving DecidableEq, Repr

structure Beef where
  minced : Bool
  /-- Bovine share of the minced meat, in percent (100 for pure minced bovine meat). -/
  bovinePct : Nat
  fromThirdCountry : Bool
  /-- Born, raised and slaughtered in one and the same Member State or third country. -/
  singleCountry : Bool
  /-- That single country is Portugal. -/
  portugal : Bool

/-- Source: DL 323-F/2000 [corpo] art. 3 n.º 5 a) (vigor 1900-01-01). Minced meat derogation: minced meat whose
bovine share exceeds 50 % (pure minced bovine meat included). -/
def mincedDerogation (b : Beef) : Bool := b.minced && decide (50 < b.bovinePct)

/-- Source: DL 323-F/2000 [corpo] art. 3 n.ºs 1 and 5 (vigor 1900-01-01). Base mentions: a)–c) of n.º 1, unless a
derogation of n.º 5 applies (art. 14 Reg. 1760/2000 for minced meat, art. 15 for third-country meat). -/
def baseMentions (b : Beef) : List Mention :=
  if mincedDerogation b || b.fromThirdCountry then
    (if mincedDerogation b then [.art14Regulation] else []) ++
    (if b.fromThirdCountry then [.art15Regulation] else [])
  else [.referenceCode, .slaughterhouse, .cuttingPlant]

def d2001 : Date := ⟨2001, 1, 1⟩
def d2002 : Date := ⟨2002, 1, 1⟩

/-- Source: DL 323-F/2000 [corpo] art. 3 n.ºs 3 and 4 (vigor 1900-01-01). The «Origem» shortcut is available for
meat born, raised and slaughtered in a single country; for Portugal only from 2001-01-01. -/
def originShortcutAvailable (t : Date) (b : Beef) : Bool :=
  b.singleCountry && (!b.portugal || decide (d2001 ≤ t))

/-- Source: DL 323-F/2000 [corpo] art. 3 n.ºs 2–4 (vigor 1900-01-01). Origin mentions: from 2002-01-01 the
countries of birth, fattening and slaughter, or «Origem» where the shortcut is available and chosen; before 2002
only the optional «Origem» if chosen and available. -/
def originMentions (t : Date) (b : Beef) (useOrigin : Bool) : List Mention :=
  if useOrigin && originShortcutAvailable t b then [.origin]
  else if d2002 ≤ t then [.birthCountry, .fatteningCountries, .slaughterCountry]
  else []

/-- Source: DL 323-F/2000 [corpo] art. 3 (vigor 1900-01-01). All mentions on the label. -/
def labelMentions (t : Date) (b : Beef) (useOrigin : Bool) : List Mention :=
  baseMentions b ++ originMentions t b useOrigin

/-- What is *required* about origin: the mentions the operator cannot avoid by choice. -/
def originRequired (avail : Date → Beef → Bool) (t : Date) (b : Beef) : Bool :=
  decide (d2002 ≤ t) && !avail t b

/-- The 2001 start of art. 3 n.º 4 changes nothing in what is required: without it (shortcut available to
Portuguese meat at any date) the origin obligation is identical at every date. -/
theorem art3_n4_no_effect_on_required (t : Date) (b : Beef) :
    originRequired originShortcutAvailable t b =
    originRequired (fun _ b => b.singleCountry) t b := by
  unfold originRequired originShortcutAvailable
  cases h1 : decide (d2002 ≤ t) <;> simp
  · cases hp : b.portugal <;> simp
    have : d2001 ≤ t := by
      have h := of_decide_eq_true h1
      show d2001.key ≤ t.key
      have : d2002.key ≤ t.key := h
      simp [Date.key, d2001, d2002] at *; omega
    exact fun h => absurd this h

/-- Minced meat with exactly 50 % bovine falls outside the derogation of n.º 5 a) and back under n.º 1. -/
theorem art3_fifty_percent_mix_under_n1 :
    baseMentions ⟨true, 50, false, false, false⟩ = [.referenceCode, .slaughterhouse, .cuttingPlant] ∧
    baseMentions ⟨true, 51, false, false, false⟩ = [.art14Regulation] := by
  decide

/-! ## Art. 6 — presentation -/

inductive Stage | slaughterhouseExit | cuttingRoomExit | mincingExit
  deriving DecidableEq, Repr

/-- Source: DL 323-F/2000 [corpo] art. 6 n.º 2 a) (vigor 1900-01-01). Minimum height of letters and numbers, in
µm: 6 mm leaving the slaughterhouse, 2 mm leaving the cutting room or mincing establishment. -/
def minHeightUm : Stage → Nat
  | .slaughterhouseExit => 6000
  | .cuttingRoomExit | .mincingExit => 2000

structure Label where
  /-- Smallest height of letters/numbers of the mentions and symbols, in µm. -/
  heightUm : Nat
  symbolArea : Nat
  labelArea : Nat
  indelibleVisibleClear : Bool
  noneCoveredOrOverlapping : Bool
  countriesInFullUpperCase : Bool
  /-- Mentions of art. 3 evident and highlighted against the rest of the label (retail, n.º 3). -/
  highlighted : Bool
  /-- Presented according to the model approved by despacho (Portuguese meat, n.º 5). -/
  followsPtModel : Bool

/-- Source: DL 323-F/2000 [corpo] art. 6 n.ºs 1, 2, 4, 5 (vigor 1900-01-01). Label compliant at a stage:
indelible/visible/not covered, minimum height, national symbol at most 1/8 of the label surface, country names in
full upper case, PT model for Portuguese meat. -/
def labelOk (s : Stage) (portugueseMeat : Bool) (l : Label) : Bool :=
  l.indelibleVisibleClear && l.noneCoveredOrOverlapping &&
  decide (minHeightUm s ≤ l.heightUm) && decide (8 * l.symbolArea ≤ l.labelArea) &&
  l.countriesInFullUpperCase && (!portugueseMeat || l.followsPtModel)

/-- Source: DL 323-F/2000 [corpo] art. 6 n.º 3 (vigor 1900-01-01). Retail: the minima of n.º 2 (of the last stage
the meat went through) and the mandatory mentions highlighted. -/
def retailLabelOk (lastStage : Stage) (portugueseMeat : Bool) (l : Label) : Bool :=
  labelOk lastStage portugueseMeat l && l.highlighted

/-- A label good leaving the slaughterhouse is good at every later stage. -/
theorem art6_slaughterhouse_strictest (s : Stage) (pt : Bool) (l : Label)
    (h : labelOk .slaughterhouseExit pt l = true) : labelOk s pt l = true := by
  cases s <;> simp_all [labelOk, minHeightUm] <;> omega

/-! ## Art. 7 — records -/

structure Records where
  entriesAndExitsUpToDate : Bool
  lotsFormed : Bool
  lotFormationShown : Bool
  /-- Meat circulates unlabelled. -/
  unlabelledInCirculation : Bool
  accompanyingDocsCarryMentions : Bool

/-- Source: DL 323-F/2000 [corpo] art. 7 n.ºs 1–3 (vigor 1900-01-01). Up-to-date records of entries and exits;
formation of lots shown where lots are formed; unlabelled meat in circulation (incl. supply to restaurants, hotels,
hospitals, canteens) accompanied by documents with the mandatory mentions. -/
def recordsOk (r : Records) : Bool :=
  r.entriesAndExitsUpToDate && (!r.lotsFormed || r.lotFormationShown) &&
  (!r.unlabelledInCirculation || r.accompanyingDocsCarryMentions)

/-- Source: DL 323-F/2000 [corpo] art. 7 n.º 4 (vigor 1900-01-01). Records are kept for three years (from the
entry, reading); inspection may request them at any time until then. -/
def retentionEnd (entry : Date) : Date := Prazos.addMonths entry 36

/-- Source: DL 323-F/2000 [corpo] art. 7 n.º 4 (vigor 1900-01-01). Must the record still be kept (and produced on
request) on `today`? -/
def mustKeep (entry today : Date) : Bool := decide (today ≤ retentionEnd entry)

/-! ## Art. 9 n.º 2 and art. 12 — procedure periods (day numbers) -/

inductive GppaaAct | approveSpec | authoriseOtherMentions | recogniseBody | register | inventory | notify | report
  deriving DecidableEq, Repr

/-- Source: DL 323-F/2000 [corpo] art. 9 n.º 2 (vigor 1900-01-01). Only approval of specifications (n.º 1 a)) and
authorisation of further mentions (n.º 1 b)) need the prior DGDR opinion. -/
def needsDgdrOpinion : GppaaAct → Bool
  | .approveSpec | .authoriseOtherMentions => true
  | _ => false

/-- Source: DL 323-F/2000 [corpo] art. 9 n.º 2 (vigor 1900-01-01). Last day for the DGDR opinion: 15 business days
from receipt of the request (CPA counting). -/
def dgdrOpinionDeadline (C : Prazos.Cal) (receipt : Nat) : Nat := Prazos.cpaEnd C false receipt 15

/-- Source: DL 323-F/2000 [corpo] art. 12 n.º 1 (vigor 1900-01-01). Last day to oppose a specification: 15 days
from its publication in the DR, 2.ª série (CPA counting). -/
def oppositionDeadline (C : Prazos.Cal) (publication : Nat) : Nat := Prazos.cpaEnd C false publication 15

/-- Source: DL 323-F/2000 [corpo] art. 12 n.º 1 (vigor 1900-01-01). Opposition filed on day `d` is timely. -/
def oppositionTimely (C : Prazos.Cal) (publication d : Nat) : Bool :=
  decide (publication < d ∧ d ≤ oppositionDeadline C publication)

/-- Source: DL 323-F/2000 [corpo] art. 12 n.º 2 (vigor 1900-01-01). Recognition of a control body, or its
revocation, takes effect only once the notice is published in the DR, 2.ª série. -/
def recognitionEffective (noticePublished : Bool) : Bool := noticePublished

theorem art12_deadline_at_least_15 (C : Prazos.Cal) (p : Nat) : p + 15 ≤ oppositionDeadline C p := by
  unfold oppositionDeadline Prazos.cpaEnd
  simp only [Bool.false_eq_true, ↓reduceIte]
  exact Nat.le_trans (Prazos.addC_ge _ _ _) (Prazos.roll_ge _ _)

/-! ## Art. 17 — accessory sanctions -/

/-- Source: DL 323-F/2000 [corpo] art. 17 n.ºs 1–2 (vigor 1900-01-01). Publicity may be given only to final
decisions on especially grave infractions, at the infractor's expense; an edital must stay posted at least 30 days. -/
def publicityAllowed (finalDecision especiallyGrave : Bool) : Bool := finalDecision && especiallyGrave

/-- Source: DL 323-F/2000 [corpo] art. 17 n.º 2 (vigor 1900-01-01). Edital posted for `days` days, visibly at the
establishment or place of activity, together with an extract in a national newspaper of large circulation. -/
def publicityOk (newspaperExtract visibleAtPremises : Bool) (days : Nat) : Bool :=
  newspaperExtract && visibleAtPremises && decide (30 ≤ days)

/-- Source: DL 323-F/2000 [corpo] art. 17 n.º 3 (vigor 1900-01-01). The approval of a specification may be withdrawn
when the sanction results from breach of the approved specification (optional labelling). -/
def approvalWithdrawable (breachOfSpecification : Bool) : Bool := breachOfSpecification

inductive Accessory | forfeiture | publicTenders | closure | suspension
  deriving DecidableEq, Repr

/-- Source: DL 323-F/2000 [corpo] art. 17 n.º 4 c) (vigor 1900-01-01). Closure only for establishments whose
operation requires an administrative authorisation or licence. -/
def accessoryAvailable (licensedEstablishment : Bool) : Accessory → Bool
  | .closure => licensedEstablishment
  | _ => true

/-- Source: DL 323-F/2000 [corpo] art. 17 n.º 4 d) (vigor 1900-01-01). Suspension of authorisations, licences and
alvarás for two years from the final conviction: last day covered. -/
def suspensionEnd (finalDecision : Date) : Date := Prazos.addMonths finalDecision 24

end Law.Acts.DL_323_F_2000.P007
