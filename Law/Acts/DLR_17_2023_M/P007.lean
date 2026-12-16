import Law.Common
import Law.Coimas.Ambiente

/-!
# DLR 17/2023/M (Madeira, exotic and invasive species): definitions, licensing, regional list, control, coimas

## Articles formalized
2 (decidable definitions: «introdução», «repovoamento», «espécie invasora», «espécie indígena», «território»),
5 (45-day issue deadline, 3-year validity, renewal "até 60 dias antes do termo"), 7 (notice of at least five days,
revocation grounds, three-year bar on a new application), 10 (inclusion criteria a) to c), review at most every three
years), 11 (prior hearing of DRM / DRADR in at most 10 days, decision by the Governo Regional, also for exclusion),
20 (three-month eradication deadline; immobilisation of goods), 21 (six-month identification deadline, approval of
regional / local plans, destination of seized or captured specimens), 23 (border procedures: 48 hours, options,
costs), 27 (the 3 × 2 × 2 table of coima frames), 33 (transitional duty for ornamental plants and its two
exceptions), 39 (entry into force 30 days after publication).

## Modelling choices and readings
* Months and years are added by `addMonths`, which clamps the day to the end of the target month (modelling choice;
  the statute gives no counting rule). Day counts of administrative deadlines (art. 5 n.º 1, art. 7 n.º 1,
  art. 11 n.º 2) are `Nat` inputs counted by the caller under whatever counting rule applies.
* Art. 5 n.º 2 "pode ser solicitada até 60 dias antes do termo" is read as a latest date: the request is timely when
  made at least 60 days before expiry.
* Art. 7: a breach of the duties in art. 6 a) to i) leads to revocation only if the holder does not comply after the
  notice; a breach of the duty of communication of art. 6 j) or false declarations revoke directly
  (`art7_j_breach_revokes_without_cure`). "nos três anos subsequentes" is counted from the revocation date.
* Art. 21 n.º 8 lets only a *plano de controlo* give seized/captured specimens a destination other than elimination;
  n.º 9 extends this to *planos de contenção* for marine and transitional-water species. `art21_containment_only_marine`
  shows the difference. This is a deliberate graduation, not a finding.
* Art. 27 reuses the `Grav` / `Who` / `Cul` / `Frame` types of `Law.Coimas.Ambiente` (Lei 50/2006), and compares the
  regional frames with the national table `t15` (Lei 50/2006 art. 22). Art. 28 n.º 1 (read this session) applies the
  Lei-Quadro only to "apreensões cautelares" and "sanções acessórias"; the amounts come from art. 27 itself.
* Art. 39: publication date 2023-04-11 (from the DB header of the act); 30 days after → 2023-05-11 (`art39_vigor`).
  Art. 33 n.º 1 deadline: six months from that date → 2023-11-11 (`art33_deadline_value`). The act's DB `vigor` field
  reads 1900-01-01 (DB placeholder).

## Notes (not findings)
* Art. 2 m) «Introdução» needs the species "não se encontra presente" in the territory; o) «Repovoamento» needs a
  species "aí previamente introduzida". A species introduced earlier and no longer present fits both
  (`art2_introduction_repopulation_overlap`). Harmless: art. 26 n.º 1 a) and b) (read this session) make both muito
  grave under the same frame.
* Regional frames are far below the national environmental ones: every bound of art. 27 is strictly below the
  corresponding bound of Lei 50/2006 art. 22 (`art27_below_national`), and the leve maxima are exactly half
  (`art27_leve_max_half_national`). The regional act sets its own frames; this is a policy difference, not an error.
* Art. 33 n.º 2 exempts botanical gardens "ao abrigo do disposto nas alíneas a) e b) do n.º 1 do artigo 14.º"
  (art. 14 n.º 1 a), b), read this session: scientific and therapeutic licences). Kept as an input; note only.

## Findings
None.

## Left out
Art. 2 a) to l), n), p) (open-textured definitions, except as Bool inputs); art. 5 n.os 3 to 6 (fee by portaria under
art. 36, register, per-event licence: organisational); art. 10 n.os 2, 4; art. 11 n.os 1, 3, 4 (procedure, CPA);
art. 20 n.º 3; art. 21 n.os 1, 5 to 7, 10 (judgment); art. 23 n.os 5, 7; art. 33 n.º 4 ("medidas adequadas").
-/

namespace Law.Acts.DLR_17_2023_M.P007

open Law
open Law.Coimas.Ambiente (Grav Who Cul Frame t15)

/-- Add `k` calendar months, clamping the day to the end of the target month (modelling choice). -/
def addMonths (t : Date) (k : Nat) : Date :=
  let mm := t.m - 1 + k
  let y := t.y + mm / 12
  let m := mm % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-! ## Art. 39 — entry into force -/

/-- Publication date of DLR 17/2023/M (Diário da República n.º 71/2023, Série I de 2023-04-11). -/
def publication : Date := ⟨2023, 4, 11⟩

/-- Source: DLR 17/2023/M [decreto] art. 39 (vigor 1900-01-01). "entra em vigor 30 dias após o dia da sua publicação". -/
def entryIntoForce : Date := publication.addDays 30

theorem art39_vigor : entryIntoForce = ⟨2023, 5, 11⟩ := by decide +kernel

/-! ## Art. 2 — definitions -/

/-- How a release of specimens is classified. -/
inductive Release | introducao | repovoamento deriving DecidableEq, Repr

/-- Facts about a release of specimens into a territory. -/
structure ReleaseFacts where
  /-- by human action, intentional or accidental -/
  humanAction : Bool
  /-- outside a confined space (art. 2 g)) -/
  unconfined : Bool
  /-- the species is exotic (art. 2 i)) -/
  exotic : Bool
  /-- the species is currently present in the territory -/
  presentNow : Bool
  /-- the species was previously introduced there -/
  previouslyIntroduced : Bool

/-- Source: DLR 17/2023/M [decreto] art. 2 m) (vigor 1900-01-01). «Introdução»: release by human action, in a
non-confined space, of an exotic species "em território no qual essa espécie não se encontra presente". -/
def isIntroducao (f : ReleaseFacts) : Bool :=
  f.humanAction && f.unconfined && f.exotic && !f.presentNow

/-- Source: DLR 17/2023/M [decreto] art. 2 o) (vigor 1900-01-01). «Repovoamento»: release in a territory of an exotic
species "aí previamente introduzida". -/
def isRepovoamento (f : ReleaseFacts) : Bool :=
  f.exotic && f.previouslyIntroduced

/-- Note: the two definitions overlap for a species introduced earlier and no longer present. -/
theorem art2_introduction_repopulation_overlap :
    ∃ f : ReleaseFacts, isIntroducao f = true ∧ isRepovoamento f = true :=
  ⟨⟨true, true, true, false, true⟩, rfl, rfl⟩

/-- A species that is present now and was introduced before is only a repovoamento. -/
theorem art2_present_not_introduction (f : ReleaseFacts) (h : f.presentNow = true) :
    isIntroducao f = false := by
  simp [isIntroducao, h]

/-- Source: DLR 17/2023/M [decreto] art. 2 j) (vigor 1900-01-01). «Espécie invasora»: an exotic species whose
introduction or spread threatens or has adverse impacts (judgment input `adverse`). -/
def isInvasive (exotic adverse : Bool) : Bool := exotic && adverse

/-- Source: DLR 17/2023/M [decreto] art. 2 k) (vigor 1900-01-01). «Espécie indígena»: native to the territory (past or
present range), "excluindo os seus híbridos com espécies exóticas". -/
def isIndigenous (nativeRange hybridWithExotic : Bool) : Bool := nativeRange && !hybridWithExotic

/-- Source: DLR 17/2023/M [decreto] art. 2 q) (vigor 1900-01-01). «Território»: the land part and the sea "até às 12
milhas" of each island. Distance in tenths of a mile. -/
def inTerritory (onLand : Bool) (distTenthsMile : Nat) : Bool := onLand || distTenthsMile ≤ 120

/-! ## Art. 5 — licence: issue, validity, renewal -/

/-- Source: DLR 17/2023/M [decreto] art. 5 n.º 1 (vigor 1900-01-01). The licence "é emitida pelo IFCN, IP-RAM, no prazo
de 45 dias após a receção do respetivo pedido" (days counted by the caller). -/
def art5_issuedInTime (daysSinceReceipt : Nat) : Bool := daysSinceReceipt ≤ 45

/-- Source: DLR 17/2023/M [decreto] art. 5 n.º 1 (vigor 1900-01-01). "válida pelo prazo de 3 anos a contar da data da
sua emissão": expiry date. -/
def art5_expiry (issue : Date) : Date := addMonths issue 36

/-- Source: DLR 17/2023/M [decreto] art. 5 n.º 1 (vigor 1900-01-01). The licence is valid from issue up to expiry. -/
def art5_valid (issue t : Date) : Bool := decide (issue ≤ t) && decide (t ≤ art5_expiry issue)

/-- Source: DLR 17/2023/M [decreto] art. 5 n.º 2 (vigor 1900-01-01). Renewal "pode ser solicitada até 60 dias antes do
termo" and is granted "uma vez confirmada a manutenção dos requisitos". -/
def art5_renewalGranted (issue request : Date) (requirementsKept : Bool) : Bool :=
  decide (request.toDays + 60 ≤ (art5_expiry issue).toDays) && requirementsKept

/-- A request 59 days before expiry is late, whatever the requirements. -/
theorem art5_renewal_late (issue request : Date) (k : Bool)
    (h : request.toDays + 59 = (art5_expiry issue).toDays) :
    art5_renewalGranted issue request k = false := by
  simp [art5_renewalGranted]; omega

/-! ## Art. 7 — revocation -/

/-- Source: DLR 17/2023/M [decreto] art. 7 n.º 1 (vigor 1900-01-01). The notice to cure a breach of art. 6 a) to i)
gives a period "não inferior a cinco dias". -/
def art7_noticeOk (days : Nat) : Bool := 5 ≤ days

/-- Facts relevant to revocation. -/
structure RevFacts where
  /-- breach of a duty of art. 6 a) to i) -/
  breachAI : Bool
  /-- the holder adopted the required actions within the notice period -/
  curedInTime : Bool
  /-- breach of the duty of immediate communication of art. 6 j) -/
  breachJ : Bool
  /-- false declarations by the holder -/
  falseDeclarations : Bool

/-- Source: DLR 17/2023/M [decreto] art. 7 n.os 1, 2 (vigor 1900-01-01). Revocation: uncured breach of a) to i), breach
of j), or false declarations. -/
def art7_revoked (f : RevFacts) : Bool :=
  (f.breachAI && !f.curedInTime) || f.breachJ || f.falseDeclarations

theorem art7_j_breach_revokes_without_cure (f : RevFacts) (h : f.breachJ = true) :
    art7_revoked f = true := by
  simp [art7_revoked, h]

theorem art7_cure_saves (f : RevFacts) (hc : f.curedInTime = true) (hj : f.breachJ = false)
    (hf : f.falseDeclarations = false) : art7_revoked f = false := by
  simp [art7_revoked, hc, hj, hf]

/-- Source: DLR 17/2023/M [decreto] art. 7 n.º 4 (vigor 1900-01-01). Revocation bars a new application "nos três anos
subsequentes a essa ocorrência". -/
def art7_newApplicationBarred (revocation application : Date) : Bool :=
  decide (revocation ≤ application) && decide (application < addMonths revocation 36)

/-! ## Art. 10 — Lista Regional de Espécies Invasoras -/

/-- Source: DLR 17/2023/M [decreto] art. 10 n.º 1 a) to c) (vigor 1900-01-01). An exotic species is listed when it is
classified invasive in Madeira on scientific grounds (a), of ecological risk or invasive under national norms or
ratified international instruments (b), or on the Union list under Regulation (EU) 1143/2014 (c). -/
def art10_qualifies (exotic scientificRAM nationalOrIntl unionList : Bool) : Bool :=
  exotic && (scientificRAM || nationalOrIntl || unionList)

/-- Source: DLR 17/2023/M [decreto] art. 10 n.º 3 (vigor 1900-01-01). Review "com uma periodicidade não superior a três
anos": the next review is timely if not later than three years after the last. -/
def art10_reviewTimely (lastReview nextReview : Date) : Bool :=
  decide (nextReview ≤ addMonths lastReview 36)

/-! ## Art. 11 — inclusion and exclusion -/

inductive Body | DRM | DRADR | GovRegional | IFCN deriving DecidableEq, Repr

/-- Source: DLR 17/2023/M [decreto] art. 11 n.º 2 (vigor 1900-01-01). Before the draft decision, IFCN "deve ouvir a DRM
ou a DRADR, consoante os casos": DRM for marine species, DRADR for species "de interesse agronómico, pecuário ou
industrial" (other entities at IFCN's discretion are not listed). -/
def art11_mustHear (marine agroInterest : Bool) : List Body :=
  (if marine then [Body.DRM] else []) ++ (if agroInterest then [Body.DRADR] else [])

/-- Source: DLR 17/2023/M [decreto] art. 11 n.º 2 (vigor 1900-01-01). The bodies heard reply "em prazo não superior a
10 dias". -/
def art11_opinionTimely (days : Nat) : Bool := days ≤ 10

/-- Source: DLR 17/2023/M [decreto] art. 11 n.os 5, 6 (vigor 1900-01-01). Final decision of inclusion, and, "com as
devidas adaptações", of exclusion: Governo Regional, by resolução. -/
def art11_decides (_inclusion : Bool) : Body := .GovRegional

/-! ## Art. 20 — preventive measures -/

/-- Source: DLR 17/2023/M [decreto] art. 20 n.º 1 (vigor 1900-01-01). Eradication measures "No prazo de três meses após
a deteção precoce de uma nova espécie invasora". -/
def art20_eradicationDeadline (detection : Date) : Date := addMonths detection 3

inductive GoodsFate | notConcerned | release | cleanDisinfectOrDestroy deriving DecidableEq, Repr

/-- Source: DLR 17/2023/M [decreto] art. 20 n.º 2 (vigor 1900-01-01). Goods with specimens of listed species are
immobilised until it is guaranteed they carry no viable portion; failing that guarantee they are cleaned, disinfected
or destroyed. -/
def art20_goods (listedDetected guaranteeFree : Bool) : GoodsFate :=
  if !listedDetected then .notConcerned
  else if guaranteeFree then .release else .cleanDisinfectOrDestroy

/-! ## Art. 21 — action plans -/

/-- Source: DLR 17/2023/M [decreto] art. 21 n.º 2 (vigor 1900-01-01). IFCN identifies the species and plans "até seis
meses após a primeira ocorrência verificada". -/
def art21_identificationDeadline (firstOccurrence : Date) : Date := addMonths firstOccurrence 6

inductive PlanScope | regional | local deriving DecidableEq, Repr

/-- Source: DLR 17/2023/M [decreto] art. 21 n.os 3, 4 (vigor 1900-01-01). Regional plans approved by resolution of the
Conselho do Governo Regional; local plans approved by IFCN. -/
def art21_approves : PlanScope → Body
  | .regional => .GovRegional
  | .local => .IFCN

inductive PlanKind | controlo | contencao | erradicacao | fiscalizacao deriving DecidableEq, Repr

inductive SpecimenFate | eliminate | otherDestination deriving DecidableEq, Repr

/-- Source: DLR 17/2023/M [decreto] art. 21 n.os 8, 9 (vigor 1900-01-01). Seized or captured specimens of listed species
are eliminated, except when a control plan gives them another destination not allowing dissemination, or when needed
for scientific purposes; for marine / transitional-water species a control or containment plan may give another
destination once the dispersal risk is safeguarded. -/
def art21_fate (kind : PlanKind) (marine planOtherDestination noDissemination scientific : Bool) : SpecimenFate :=
  let n8 := kind == .controlo && planOtherDestination && noDissemination
  let n9 := marine && (kind == .controlo || kind == .contencao) && planOtherDestination && noDissemination
  if n8 || n9 || scientific then .otherDestination else .eliminate

/-- A containment plan can save captured specimens from elimination only for marine species. -/
theorem art21_containment_only_marine :
    art21_fate .contencao false true true false = .eliminate ∧
    art21_fate .contencao true true true false = .otherDestination := by decide

/-! ## Art. 23 — border procedures -/

inductive Route
  /-- n.º 1: listed specimens in goods presented at a PIF -/
  | pif
  /-- n.º 2: customs controls at passenger terminals -/
  | terminal
  /-- n.º 3: accidental (stowaway / contaminant) specimens in goods at a PIF -/
  | pifContaminant
  /-- n.º 4: customs clearance of goods not presented at a PIF -/
  | clearance
  deriving DecidableEq, Repr

inductive BorderOption | destroy | returnToOrigin | cleanDisinfect deriving DecidableEq, Repr

/-- Source: DLR 17/2023/M [decreto] art. 23 n.os 1 to 4 (vigor 1900-01-01). When specimens of listed species are found,
the importer/holder chooses destruction or return to the country of origin; only under n.º 3 (accidental presence),
and if freedom from the specimens is guaranteed, cleaning and disinfection is also open. Not listed: no rejection. -/
def art23_options (r : Route) (listed guaranteeFree : Bool) : List BorderOption :=
  if !listed then []
  else match r with
    | .pifContaminant => if guaranteeFree then [.destroy, .returnToOrigin, .cleanDisinfect]
                         else [.destroy, .returnToOrigin]
    | _ => [.destroy, .returnToOrigin]

/-- Source: DLR 17/2023/M [decreto] art. 23 n.os 1 to 4 (vigor 1900-01-01). The decision is due "num prazo não superior
a 48 horas" after notification. -/
def art23_decisionTimely (hours : Nat) : Bool := hours ≤ 48

/-- Source: DLR 17/2023/M [decreto] art. 23 n.º 6 (vigor 1900-01-01). Costs of stay, euthanasia, destruction,
re-dispatch, cleaning, disinfection are borne by the importer / representative or holder, not the authority. -/
def art23_costsOnImporter : Bool := true

theorem art23_cleaning_only_contaminants (r : Route) (g : Bool) :
    BorderOption.cleanDisinfect ∈ art23_options r true g ↔ r = .pifContaminant ∧ g = true := by
  cases r <;> cases g <;> decide

/-! ## Art. 27 — coima frames -/

/-- Source: DLR 17/2023/M [decreto] art. 27 n.os 2 to 4 (vigor 1900-01-01). Coima frames in cents by gravity, person
(singular / coletiva) and culpa (negligência / dolo). -/
def art27 : Grav → Who → Cul → Frame
  | .mg, .sing, .neg => ⟨100000, 1500000⟩
  | .mg, .sing, .dolo => ⟨300000, 3000000⟩
  | .mg, .col, .neg => ⟨200000, 2000000⟩
  | .mg, .col, .dolo => ⟨600000, 5000000⟩
  | .grave, .sing, .neg => ⟨50000, 500000⟩
  | .grave, .sing, .dolo => ⟨100000, 1000000⟩
  | .grave, .col, .neg => ⟨100000, 1200000⟩
  | .grave, .col, .dolo => ⟨300000, 3600000⟩
  | .leve, .sing, .neg => ⟨10000, 100000⟩
  | .leve, .sing, .dolo => ⟨20000, 200000⟩
  | .leve, .col, .neg => ⟨50000, 900000⟩
  | .leve, .col, .dolo => ⟨150000, 1800000⟩

/-- Source: DLR 17/2023/M [decreto] art. 27 n.º 1 (vigor 1900-01-01). A coima is lawful when within the frame. -/
def art27_lawful (g : Grav) (w : Who) (c : Cul) (amount : Nat) : Bool :=
  (art27 g w c).lo ≤ amount && amount ≤ (art27 g w c).hi

/-- Both bounds rise with gravity, from singular to coletiva, and from negligence to dolo. -/
theorem art27_monotone :
    (∀ w c, (art27 .leve w c).lo ≤ (art27 .grave w c).lo ∧ (art27 .grave w c).lo ≤ (art27 .mg w c).lo ∧
            (art27 .leve w c).hi ≤ (art27 .grave w c).hi ∧ (art27 .grave w c).hi ≤ (art27 .mg w c).hi) ∧
    (∀ g c, (art27 g .sing c).lo ≤ (art27 g .col c).lo ∧ (art27 g .sing c).hi ≤ (art27 g .col c).hi) ∧
    (∀ g w, (art27 g w .neg).lo ≤ (art27 g w .dolo).lo ∧ (art27 g w .neg).hi ≤ (art27 g w .dolo).hi) := by
  refine ⟨?_, ?_, ?_⟩ <;> intro a b <;> cases a <;> cases b <;> decide

/-- Every bound of the regional table is strictly below the national one (Lei 50/2006 art. 22, `t15`). -/
theorem art27_below_national (g : Grav) (w : Who) (c : Cul) :
    (art27 g w c).lo < (t15 g w c).lo ∧ (art27 g w c).hi < (t15 g w c).hi := by
  cases g <;> cases w <;> cases c <;> decide

/-- The regional leve maxima are exactly half the national ones. -/
theorem art27_leve_max_half_national (w : Who) (c : Cul) :
    2 * (art27 .leve w c).hi = (t15 .leve w c).hi := by
  cases w <;> cases c <;> decide

/-! ## Art. 33 — ornamental plants held without commercial purposes -/

/-- Facts about ornamental specimens. -/
structure OrnamentalFacts where
  /-- of an exotic species on the Lista Regional -/
  listed : Bool
  /-- introduced into nature and kept without commercial purposes under DL 565/99, not identified there as invasive or of
  ecological risk -/
  coveredByDL565 : Bool
  /-- held in a botanical garden or similar space of recognised botanical / landscape interest -/
  botanicalGarden : Bool
  /-- kept in confined space or with adequate measures against spread -/
  containmentMeasures : Bool
  /-- held in a domestic setting -/
  domestic : Bool
  /-- introduction and occurrence already identified and confirmed in Madeira at entry into force -/
  alreadyConfirmed : Bool

/-- Source: DLR 17/2023/M [decreto] art. 33 n.º 1 (vigor 1900-01-01). Owners must inform IFCN and eradicate "no prazo de
seis meses a contar da data da entrada em vigor do presente diploma". -/
def art33_deadline : Date := addMonths entryIntoForce 6

theorem art33_deadline_value : art33_deadline = ⟨2023, 11, 11⟩ := by decide +kernel

/-- Source: DLR 17/2023/M [decreto] art. 33 n.os 1 to 3 (vigor 1900-01-01). Duty to inform and eradicate, with the
exceptions of botanical gardens (n.º 2) and domestic specimens already confirmed (n.º 3), both conditional on measures
against spread. -/
def art33_mustEradicate (f : OrnamentalFacts) : Bool :=
  let exc2 := f.botanicalGarden && f.containmentMeasures
  let exc3 := f.domestic && f.alreadyConfirmed && f.containmentMeasures
  f.listed && f.coveredByDL565 && !exc2 && !exc3

/-- Source: DLR 17/2023/M [decreto] art. 33 n.os 2, 3 (vigor 1900-01-01). Restrictions on exempted specimens: n.º 2 bans
"comercialização ou cedência"; n.º 3 bans "propagação intencional ou replantação em caso de morte". -/
structure Art33Restrictions where
  noSaleOrTransfer : Bool
  noPropagationOrReplanting : Bool
  deriving DecidableEq, Repr

/-- Source: DLR 17/2023/M [decreto] art. 33 n.os 2, 3 (vigor 1900-01-01). Which restriction follows from which exception. -/
def art33_restrictions (f : OrnamentalFacts) : Art33Restrictions :=
  ⟨f.botanicalGarden && f.containmentMeasures,
   f.domestic && f.alreadyConfirmed && f.containmentMeasures⟩

/-- Without containment measures, neither exception applies. -/
theorem art33_no_measures_no_exception (f : OrnamentalFacts) (h : f.containmentMeasures = false)
    (hl : f.listed = true) (hc : f.coveredByDL565 = true) : art33_mustEradicate f = true := by
  simp [art33_mustEradicate, h, hl, hc]

end Law.Acts.DLR_17_2023_M.P007
