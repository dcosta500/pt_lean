import Law.Common
import Law.Civil.GeralObrigacoes

/-!
# Decreto-Lei n.º 43/2017 (non-automatic weighing instruments), batch 007

## Articles formalized
* Art. 7 (manufacturers' duties): which duties bind a manufacturer, by use category (art. 2 n.º 2 a)-f) vs g)),
  presence of attached non-regulated devices (n.º 3) and the event-triggered duties of n.º 1 e), j)-m); the 10-year
  retention period of n.º 1 c).
* Art. 8 (authorised representatives): written mandate, non-delegable duties (n.º 2), minimum content (n.º 3), 10-year
  retention by the representative.
* Art. 9 (importers' duties): ban on placing non-conforming products (n.º 1), duties for regulated instruments
  (n.º 2), the checks on the manufacturer for non-regulated instruments (n.º 3), 10-year retention (n.º 2 m)).
* Art. 12 (identification of economic operators): duty to identify suppliers/customers on request and 10-year
  retention of the record from each supply date.
* Art. 20 n.os 5-7 (notification): start of activity after the two-week objection window; IPQ measures after IPAC
  restricts, suspends or withdraws accreditation; reassignment of files.
* Art. 24 (notification request): electronic channel and its fallback; IPQ's five-day request to IPAC; content of the
  attestation.
* Art. 28 (national procedure for instruments presenting risks): assessment trigger, corrective order, notification
  duties, provisional measures on default, deemed justification after three months.
* Art. 38: distribution of fine proceeds (60/10/20/10).

## Modelling choices and readings
* The use categories of art. 2 n.º 2 (read from the DB in this session) are an enum; "regulated" = alíneas a)-f).
* Judgment facts ("considerado apropriado, em função dos riscos", "motivos para crer", "apresentar um risco",
  "motivos suficientes", "gravidade", "prazo razoável") are Bool/Date inputs.
* Year periods use `Law.Civil.GeralObrigacoes.addYears` / `addMonths`. Day periods use `Date.addDays`; art. 24 n.º 3
  "cinco dias" and art. 20 n.º 5 "duas semanas" are counted as consecutive days, excluding the day of the event (the
  text does not say whether the five days are working days).
* Art. 20 n.º 5: the body may start on the day after the 14-day window, if no objection was raised in it.
* Art. 38: shares computed in whole cents by floor division; the text does not say who takes the rounding residue.

## Notes (not findings)
* Art. 7 n.º 1 c), art. 8 n.º 3 a) and art. 9 n.º 2 m) all run 10 years from placing on the market, so the
  representative's mandate covers exactly the manufacturer's retention period.
* Every act that art. 8 n.º 3 requires the mandate to cover is delegable under art. 8 n.º 2
  (`mandate_minimum_is_delegable`): the two numbers are consistent.
* Art. 9 n.º 2 d) (regulated instruments) checks only duties the manufacturer really has (`importer_check_regulated_sound`).
* Art. 12 n.º 2: a distributor's supply record can outlive the manufacturer's technical documentation
  (`supply_record_outlives_tech_docs`): a structural feature of fixed-length retention from different dates.
* Art. 38: the four shares add up to 100 %, and floor rounding leaves at most 3 cents undistributed
  (`fine_residue_lt_4`).

## Findings
* Art. 9 n.º 3 requires importers of instruments NOT intended for art. 2 n.º 2 a)-f) uses to "garantir que o fabricante
  cumpriu os requisitos previstos nas alíneas f), g) e h) do n.º 1 e nos n.os 2 e 3 do artigo 7.º". But art. 7 n.º 1
  and n.º 3 only bind manufacturers of instruments that ARE intended for those uses, and art. 7 n.º 1 g) refers to the
  full inscriptions of anexo III n.º 1 (accuracy class, Min, e = ..., type-examination certificate number), while the
  manufacturer of a non-regulated instrument only owes the anexo III n.º 2 inscriptions (art. 7 n.º
  2). Whether this is a defect depends on the reading. Reading A: the importer ensures only the
  listed requirements that bind the manufacturer of that instrument; no defect, but the part of the
  reference to n.º 1 f)-h) and n.º 3 has no application to a non-regulated instrument. Reading B:
  the importer must ensure every listed requirement, including inscriptions the manufacturer is not
  obliged to apply, so a manufacturer-compliant non-regulated instrument can be unimportable. The
  text does not choose between them.
  `art9n3_readings_differ`, `art9n3_readingB_exceeds_manufacturer`.

## Left out
* The substantive content of anexos I-IV and of art. 14 (conformity procedures); art. 20 n.os 1-4 (IPQ competence);
  the content of the information to be transmitted under art. 28 n.os 10-11; art. 21 of Reg. (CE) 765/2008.
-/

namespace Law.Acts.DL_43_2017.P007
open Law Date
open Law.Civil.GeralObrigacoes (addMonths addYears addMonths_mono Valid Valid.wf)

/-! ## Use categories (art. 2 n.º 2, outside the batch) -/

/-- Source: DL 43/2017 [decreto] art. 2 n.º 2 (vigor 1900-01-01). Use categories a)-g) of weighing instruments. -/
inductive Use
  | trade | charges | lawOrExpertise | clinical | pharmacy | retailPricing | other
  deriving DecidableEq, Repr

/-- Source: DL 43/2017 [decreto] art. 2 n.º 2 (vigor 1900-01-01). Regulated uses: alíneas a) to f). -/
def Use.regulated : Use → Bool
  | .other => false
  | _ => true

/-! ## Art. 7 — manufacturers -/

/-- Duties listed in art. 7 (one constructor per alínea / number). -/
inductive MfrDuty
  | essentialRequirements   -- n.º 1 a)
  | draftTechDoc            -- n.º 1 b), first part
  | conformityAssessment    -- n.º 1 b)
  | euDeclaration           -- n.º 1 b)
  | ceAndMetrologyMarking   -- n.º 1 b)
  | retainDocs10y           -- n.º 1 c)
  | seriesConformity        -- n.º 1 d)
  | sampleTesting           -- n.º 1 e)
  | identification          -- n.º 1 f)
  | annex3n1Inscriptions    -- n.º 1 g)
  | contactDetails          -- n.º 1 h)
  | ptInstructions          -- n.º 1 i)
  | correctiveAction        -- n.º 1 j)
  | informAuthorities       -- n.º 1 k)
  | provideInformation      -- n.º 1 l)
  | cooperate               -- n.º 1 m)
  | annex3n2Inscriptions    -- n.º 2
  | restrictiveSymbol       -- n.º 3
  deriving DecidableEq, Repr

/-- Facts of a placing on the market by a manufacturer. -/
structure MfrSituation where
  use : Use
  hasNonRegulatedDevice : Bool      -- n.º 3: includes / is linked to devices not for a)-f) uses
  samplingAppropriate : Bool        -- n.º 1 e): "sempre que considerado apropriado, em função dos riscos"
  suspectsNonConformity : Bool      -- n.º 1 j)
  presentsRisk : Bool               -- n.º 1 k)
  reasonedRequest : Bool            -- n.º 1 l): "mediante pedido fundamentado"
  cooperationRequested : Bool       -- n.º 1 m)
  deriving DecidableEq, Repr

/-- Source: DL 43/2017 [decreto] art. 7 (vigor 1900-01-01). Whether the manufacturer owes duty `d` in situation `s`:
n.º 1 for regulated uses (with the event triggers of e), j)-m)), n.º 2 for other uses, n.º 3 for regulated
instruments with attached non-regulated devices. -/
def mfrOwes (s : MfrSituation) : MfrDuty → Bool
  | .annex3n2Inscriptions => !s.use.regulated
  | .restrictiveSymbol => s.use.regulated && s.hasNonRegulatedDevice
  | .sampleTesting => s.use.regulated && s.samplingAppropriate
  | .correctiveAction => s.use.regulated && s.suspectsNonConformity
  | .informAuthorities => s.use.regulated && s.presentsRisk
  | .provideInformation => s.use.regulated && s.reasonedRequest
  | .cooperate => s.use.regulated && s.cooperationRequested
  | _ => s.use.regulated

/-- Source: DL 43/2017 [decreto] art. 7 n.º 1 c) (vigor 1900-01-01). Last day the manufacturer must keep the
technical documentation and the EU declaration: 10 years from placing on the market. -/
def mfrRetentionEnd (placed : Date) : Date := addYears placed 10

/-- A manufacturer of a non-regulated instrument owes only the anexo III n.º 2 inscriptions. -/
theorem nonregulated_only_annex3n2 (s : MfrSituation) (h : s.use = .other) (d : MfrDuty) :
    mfrOwes s d = true ↔ d = .annex3n2Inscriptions := by
  cases d <;> simp [mfrOwes, h, Use.regulated]

/-! ## Art. 8 — authorised representatives -/

/-- Source: DL 43/2017 [decreto] art. 8 n.º 2 (vigor 1900-01-01). Duties that cannot be delegated: art. 7 n.º 1 a)
and drafting the technical documentation of art. 7 n.º 1 b). -/
def delegable : MfrDuty → Bool
  | .essentialRequirements => false
  | .draftTechDoc => false
  | _ => true

/-- Source: DL 43/2017 [decreto] art. 8 n.º 3 (vigor 1900-01-01). Acts the mandate must at least allow: keeping
documentation available for 10 years (a)), providing information (b)), cooperating (c)). -/
def mandateMinimum : List MfrDuty := [.retainDocs10y, .provideInformation, .cooperate]

/-- Source: DL 43/2017 [decreto] art. 8 n.os 1-3 (vigor 1900-01-01). A mandate is valid when written, covers the
minimum of n.º 3 and includes no non-delegable duty. -/
def mandateValid (written : Bool) (covers : List MfrDuty) : Bool :=
  written && mandateMinimum.all (covers.contains ·) && covers.all delegable

/-- Source: DL 43/2017 [decreto] art. 8 n.º 3 a) (vigor 1900-01-01). Last day the representative keeps the
declaration and documentation available: 10 years from placing on the market. -/
def repRetentionEnd (placed : Date) : Date := addYears placed 10

/-- Art. 8 n.º 2 and n.º 3 are consistent: everything the mandate must cover may be delegated. -/
theorem mandate_minimum_is_delegable : mandateMinimum.all delegable = true := by decide

/-- A mandate that includes drafting the technical documentation is never valid. -/
theorem mandate_with_techdoc_invalid (w : Bool) (c : List MfrDuty) (h : c.contains .draftTechDoc = true) :
    mandateValid w c = false := by
  unfold mandateValid
  have : c.all delegable = false := by
    rw [List.all_eq_false]; exact ⟨.draftTechDoc, by simpa using h, by decide⟩
  simp [this]

/-! ## Art. 9 — importers -/

/-- Source: DL 43/2017 [decreto] art. 9 n.º 1 and n.º 2 e) (vigor 1900-01-01). An importer may place an instrument
on the market only if it conforms, and (regulated uses) not while it believes the essential requirements are
not met. -/
def importerMayPlace (use : Use) (conforms suspectsEssentialNonConformity : Bool) : Bool :=
  conforms && !(use.regulated && suspectsEssentialNonConformity)

/-- Source: DL 43/2017 [decreto] art. 9 n.º 2 d) (vigor 1900-01-01). Manufacturer duties an importer of a
regulated instrument must check: art. 7 f) and g). -/
def importerChecksRegulated : List MfrDuty := [.identification, .annex3n1Inscriptions]

/-- Source: DL 43/2017 [decreto] art. 9 n.º 3 (vigor 1900-01-01). Manufacturer duties named for the importer of a
non-regulated instrument: art. 7 n.º 1 f), g), h), n.º 2 and n.º 3. -/
def importerChecksNonRegulated : List MfrDuty :=
  [.identification, .annex3n1Inscriptions, .contactDetails, .annex3n2Inscriptions, .restrictiveSymbol]

/-- Source: DL 43/2017 [decreto] art. 9 n.º 3 (vigor 1900-01-01). Reading A: the importer must ensure compliance
only with those named duties that art. 7 actually imposed on the manufacturer of this instrument. -/
def importerMustEnsureA (s : MfrSituation) (d : MfrDuty) : Bool :=
  importerChecksNonRegulated.contains d && mfrOwes s d

/-- Source: DL 43/2017 [decreto] art. 9 n.º 3 (vigor 1900-01-01). Reading B: the importer must ensure every
named requirement is met by the instrument. -/
def importerMustEnsureB (d : MfrDuty) : Bool := importerChecksNonRegulated.contains d

/-- Source: DL 43/2017 [decreto] art. 9 n.º 2 m) (vigor 1900-01-01). Last day the importer keeps the documentation:
10 years from placing on the market. -/
def importerRetentionEnd (placed : Date) : Date := addYears placed 10

/-- Art. 9 n.º 2 d) only checks duties the manufacturer of a regulated instrument actually has. -/
theorem importer_check_regulated_sound (s : MfrSituation) (h : s.use.regulated = true) :
    importerChecksRegulated.all (mfrOwes s) = true := by
  simp [importerChecksRegulated, List.all, mfrOwes, h]

/-- For a non-regulated instrument, reading A collapses art. 9 n.º 3 to the anexo III n.º 2
inscriptions, while reading B also requires the anexo III n.º 1 inscriptions, contact details,
identification and the restrictive symbol. The finding depends on the reading: it exists only under
reading B, as the header says. -/
theorem art9n3_readings_differ (s : MfrSituation) (h : s.use = .other) (d : MfrDuty) :
    (importerMustEnsureA s d = true ↔ d = .annex3n2Inscriptions) ∧
    importerMustEnsureB .annex3n1Inscriptions = true := by
  refine ⟨?_, by decide⟩
  unfold importerMustEnsureA
  rw [Bool.and_eq_true, nonregulated_only_annex3n2 s h]
  constructor
  · exact fun ⟨_, e⟩ => e
  · intro e; subst e; exact ⟨by decide, rfl⟩

/-- Under reading B the importer must ensure four requirements that the manufacturer of a
non-regulated instrument does not owe under art. 7. The finding exists only under reading B; under
reading A there is no defect, as the header says. -/
theorem art9n3_readingB_exceeds_manufacturer (s : MfrSituation) (h : s.use = .other) :
    (importerChecksNonRegulated.filter (fun d => importerMustEnsureB d && !mfrOwes s d)) =
      [.identification, .annex3n1Inscriptions, .contactDetails, .restrictiveSymbol] := by
  simp [importerChecksNonRegulated, importerMustEnsureB, mfrOwes, h, Use.regulated, List.filter]

/-! ## Art. 12 — identification of economic operators -/

/-- Source: DL 43/2017 [decreto] art. 12 n.º 1 (vigor 1900-01-01). On the authority's request the operator must
identify who supplied it and/or to whom it supplied the instrument. -/
def mustIdentify (authorityRequested : Bool) (receivedFromSomeone suppliedToSomeone : Bool) : Bool :=
  authorityRequested && (receivedFromSomeone || suppliedToSomeone)

/-- Source: DL 43/2017 [decreto] art. 12 n.º 2 a)-b) (vigor 1900-01-01). Each supply record is kept 10 years from
the date the instrument was supplied to the operator (a)) or by it (b)). -/
def supplyRecordEnd (supplyDate : Date) : Date := addYears supplyDate 10

/-- Source: DL 43/2017 [decreto] art. 12 n.º 2 (vigor 1900-01-01). Whether a record of a supply on `supplyDate`
must still be kept on `today`. -/
def mustKeepRecord (supplyDate today : Date) : Bool := decide (today ≤ supplyRecordEnd supplyDate)

/-- A supply made after placing on the market keeps its record at least as long as the manufacturer's documentation
(art. 7 n.º 1 c)); strictly longer in the example. -/
theorem supply_record_outlives_tech_docs (placed supplied : Date) (hp : Valid placed) (hs : Valid supplied)
    (h : placed ≤ supplied) : mfrRetentionEnd placed ≤ supplyRecordEnd supplied :=
  addMonths_mono hp.wf hs.wf h _

example : mfrRetentionEnd ⟨2018, 3, 1⟩ < supplyRecordEnd ⟨2021, 6, 1⟩ := by decide

/-! ## Art. 20 — notification -/

/-- Source: DL 43/2017 [decreto] art. 20 n.º 5 (vigor 1900-01-01). Last day of the two-week objection window. -/
def objectionWindowEnd (notified : Date) : Date := notified.addDays 14

/-- Source: DL 43/2017 [decreto] art. 20 n.º 5 (vigor 1900-01-01). A notified body may start the activity only if
no objection was raised by the Commission or Member States within two weeks of the notification, and the window
has elapsed. -/
def mayStartActivity (notified today : Date) (objectionInWindow : Bool) : Bool :=
  !objectionInWindow && decide (objectionWindowEnd notified < today)

/-- Measures on a notification (art. 20 n.º 6). -/
inductive NotifMeasure | restrict | suspend | withdraw
  deriving DecidableEq, Repr

/-- Source: DL 43/2017 [decreto] art. 20 n.º 6 (vigor 1900-01-01). When IPAC restricted, suspended or withdrew the
accreditation, IPQ must take the measure matching the gravity (judgment input) and inform the Commission and other
Member States; otherwise no measure is triggered by this number. -/
def ipqMeasure (ipacActed : Bool) (byGravity : NotifMeasure) : Option NotifMeasure :=
  if ipacActed then some byGravity else none

/-- Source: DL 43/2017 [decreto] art. 20 n.º 7 (vigor 1900-01-01). IPQ must ensure the body's files pass to another
notified body after a restriction, suspension or withdrawal, or when the body ceased activity. -/
def mustReassignFiles (measure : Option NotifMeasure) (ceased : Bool) : Bool :=
  measure.isSome || ceased

/-- No activity can start on or before day 14 after notification, whatever happens. -/
theorem no_start_within_window (n t : Date) (o : Bool) (h : t ≤ objectionWindowEnd n) :
    mayStartActivity n t o = false := by
  unfold mayStartActivity
  have : ¬ objectionWindowEnd n < t := fun h' => Nat.lt_irrefl _ (Nat.lt_of_lt_of_le h' h)
  simp [this]

/-! ## Art. 24 — notification request -/

/-- Submission channels (art. 24 n.os 1-2). -/
inductive Channel | balcaoEmpreendedor | ipqPortal | otherLegal
  deriving DecidableEq, Repr

/-- Source: DL 43/2017 [decreto] art. 24 n.os 1-2 (vigor 1900-01-01). The request goes through the Balcão do
Empreendedor form; other legal means (e.g. the IPQ portal) only when the platforms are unavailable. -/
def channelAllowed (platformsAvailable : Bool) : Channel → Bool
  | .balcaoEmpreendedor => true
  | _ => !platformsAvailable

/-- Source: DL 43/2017 [decreto] art. 24 n.º 3 (vigor 1900-01-01). Last day for IPQ to ask IPAC for the
accreditation certificate: five days after submission. -/
def ipqRequestDeadline (submitted : Date) : Date := submitted.addDays 5

/-- Source: DL 43/2017 [decreto] art. 24 n.º 3 a)-b) (vigor 1900-01-01). The certificate must attest both
compliance with art. 22 and competence for the modules and products concerned. -/
def attestationComplete (meetsArt22 competentForModulesAndProducts : Bool) : Bool :=
  meetsArt22 && competentForModulesAndProducts

/-! ## Art. 28 — instruments presenting risks at national level -/

/-- Facts of an art. 28 procedure. -/
structure RiskCase where
  sufficientGroundsOfRisk : Bool   -- n.º 1
  nonCompliant : Bool              -- n.º 3, found in the assessment
  correctiveDeadline : Date        -- n.º 3: "prazo razoável por si fixado"
  correctiveTaken : Bool           -- n.º 8
  beyondNationalTerritory : Bool   -- n.º 6
  deriving DecidableEq, Repr

/-- Source: DL 43/2017 [decreto] art. 28 n.º 1 (vigor 1900-01-01). The authority must assess the instrument against
all relevant requirements when it has sufficient grounds to believe it presents risks. -/
def mustAssess (c : RiskCase) : Bool := c.sufficientGroundsOfRisk

/-- Source: DL 43/2017 [decreto] art. 28 n.os 3-4 (vigor 1900-01-01). On non-compliance found in the assessment, the
authority must order corrective measures within its deadline and tell the notified body. -/
def mustOrderCorrective (c : RiskCase) : Bool := mustAssess c && c.nonCompliant

/-- Source: DL 43/2017 [decreto] art. 28 n.º 6 (vigor 1900-01-01). Communication to the Commission and Member States
when the non-conformity is not limited to national territory. -/
def mustInformEU (c : RiskCase) : Bool := mustOrderCorrective c && c.beyondNationalTerritory

/-- Source: DL 43/2017 [decreto] art. 28 n.os 8-9 (vigor 1900-01-01). Provisional measures (ban, restriction,
withdrawal, recall), notified at once to the Commission and Member States, when the operator did not take the
corrective measures within the n.º 3 deadline. -/
def mustTakeProvisional (c : RiskCase) (today : Date) : Bool :=
  mustOrderCorrective c && !c.correctiveTaken && decide (c.correctiveDeadline < today)

/-- Source: DL 43/2017 [decreto] art. 28 n.º 12 (vigor 1900-01-01). The provisional measure is deemed justified if no
objection was raised within three months of receipt of the n.º 9 information. -/
def deemedJustified (received today : Date) (objection : Bool) : Bool :=
  !objection && decide (addMonths received 3 < today)

/-- Provisional measures can only follow a corrective order whose deadline has passed. -/
theorem provisional_needs_expired_order (c : RiskCase) (t : Date) (h : mustTakeProvisional c t = true) :
    mustOrderCorrective c = true ∧ c.correctiveDeadline < t := by
  unfold mustTakeProvisional at h
  simp only [Bool.and_eq_true, decide_eq_true_eq] at h
  exact ⟨h.1.1, h.2⟩

/-! ## Art. 38 — distribution of fine proceeds -/

/-- Beneficiaries of art. 38. -/
inductive Beneficiary | state | reportingEntity | asae | ipq
  deriving DecidableEq, Repr

/-- Source: DL 43/2017 [decreto] art. 38 a)-d) (vigor 1900-01-01). Percentage of the fine for each beneficiary:
State 60, entity drawing up the auto de notícia 10, ASAE 20, IPQ 10. -/
def sharePct : Beneficiary → Int
  | .state => 60
  | .reportingEntity => 10
  | .asae => 20
  | .ipq => 10

/-- Source: DL 43/2017 [decreto] art. 38 (vigor 1900-01-01). Amount (cents, floor) for a beneficiary. -/
def share (fine : Cents) (b : Beneficiary) : Cents := fine * sharePct b / 100

/-- Total distributed. -/
def distributed (fine : Cents) : Cents :=
  share fine .state + share fine .reportingEntity + share fine .asae + share fine .ipq

theorem shares_total_100 :
    sharePct .state + sharePct .reportingEntity + sharePct .asae + sharePct .ipq = 100 := by decide

/-- Floor rounding never over-distributes and leaves at most 3 cents unallocated. -/
theorem fine_residue_lt_4 (fine : Int) :
    distributed fine ≤ fine ∧ fine - distributed fine < 4 := by
  show (fine * 60 / 100 + fine * 10 / 100 + fine * 20 / 100 + fine * 10 / 100 : Int) ≤ fine ∧
    fine - (fine * 60 / 100 + fine * 10 / 100 + fine * 20 / 100 + fine * 10 / 100 : Int) < 4
  constructor <;> omega

end Law.Acts.DL_43_2017.P007
