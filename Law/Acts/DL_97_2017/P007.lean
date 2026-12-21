import Law.Common
import Law.Prazos.Counting
import Law.Coimas.Frames

/-!
# DL 97/2017 (gas installations in buildings: execution, inspection, maintenance), batch 007

## Articles formalized
* art. 4: the list of main elements of a gas installation, with the two conditional ones (3.rd-class reducer only
  when the supply pressure exceeds 1,5 bar; floor branch only with more than one dwelling per floor); n.º 3 meters are
  part of the installation but not of its owner.
* art. 12: content of a technical complaint to DGEG; the 10-day decision period, suspended while answers or other
  diligences are pending.
* art. 13: who must attend the start-of-supply inspection; the 7-day maximum for delivering the access code.
* art. 15: defect types G / NG-1 / NG-2 and their consequences (supply barred or interrupted; repair within 60 days;
  correction only at the next intervention).
* art. 16: 60-day validity of a declaration mentioning an NG-1 defect, the "de imediato" delivery of the access code,
  supply with capped unused points when there is no G defect, no commissioning without at least one appliance.
* art. 18: complaint against an inspection within 10 dias úteis of receipt, 10 days for the EIG opinion, who bears the
  cost of DGEG's technical verification.
* art. 20: maintenance duty while supplied, only by an EI, who requests and pays (owner / usufructuary / condominium /
  tenant), 30 days for an extraordinary inspection.
* art. 21: periodic inspection every 3 years (UT iii–xii or receiving the public) or every 5 years (executed more than
  10 years ago and not remodelled), 3 months after DGEG notification, then cut-off; 6-month advance warning.
* art. 22: G defect in a periodic inspection reported to the distributor within 24 hours; resumption only after
  correction and a new approving declaration; NG-1 correction within the art. 15 n.º 3 a) period; DGEG notification
  for cut-off after the period.
* art. 25: content of the register and the 10-day period to record each act.
* art. 29: coima frames 250–3 500 € (natural) / 450–40 000 € (legal person), negligence halving both limits,
  attempt punished with the special attenuation; the list of sanctioned provisions.
* art. 31: revenue split 60 / 30 / 10 %.
* art. 33: platform operational within 12 months of publication (2017-08-10, from the DB header).
* art. 34 n.º 3, n.º 5: critical defects widened by CO concentration; inspection fees not below 50 % of the maxima.

## Modelling choices and readings
* Days are day numbers (`Nat`, e.g. `Date.toDays`). The "dias" of arts. 12, 13, 16, 18 n.º 2, 20, 22, 25 are kept as
  plain day counts: no counting regime (CC / CPA) is applied, since none is stated in these articles. Art. 18 n.º 1
  "10 dias úteis" uses `Law.Prazos.addC` over the business days of a calendar `C` (start day excluded).
* "de imediato" (art. 16 n.º 4) is read as the same day as the issue of the declaration.
* Art. 21 n.º 1: when both a) and b) apply (an old, unremodelled installation in a public building), the shorter
  period (3 years) is taken; `art21_overlap`. "executadas há mais de 10 anos" is strict, in whole years of age.
  Art. 21 n.º 4 "com seis meses de antecedência" is read as "at least six months before the due date".
* Art. 20 n.º 3: the common-parts exception is tested first, then the lease transfer, then the usufruct.
* Art. 29 n.º 2: negligence halves both limits; attempt gets "a coima aplicável à contraordenação consumada,
  especialmente atenuada", i.e. RGCO art. 18 n.º 3 (read in this session: both limits halved, `Law.Coimas.attenAllows`).
  So the two frames coincide (`attempt_frame_eq_negligence`).
* Art. 15 n.º 4 (DGEG list within 60 days of entry into force) is a one-off administrative task, not modelled.
  Art. 33 is spent (deadline 2018-08-10, `art33_deadline`). Art. 34 n.ºs 1, 2, 4 only keep old forms and procedures
  in use until the platform exists: not modelled. Arts. 25 n.ºs 3–6 and 31 n.ºs 1–2 are organisational.

## Findings
* `art13_vs_art16_code_delivery`: depends on the reading. Art. 13 n.º 4 (vigor 2018-01-01) has the
  EIG deliver the access code to the declaration to the art. 17 entities «no prazo máximo de sete
  dias»; art. 16 n.º 4 has the access code to the inspection declaration «disponibilizado, de
  imediato» to the same entities.
  - both rules set the time of the same act: a delivery 1 to 7 days late complies with art. 13 and
    breaches art. 16, and only art. 16 is sanctioned (art. 29 n.º 1 c); `art29_covers_16_not_13`);
  - art. 13 n.º 4 is the special rule for the inspection that starts the supply, or its seven days
    are the outer limit of «de imediato» and count from the inspection: one time limit applies to
    each case. No defect.
* `art21_remodelled_never_due`: depends on the reading. Art. 21 n.º 1 says «Todas as instalações de
  gás abastecidas [...] devem ser submetidas a inspeção periódica, de acordo com a seguinte
  periodicidade», but b) only covers those «executadas há mais de 10 anos e que não tenham sido
  objeto de remodelação». No number of the article says when the count restarts.
  - b) leaves out for good an installation that was ever remodelled: outside a) it has no
    periodicity, however old, against the «Todas» of n.º 1;
  - the remodelling restarts the 10 years, and the inspection is due again after them; or «Todas»
    only introduces the cases of a) and b). No defect. No theorem encodes this reading.

## Notes
* Art. 29 n.º 1 c) sanctions the EIG for art. 20 n.º 2, whose duty (maintenance by an EI, following the norms) is not
  addressed to the EIG; breaches of art. 20 n.º 2 by owners or EIs are not on the list. Kept as a note.
* All four art. 29 limits lie within the RGCO art. 17 defaults (`art29_within_rgco_defaults`).

## Left out
No whole article; the paragraphs that are not modelled are listed in the readings above.
-/

namespace Law.Acts.DL_97_2017.P007

open Law.Prazos

/-! ## Art. 4 — main elements -/

inductive Element
  | valvulaCorteGeral | redutor3Classe | limitadorPressao | reguladorPressao | colunaMontante
  | derivacaoPiso | derivacaoFogo | dispositivosCorte | instrumentosMedicao
  deriving DecidableEq, Repr

/-- Building data relevant to art. 4. Pressure in millibar (1,5 bar = 1 500 mbar). -/
structure Building where
  supplyPressureMbar : Nat
  dwellingsPerFloor : Nat
  /-- "Limitador de pressão, quando aplicável": applicability is left to the technical norms. -/
  limiterApplicable : Bool

/-- Source: DL 97/2017 [corpo] art. 4 n.º 1 (vigor 1900-01-01). Main elements of a gas installation; b) only if the
supply pressure is "superior a 1,5 bar", c) "quando aplicável", the floor branch of f) only with "mais de um fogo por
piso". (n.º 2 adds whatever the norms for the building type require: not enumerated.) -/
def mainElements (b : Building) : List Element :=
  [Element.valvulaCorteGeral] ++
  (if 1500 < b.supplyPressureMbar then [Element.redutor3Classe] else []) ++
  (if b.limiterApplicable then [Element.limitadorPressao] else []) ++
  [Element.reguladorPressao, Element.colunaMontante] ++
  (if 1 < b.dwellingsPerFloor then [Element.derivacaoPiso] else []) ++
  [Element.derivacaoFogo, Element.dispositivosCorte, Element.instrumentosMedicao]

/-- Source: DL 97/2017 [corpo] art. 4 n.º 3 (vigor 1900-01-01). Meters belong to the installation but not to its owner. -/
def ownedByInstallationOwner : Element → Bool
  | .instrumentosMedicao => false
  | _ => true

theorem redutor_iff (b : Building) :
    Element.redutor3Classe ∈ mainElements b ↔ 1500 < b.supplyPressureMbar := by
  unfold mainElements
  by_cases h1 : 1500 < b.supplyPressureMbar <;> by_cases h2 : b.limiterApplicable = true <;>
    by_cases h3 : 1 < b.dwellingsPerFloor <;> simp [h1, h2, h3]

/-- At exactly 1,5 bar no 3.rd-class reducer is required ("superior a"). -/
theorem no_redutor_at_1_5_bar (b : Building) (h : b.supplyPressureMbar = 1500) :
    Element.redutor3Classe ∉ mainElements b := by
  rw [redutor_iff]; omega

/-! ## Art. 12 — technical complaints to DGEG -/

/-- Source: DL 97/2017 [corpo] art. 12 n.º 1 (vigor 1900-01-01). A complaint must identify complainant, respondent and
installation (a) and describe the grounds (b). -/
def art12ComplaintComplete (identifies describes : Bool) : Bool := identifies && describes

/-- Source: DL 97/2017 [corpo] art. 12 n.ºs 2–3 (vigor 1900-01-01). DGEG decides within 10 days of the complaint,
the period being suspended for the `suspended` days in which answers of notified entities or other diligences are
pending. -/
def art12DecisionDeadline (filed suspended : Nat) : Nat := filed + 10 + suspended

/-! ## Art. 13 — inspection for the start of supply -/

structure Attendance where
  byEIG : Bool
  technicianEI : Bool
  distributorRep : Bool
  designer : Bool

/-- Source: DL 97/2017 [corpo] art. 13 n.º 2 (vigor 2018-01-01). Performed by an EIG with the EI's gas technician
present; the distributor's representative if the supply service has been contracted; the designer "sempre que
possível" (a judgment input). -/
def art13AttendanceOk (serviceContracted designerPossible : Bool) (a : Attendance) : Bool :=
  a.byEIG && a.technicianEI && (!serviceContracted || a.distributorRep) && (!designerPossible || a.designer)

/-- Source: DL 97/2017 [corpo] art. 13 n.º 4 (vigor 2018-01-01). Access code delivered to the art. 17 entities "no
prazo máximo de sete dias". -/
def art13CodeOnTime (issued delivered : Nat) : Bool := issued ≤ delivered && delivered ≤ issued + 7

/-! ## Art. 15 — defects -/

inductive Defect | G | NG1 | NG2
  deriving DecidableEq, Repr

/-- Source: DL 97/2017 [corpo] art. 15 n.ºs 2–3 (vigor 1900-01-01). A G defect prevents the start of supply or forces
its immediate interruption; NG defects do not. -/
def supplyPermitted : Defect → Bool
  | .G => false
  | _ => true

/-- Source: DL 97/2017 [corpo] art. 15 n.º 3 (vigor 1900-01-01). NG-1: repair within at most 60 days; NG-2: correction
only advisable at the next intervention (no deadline); G: no repair period, supply is barred. -/
def repairDays : Defect → Option Nat
  | .NG1 => some 60
  | _ => none

/-! ## Art. 16 — inspection declaration -/

/-- Source: DL 97/2017 [corpo] art. 16 n.º 3 (vigor 1900-01-01). With an NG-1 defect the declaration is valid only 60
days from its availability and lapses then; otherwise no expiry is set by this article. -/
def art16ValidUntil (defects : List Defect) (madeAvailable : Nat) : Option Nat :=
  if Defect.NG1 ∈ defects then some (madeAvailable + 60) else none

/-- Source: DL 97/2017 [corpo] art. 16 n.º 4 (vigor 1900-01-01). The access code is made available "de imediato"
(read: the same day). -/
def art16CodeOnTime (issued delivered : Nat) : Bool := delivered == issued

/-- Source: DL 97/2017 [corpo] art. 16 n.ºs 2, 5, 7 (vigor 1900-01-01). Supply may start only with no G defect, with
every unused supply point capped, and with at least one appliance installed and ready. -/
def art16MaySupply (defects : List Defect) (unusedPoints allCapped : Bool) (appliancesReady : Nat) : Bool :=
  decide (Defect.G ∉ defects) && (!unusedPoints || allCapped) && decide (0 < appliancesReady)

/-- Source: DL 97/2017 [corpo] art. 16 n.º 6 (vigor 1900-01-01). With capped points, the declaration must say that an
EI must install the appliance, plus an inspection if the appliance produces hot water. -/
def art16NeedsInspectionLater (cappedPoints hotWater : Bool) : Bool := cappedPoints && hotWater

/-- The NG-1 validity of a declaration made available on the inspection day ends exactly when the repair period of
art. 15 n.º 3 a) (and art. 22 n.º 4) does. -/
theorem ng1_validity_matches_repair (ds : List Defect) (d : Nat) (h : Defect.NG1 ∈ ds) :
    art16ValidUntil ds d = (repairDays .NG1).map (d + ·) := by
  simp [art16ValidUntil, repairDays, h]

/-- Finding that depends on the reading: if both rules set the time of the same act, every delivery
1–7 days after issue meets art. 13 n.º 4 and breaches art. 16 n.º 4. No defect if art. 13 n.º 4 is
special for the start of the supply, or is the outer limit of «de imediato». -/
theorem art13_vs_art16_code_delivery (i k : Nat) (h1 : 1 ≤ k) (h2 : k ≤ 7) :
    art13CodeOnTime i (i + k) = true ∧ art16CodeOnTime i (i + k) = false := by
  simp [art13CodeOnTime, art16CodeOnTime]; omega

/-! ## Art. 18 — complaints against inspections -/

/-- Source: DL 97/2017 [corpo] art. 18 n.º 1 (vigor 1900-01-01). Written complaint to the EIG within 10 dias úteis of
receipt of the declaration (business days of calendar `C`, start day excluded). -/
def art18ComplaintOnTime (C : Cal) (received filed : Nat) : Bool :=
  received ≤ filed && filed ≤ addC C.biz received 10

/-- Source: DL 97/2017 [corpo] art. 18 n.º 2 (vigor 1900-01-01). The EIG gives its opinion within 10 days and submits
it to DGEG. -/
def art18EIGOpinionDeadline (filed : Nat) : Nat := filed + 10

inductive CostBearer | EIG | reclamante
  deriving DecidableEq, Repr

/-- Source: DL 97/2017 [corpo] art. 18 n.ºs 3–5 (vigor 1900-01-01). Cost of a DGEG technical verification: the EIG if
the decision favours the complainant, the complainant if it favours the EIG; none without verification. -/
def art18VerificationCost (verified favoursComplainant : Bool) : Option CostBearer :=
  if !verified then none else if favoursComplainant then some .EIG else some .reclamante

/-- The 10 business days always give at least 10 calendar days, whatever the calendar. -/
theorem art18_window_ge_10 (C : Cal) (r : Nat) : art18ComplaintOnTime C r (r + 10) = true := by
  have := addC_ge C.biz r 10
  simp [art18ComplaintOnTime]; omega

/-! ## Art. 20 — maintenance -/

inductive Payer | owner | usufructuary | condominium | tenant
  deriving DecidableEq, Repr

/-- Source: DL 97/2017 [corpo] art. 20 n.ºs 1–2 (vigor 2018-01-01). Maintenance is due while the installation is
supplied and must be performed by an EI. -/
def art20MaintenanceLawful (supplied byEI : Bool) : Bool := !supplied || byEI

/-- Source: DL 97/2017 [corpo] art. 20 n.º 3 (vigor 2018-01-01). Who requests and pays for maintenance. -/
def art20Payer (commonParts leasedWithTransfer usufructExists : Bool) : Payer :=
  if commonParts then .condominium
  else if leasedWithTransfer then .tenant
  else if usufructExists then .usufructuary
  else .owner

/-- Source: DL 97/2017 [corpo] art. 20 n.º 4 (vigor 2018-01-01). An extraordinary inspection resulting from a
maintenance intervention is due within 30 days of it. -/
def art20ExtraordinaryDeadline (intervention : Nat) : Nat := intervention + 30

/-! ## Art. 21 — periodic inspection -/

structure Installation where
  /-- UT iii–xii, or not classified but receiving the public. -/
  publicUse : Bool
  ageYears : Nat
  remodelled : Bool

/-- Source: DL 97/2017 [corpo] art. 21 n.º 1 (vigor 2018-08-26). Periodicity in years: 3 for a), 5 for b) (executed
more than 10 years ago, never remodelled); `none` = no periodicity stated. When both apply the shorter one is used. -/
def art21Period (i : Installation) : Option Nat :=
  if i.publicUse then some 3
  else if 10 < i.ageYears && !i.remodelled then some 5
  else none

/-- Source: DL 97/2017 [corpo] art. 21 n.ºs 2–3 (vigor 2018-08-26). After DGEG's notification the owner has three
months; if the inspection is still not done the distributor cuts the supply (after prior notice). -/
def art21CutOff (notified today : Date) (inspected : Bool) : Bool :=
  !inspected && decide (addMonths notified 3 < today)

/-- Source: DL 97/2017 [corpo] art. 21 n.º 4 (vigor 2018-08-26). DGEG's warning must come six months before the date
the inspection becomes due. -/
def art21WarningTimely (warning due : Date) : Bool := decide (addMonths warning 6 ≤ due)

/-- An old, unremodelled installation in a public building falls under both a) and b). -/
theorem art21_overlap (a : Nat) (h : 10 < a) :
    art21Period ⟨true, a, false⟩ = some 3 ∧ (10 < a && !false) = true := by
  simp [art21Period]; omega

/-- Finding that depends on the reading: if b) leaves out for good an installation that was ever
remodelled, outside a) it is never due, whatever its age. No defect if the remodelling restarts the
10 years, or if «Todas» only introduces the cases of a) and b). -/
theorem art21_remodelled_never_due (a : Nat) : art21Period ⟨false, a, true⟩ = none := by
  simp [art21Period]

/-- Outside a), nothing is due in the first 10 years. -/
theorem art21_new_private_none (a : Nat) (r : Bool) (h : a ≤ 10) : art21Period ⟨false, a, r⟩ = none := by
  simp [art21Period]; omega

/-! ## Art. 22 — periodic inspections: consequences -/

/-- Source: DL 97/2017 [corpo] art. 22 n.º 2 (vigor 1900-01-01). With a G defect the EIG informs the distributor at
once, delivering the declaration within at most 24 hours (times in hours). -/
def art22GReportOnTime (detectedHour sentHour : Nat) : Bool :=
  detectedHour ≤ sentHour && sentHour ≤ detectedHour + 24

/-- Source: DL 97/2017 [corpo] art. 22 n.º 3 (vigor 1900-01-01). Supply resumes only after corrections and a new
declaration stating approval. -/
def art22MayResume (corrected newApproval : Bool) : Bool := corrected && newApproval

/-- Source: DL 97/2017 [corpo] art. 22 n.ºs 4–5 (vigor 1900-01-01). NG-1: correction within the art. 15 n.º 3 a) period
(60 days from the inspection); once it has run out with no new declaration known to DGEG, DGEG notifies the
distributor so that it may cut the supply. -/
def art22DGEGNotifies (inspection today : Nat) (newDeclarationKnown : Bool) : Bool :=
  match repairDays .NG1 with
  | some n => !newDeclarationKnown && decide (inspection + n < today)
  | none => false

/-! ## Art. 25 — register -/

/-- Source: DL 97/2017 [corpo] art. 25 n.º 2 (vigor 1900-01-01). Designers, EIs and EIGs record each act in the
register within 10 days of performing it. -/
def art25RecordOnTime (act recorded : Nat) : Bool := act ≤ recorded && recorded ≤ act + 10

/-! ## Art. 29 — coimas -/

inductive Person | singular | coletiva
  deriving DecidableEq, Repr

/-- Source: DL 97/2017 [corpo] art. 29 n.º 1 (vigor 2023-02-11). Frame in cents: 250–3 500 € natural persons,
450–40 000 € legal persons. -/
def art29Frame : Person → Nat × Nat
  | .singular => (25000, 350000)
  | .coletiva => (45000, 4000000)

inductive Culpa | dolo | negligencia | tentativa
  deriving DecidableEq, Repr

/-- Source: DL 97/2017 [corpo] art. 29 n.º 2 (vigor 2023-02-11). Negligence halves both limits; attempt gets the
consummated frame specially attenuated (RGCO art. 18 n.º 3: both limits halved). -/
def art29Allows (p : Person) (k : Culpa) (c : Nat) : Prop :=
  let (lo, hi) := art29Frame p
  match k with
  | .dolo => lo ≤ c ∧ c ≤ hi
  | .negligencia => lo ≤ 2 * c ∧ 2 * c ≤ hi
  | .tentativa => Law.Coimas.attenAllows lo hi c

/-- Source: DL 97/2017 [corpo] art. 29 n.º 1 a)–e) (vigor 2023-02-11). Sanctioned provisions as (article, número);
número 0 = the whole article. -/
def art29Covered : List (Nat × Nat) :=
  [(3, 0), (5, 1), (5, 2), (5, 3), (5, 5), (8, 0), (9, 2), (9, 3), (9, 6),
   (11, 1), (11, 2),
   (14, 0), (16, 0), (18, 2), (20, 2),
   (25, 2), (25, 5),
   (21, 5), (23, 5)]

theorem art29_covers_16_not_13 : (16, 0) ∈ art29Covered ∧ (13, 0) ∉ art29Covered ∧ (13, 4) ∉ art29Covered := by
  decide

theorem attempt_frame_eq_negligence (p : Person) (c : Nat) :
    art29Allows p .tentativa c ↔ art29Allows p .negligencia c := by
  cases p <;> simp [art29Allows, Law.Coimas.attenAllows]

/-- Negligence and attempt frames are never empty (all four limits are even). -/
theorem negligence_frame_nonempty (p : Person) : ∃ c, art29Allows p .negligencia c := by
  cases p
  · exact ⟨12500, by simp [art29Allows, art29Frame]⟩
  · exact ⟨22500, by simp [art29Allows, art29Frame]⟩

theorem art29_within_rgco_defaults :
    Law.Coimas.rgcoMinNat ≤ (art29Frame .singular).1 ∧ (art29Frame .singular).2 ≤ Law.Coimas.rgcoMaxNat ∧
    (art29Frame .coletiva).2 ≤ Law.Coimas.rgcoMaxLeg ∧
    (art29Frame .singular).2 / 2 ≤ Law.Coimas.rgcoNegMaxNat ∧
    (art29Frame .coletiva).2 / 2 ≤ Law.Coimas.rgcoNegMaxLeg := by
  decide

/-! ## Art. 31 — destination of coima revenue -/

/-- Source: DL 97/2017 [corpo] art. 31 n.º 3 (vigor 1900-01-01). Shares in milli-percent: 60 % State, 30 % the entity
applying the coima, 10 % the entity drawing up the auto. -/
def art31Shares : Rate × Rate × Rate := (60000, 30000, 10000)

theorem art31_shares_total : art31Shares.1 + art31Shares.2.1 + art31Shares.2.2 = 100000 := by decide

/-! ## Art. 33 — electronic platform -/

/-- Source: DL 97/2017 [corpo] art. 33 (vigor 1900-01-01). Platform created and operational within 12 months of
publication (2017-08-10, DB header). -/
def art33Deadline : Date := addMonths ⟨2017, 8, 10⟩ 12

theorem art33_deadline : art33Deadline = ⟨2018, 8, 10⟩ := by decide

/-! ## Art. 34 — transitional rules -/

/-- Source: DL 97/2017 [corpo] art. 34 n.º 3 (vigor 1900-01-01). Until the art. 15 n.º 4 list exists, critical defects
are those of the old Portaria plus CO concentrations above the threshold of the procedure used by the inspector. -/
def art34CriticalDefect (portariaCritical coAboveThreshold : Bool) : Bool := portariaCritical || coAboveThreshold

/-- Source: DL 97/2017 [corpo] art. 34 n.º 5 (vigor 1900-01-01). Inspection fees may not be below 50 % of the maxima
of Despacho 179/2006 (a parameter, cents). -/
def art34FeeAllowed (maxFee fee : Nat) : Prop := maxFee ≤ 2 * fee

end Law.Acts.DL_97_2017.P007
