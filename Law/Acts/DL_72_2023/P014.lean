import Law.Common

/-!
# DL 72/2023 (Sistema Nacional de Informação Cadastral / cadastro predial) — arts. 65, 69, 71, 75, 77,
# 78, 80, 81, 90

## Formalized
* art. 65 n.ºs 1–2: acts altering the geometry/boundaries of a cadastrado prédio — mention + plan
  requirement (area change irrelevant), the 60-day conservation deadline and the 10-day notice to DGT.
* art. 69 n.ºs 1–4: the 3 × 2 × 2 coima table (gravity × person × culpa) and the 60 % / 40 % split of
  the proceeds between DGT and the CCDR.
* art. 71 a)–d): accessory sanctions and their two-year caps (c) has no duration).
* art. 75 n.ºs 2, 4, 7, 8: purpose-limited access, public data, the 15-day cure notice and the
  immediate referral to the CNPD when personal data are involved.
* art. 77 n.ºs 1–4: which procedures are taxed, the transitional tariff (Portaria 91/2004) until the new
  portaria, the 60-day deadline for that portaria, electronic payment.
* art. 78 n.ºs 1, 4–7: the 5-year integration deadline, the conservation / systematic-execution regimes,
  the 10-year archive.
* art. 80 n.ºs 1–4: when DGT corrects geometry errors, the confinantes declaration, the 30-day decision.
* art. 81: the 90-day window for alvará holders to file the mera comunicação prévia.
* art. 90 n.º 1: entry into force 90 days after publication (DR 2023-08-23).

## Modelling choices
* Money in cents, rates in milli-percent (`Law.Common`).
* Day deadlines are given as counts of elapsed days; how they are counted (calendar or business days)
  is left to the caller, except for the statutory dates derived from art. 90, computed as calendar
  days (`Date.addDays`). Year periods are added to the calendar year (same month/day).
* Art. 90 n.º 1 "entra em vigor no prazo de 90 dias após a sua publicação" is read as: in force on the
  90th day after 2023-08-23, i.e. 2023-11-21 (`entryIntoForce_date`).
  The DB `vigor` 1900-01-01 of these fragments is a DB placeholder, not the legal date.
* Judgment inputs ("comprovadamente", "em função da gravidade da infração e da culpa") are `Bool`
  parameters.

## Theorems / notes (no findings)
* `coima_frames_nonempty`, `coima_mono_gravity`, `coima_dolo_ge_neg`, `coima_coletiva_ge_singular`:
  the table is internally consistent (every frame min ≤ max, both bounds monotone in gravity, dolo ≥
  negligence, legal person ≥ natural person).
* `muitoGrave_singular_eq_rgco`: the muito grave natural-person maxima (1 870,49 € / 3 740,98 €) are
  exactly the RGCO art. 17 n.ºs 1 and 3 defaults.
* `leve_dolo_above_muitoGrave_neg`: for a natural person, an intentional leve contravention can be fined
  more (up to 2 000 €) than a negligent muito grave one (max 1 870,49 €). A design choice, not a finding.
* `coima_split_exact`: the 60/40 split exhausts the proceeds.
* `art65_deadline_eq_art52`: the 60-day deadline of art. 65 n.º 2 coincides with art. 52 n.º 4.
* `art80_readings_differ`: art. 80 n.º 1's exclusion "que não decorra de erro imputável aos titulares
  cadastrais" can be read as qualifying only the vectorisation error (nearest antecedent) or both kinds
  of error; the readings differ exactly for an execution-operation error imputable to the owners. The
  default `art80Corrects` takes the wide reading. Note only: no rule is removed either way.
* Note (not modelled): art. 68 n.º 6 halves the bounds for attempt; halving 1 870,49 € gives a
  half-cent amount, the statute gives no rounding rule.
* Left out: art. 75 n.ºs 1, 3, 5, 6, 9 and art. 78 n.ºs 2–3 (duties / references without a decidable
  condition), the amounts of the art. 77 taxes (left to portaria).
-/

namespace Law.Acts.DL_72_2023.P014

open Law

/-! ## Art. 90 — entry into force -/

/-- Publication date of DL 72/2023 (DR n.º 163/2023, Série I de 2023-08-23). -/
def publication : Date := ⟨2023, 8, 23⟩

/-- Source: DL 72/2023 [corpo] art. 90 n.º 1 (vigor 1900-01-01). Entry into force 90 days after publication. -/
def entryIntoForce : Date := publication.addDays 90

theorem entryIntoForce_date : entryIntoForce = ⟨2023, 11, 21⟩ := by decide +kernel

/-- Add whole years to a date (same month and day). -/
def addYears (t : Date) (k : Nat) : Date := ⟨t.y + k, t.m, t.d⟩

/-! ## Art. 65 — acts altering cadastrados prédios -/

/-- An act, negócio or procedure touching a prédio. -/
structure Art65Act where
  /-- the prédio is cadastrado (inscribed in the carta cadastral) -/
  cadastrado : Bool
  /-- the act aims at or results in a change of geometry or of the position of the estremas -/
  altersGeometryOrBoundaries : Bool
  /-- the act changes the area -/
  changesArea : Bool

/-- Source: DL 72/2023 [corpo] art. 65 n.º 1 (vigor 1900-01-01). The act must mention the original prédio, carry the new-geometry plan and is subject to conservation — whether or not the area changes. -/
def art65Applies (a : Art65Act) : Bool := a.cadastrado && a.altersGeometryOrBoundaries

/-- «mesmo que não implique alteração da área»: area is irrelevant. -/
theorem art65_area_irrelevant (c g x y : Bool) :
    art65Applies ⟨c, g, x⟩ = art65Applies ⟨c, g, y⟩ := rfl

/-- Source: DL 72/2023 [corpo] art. 65 n.º 2 (vigor 1900-01-01). Maximum days, from the act/negócio, for the outorgantes to start the conservation operation. -/
def art65ConservationDays : Nat := 60

/-- Source: DL 72/2023 [corpo] art. 65 n.º 2 (vigor 1900-01-01). Days for the intervening entity to inform DGT via SNIC. -/
def art65DgtNoticeDays : Nat := 10

/-- Source: DL 72/2023 [corpo] art. 65 n.º 2 (vigor 1900-01-01). The intervening entity complies iff it warned the outorgantes, recorded the warning in the title and informed DGT within 10 days. -/
def art65EntityCompliant (warned recordedInTitle : Bool) (daysToDgtNotice : Nat) : Bool :=
  warned && recordedInTitle && decide (daysToDgtNotice ≤ art65DgtNoticeDays)

/-- Source: DL 72/2023 [corpo] art. 65 n.º 2 (vigor 1900-01-01). The outorgantes start conservation in time iff within 60 days of the act. -/
def art65OutorgantesOnTime (daysFromAct : Nat) : Bool := decide (daysFromAct ≤ art65ConservationDays)

/-- Source: DL 72/2023 [corpo] art. 52 n.º 4 (vigor 1900-01-01). The titular cadastral must start conservation within 60 days of the juridical fact. -/
def art52ConservationDays : Nat := 60

theorem art65_deadline_eq_art52 : art65ConservationDays = art52ConservationDays := rfl

/-! ## Art. 69 — coimas -/

inductive Gravity | leve | grave | muitoGrave
  deriving DecidableEq, Repr

inductive Person | singular | coletiva
  deriving DecidableEq, Repr

inductive Culpa | negligencia | dolo
  deriving DecidableEq, Repr

def Gravity.rank : Gravity → Nat
  | .leve => 0 | .grave => 1 | .muitoGrave => 2

/-- Source: DL 72/2023 [corpo] art. 69 n.º 1 a) b) (vigor 1900-01-01). Coima frames (min, max) in cents for leve contravenções.
    Source: DL 72/2023 [corpo] art. 69 n.º 2 a) b) (vigor 1900-01-01). Frames for graves.
    Source: DL 72/2023 [corpo] art. 69 n.º 3 a) b) (vigor 1900-01-01). Frames for muito graves. -/
def coimaFrame : Gravity → Person → Culpa → Cents × Cents
  | .leve,       .singular, .negligencia => (30000, 100000)
  | .leve,       .singular, .dolo        => (40000, 200000)
  | .leve,       .coletiva, .negligencia => (100000, 500000)
  | .leve,       .coletiva, .dolo        => (200000, 600000)
  | .grave,      .singular, .negligencia => (50000, 150000)
  | .grave,      .singular, .dolo        => (60000, 250000)
  | .grave,      .coletiva, .negligencia => (200000, 700000)
  | .grave,      .coletiva, .dolo        => (300000, 800000)
  | .muitoGrave, .singular, .negligencia => (80000, 187049)
  | .muitoGrave, .singular, .dolo        => (90000, 374098)
  | .muitoGrave, .coletiva, .negligencia => (300000, 900000)
  | .muitoGrave, .coletiva, .dolo        => (400000, 1000000)

/-- Source: DL 72/2023 [corpo] art. 69 n.º 1 (vigor 1900-01-01). A concrete coima is lawful iff it lies within the frame. -/
def coimaLawful (g : Gravity) (p : Person) (c : Culpa) (x : Cents) : Bool :=
  decide ((coimaFrame g p c).1 ≤ x) && decide (x ≤ (coimaFrame g p c).2)

theorem coima_frames_nonempty : ∀ g p c, (coimaFrame g p c).1 ≤ (coimaFrame g p c).2 := by
  intro g p c; cases g <;> cases p <;> cases c <;> decide

theorem coima_mono_gravity : ∀ g h p c, g.rank ≤ h.rank →
    (coimaFrame g p c).1 ≤ (coimaFrame h p c).1 ∧ (coimaFrame g p c).2 ≤ (coimaFrame h p c).2 := by
  intro g h p c; cases g <;> cases h <;> cases p <;> cases c <;> decide

theorem coima_dolo_ge_neg : ∀ g p,
    (coimaFrame g p .negligencia).1 ≤ (coimaFrame g p .dolo).1 ∧
    (coimaFrame g p .negligencia).2 ≤ (coimaFrame g p .dolo).2 := by
  intro g p; cases g <;> cases p <;> decide

theorem coima_coletiva_ge_singular : ∀ g c,
    (coimaFrame g .singular c).1 ≤ (coimaFrame g .coletiva c).1 ∧
    (coimaFrame g .singular c).2 ≤ (coimaFrame g .coletiva c).2 := by
  intro g c; cases g <;> cases c <;> decide

/-- Source: DL 433/1982 [corpo] art. 17 n.º 1 (vigor 2002-01-01). RGCO default natural-person maximum, 3 740,98 €. -/
def rgcoMaxSingular : Cents := 374098

/-- Source: DL 433/1982 [corpo] art. 17 n.º 3 (vigor 2002-01-01). RGCO default natural-person negligence maximum, 1 870,49 €. -/
def rgcoNegMaxSingular : Cents := 187049

theorem muitoGrave_singular_eq_rgco :
    (coimaFrame .muitoGrave .singular .dolo).2 = rgcoMaxSingular ∧
    (coimaFrame .muitoGrave .singular .negligencia).2 = rgcoNegMaxSingular := ⟨rfl, rfl⟩

/-- A natural person's intentional leve contravention can be fined above the ceiling for a negligent
    muito grave one: 2 000 € > 1 870,49 €. -/
theorem leve_dolo_above_muitoGrave_neg :
    coimaLawful .leve .singular .dolo 200000 = true ∧
    coimaLawful .muitoGrave .singular .negligencia 200000 = false := by decide +kernel

/-- Source: DL 72/2023 [corpo] art. 69 n.º 4 (vigor 1900-01-01). Share of the proceeds for DGT (60 %). -/
def dgtShare : Rate := 60000

/-- Source: DL 72/2023 [corpo] art. 69 n.º 4 (vigor 1900-01-01). Share for the CCDR that instructed the case (40 %). -/
def ccdrShare : Rate := 40000

theorem coima_split_exact (x : Cents) :
    scaled x dgtShare + scaled x ccdrShare = scaled x 100000 := by
  unfold scaled dgtShare ccdrShare; simp only [Cents, Rate] at *; omega

/-! ## Art. 71 — accessory sanctions -/

inductive Accessory
  | inibicao          -- a)
  | suspensaoTCP      -- b)
  | perdaObjetos      -- c)
  | proibicaoContratacao  -- d)
  deriving DecidableEq, Repr

/-- Source: DL 72/2023 [corpo] art. 71 a) b) c) d) (vigor 1900-01-01). Maximum duration in years (none for the loss of objects, which is not durational). -/
def accessoryMaxYears : Accessory → Option Nat
  | .inibicao => some 2
  | .suspensaoTCP => some 2
  | .perdaObjetos => none
  | .proibicaoContratacao => some 2

/-- Source: DL 72/2023 [corpo] art. 71 (vigor 1900-01-01). An accessory sanction may be imposed only together with a coima, justified by gravity and culpa, and within its maximum duration (in months). -/
def accessoryLawful (s : Accessory) (withCoima justifiedByGravityAndCulpa : Bool)
    (months : Nat) : Bool :=
  withCoima && justifiedByGravityAndCulpa &&
    match accessoryMaxYears s with
    | some y => decide (months ≤ 12 * y)
    | none => true

theorem accessory_cap_two_years : ∀ s y, accessoryMaxYears s = some y → y = 2 := by
  intro s y h; cases s <;> simp [accessoryMaxYears] at h <;> omega

/-! ## Art. 75 — information security -/

/-- Source: DL 72/2023 [corpo] art. 75 n.º 2 (vigor 1900-01-01). Promotores and executantes get the cadastral information needed for their operations, for that purpose only. -/
def art75UseAllowed (promotorOrExecutante neededForOperation purposeIsOperation : Bool) : Bool :=
  promotorOrExecutante && neededForOperation && purposeIsOperation

/-- Source: DL 72/2023 [corpo] art. 75 n.º 4 (vigor 1900-01-01). The characterisation data of art. 16 n.º 1 are public; other non-personal data follow Lei 26/2016 (n.º 5). -/
def art75DataPublic (isArt16n1CharacterisationData : Bool) : Bool := isArt16n1CharacterisationData

/-- Source: DL 72/2023 [corpo] art. 75 n.º 7 (vigor 1900-01-01). Days given to the acedente to cease non-compliance after DGT's notice. -/
def art75CureDays : Nat := 15

/-- Source: DL 72/2023 [corpo] art. 75 n.º 7 (vigor 1900-01-01). Access is barred iff non-compliance was notified and not ceased within 15 days. -/
def art75AccessBarred (notified ceased : Bool) (daysSinceNotice : Nat) : Bool :=
  notified && !ceased && decide (art75CureDays < daysSinceNotice)

/-- Source: DL 72/2023 [corpo] art. 75 n.º 8 (vigor 1900-01-01). Immediate referral to the CNPD for any n.º 7 case involving personal data (independent of the cure period). -/
def art75ReferToCNPD (nonCompliance personalData : Bool) : Bool := nonCompliance && personalData

theorem art75_cure_window (n : Nat) (h : n ≤ 15) : art75AccessBarred true false n = false := by
  simp [art75AccessBarred, art75CureDays]; omega

/-! ## Art. 77 — taxes -/

inductive Procedure | conservacao | meraComunicacaoPrevia | certificacaoFicha | other
  deriving DecidableEq, Repr

/-- Source: DL 72/2023 [corpo] art. 77 n.º 1 a) b) (vigor 1900-01-01). Procedures subject to a tax; Source: DL 72/2023 [corpo] art. 77 n.º 2 (vigor 1900-01-01) — certification of a ficha is charged only when requested. -/
def art77Taxed (p : Procedure) (requested : Bool) : Bool :=
  match p with
  | .conservacao | .meraComunicacaoPrevia => true
  | .certificacaoFicha => requested
  | .other => false

inductive Tariff | newPortaria | portaria91_2004
  deriving DecidableEq, Repr

/-- Source: DL 72/2023 [corpo] art. 77 n.º 3 (vigor 1900-01-01). Until the new portaria is in force, Portaria 91/2004 applies. -/
def art77Tariff (newPortariaInForce : Bool) : Tariff :=
  if newPortariaInForce then .newPortaria else .portaria91_2004

/-- Source: DL 72/2023 [corpo] art. 77 n.º 2 (vigor 1900-01-01). The portaria is due within 60 days of entry into force. -/
def art77PortariaDue : Date := entryIntoForce.addDays 60

theorem art77PortariaDue_date : art77PortariaDue = ⟨2024, 1, 20⟩ := by decide +kernel

/-- Source: DL 72/2023 [corpo] art. 77 n.º 4 (vigor 1900-01-01). Payment is valid only electronically via the Plataforma de Pagamentos da Administração Pública. -/
def art77PaymentValid (viaPlataformaPagamentos : Bool) : Bool := viaPlataformaPagamentos

/-! ## Art. 78 — prédios to integrate in the carta cadastral -/

/-- Source: DL 72/2023 [corpo] art. 78 n.º 1 (vigor 1900-01-01). Prédios ready for integration at entry into force must be inscribed within 5 years. -/
def art78IntegrationDeadline : Date := addYears entryIntoForce 5

theorem art78IntegrationDeadline_date : art78IntegrationDeadline = ⟨2028, 11, 21⟩ := by decide +kernel

inductive CGPRRegime | conservacao | execucaoSistematica
  deriving DecidableEq, Repr

/-- Source: DL 72/2023 [corpo] art. 78 n.º 4 (vigor 1900-01-01). Changes to vectorised prédios follow conservation; Source: DL 72/2023 [corpo] art. 78 n.º 5 (vigor 1900-01-01) — concelhos listed by DGT despacho for cartographic non-conformity follow systematic execution. -/
def art78Regime (listedInDgtDespacho : Bool) : CGPRRegime :=
  if listedInDgtDespacho then .execucaoSistematica else .conservacao

/-- Source: DL 72/2023 [corpo] art. 78 n.º 6 (vigor 1900-01-01). Old fichas of listed municipalities are archived for 10 years from entry into force; Source: DL 72/2023 [corpo] art. 78 n.º 7 (vigor 1900-01-01) — DGT makes them available to the municipality in the same period. -/
def art78ArchiveUntil : Date := addYears entryIntoForce 10

/-- Source: DL 72/2023 [corpo] art. 78 n.º 7 (vigor 1900-01-01). DGT must provide the archived info iff the municipality is listed, requested it under a protocol, within the archive period. -/
def art78MustProvide (listed requested protocol : Bool) (d : Date) : Bool :=
  listed && requested && protocol && decide (d ≤ art78ArchiveUntil)

/-! ## Art. 80 — correction of errors -/

/-- Source: DL 72/2023 [corpo] art. 80 n.º 1 (vigor 1900-01-01). DGT corrects a proven geometry error from an execution operation under DL 224/2007 or from CGPR vectorisation, unless imputable to the titulares (wide reading: the exclusion qualifies both kinds). -/
def art80Corrects (proven fromExecutionDL224 fromVectorisation imputableToOwners : Bool) : Bool :=
  proven && (fromExecutionDL224 || fromVectorisation) && !imputableToOwners

/-- Narrow reading: the exclusion qualifies only the vectorisation error. -/
def art80CorrectsNarrow (proven fromExecutionDL224 fromVectorisation imputableToOwners : Bool) : Bool :=
  proven && (fromExecutionDL224 || (fromVectorisation && !imputableToOwners))

theorem art80_readings_differ (p e v i : Bool) :
    art80Corrects p e v i ≠ art80CorrectsNarrow p e v i ↔ (p = true ∧ e = true ∧ i = true) := by
  cases p <;> cases e <;> cases v <;> cases i <;> decide

/-- Source: DL 72/2023 [corpo] art. 80 n.º 2 (vigor 1900-01-01). A request is complete iff it carries proof documents and, when boundaries with neighbours change, the confinantes declaration. -/
def art80RequestComplete (hasProofDocs modifiesSharedBoundaries hasConfinantesDecl : Bool) : Bool :=
  hasProofDocs && (!modifiesSharedBoundaries || hasConfinantesDecl)

/-- Source: DL 72/2023 [corpo] art. 80 n.º 3 (vigor 1900-01-01). DGT decides and notifies within 30 days of the request; Source: DL 72/2023 [corpo] art. 80 n.º 4 (vigor 1900-01-01) — a favourable decision is inscribed in the carta cadastral. -/
def art80DecisionDays : Nat := 30

def art80DecisionOnTime (daysFromRequest : Nat) : Bool := decide (daysFromRequest ≤ art80DecisionDays)

/-! ## Art. 81 — holders of RCP alvarás -/

/-- Source: DL 72/2023 [corpo] art. 81 (vigor 1900-01-01). Last day for alvará holders (RCP art. 35) to file the mera comunicação prévia of art. 21: 90 days from entry into force. -/
def art81Deadline : Date := entryIntoForce.addDays 90

theorem art81Deadline_date : art81Deadline = ⟨2024, 2, 19⟩ := by decide +kernel

/-- Source: DL 72/2023 [corpo] art. 81 (vigor 1900-01-01). An alvará holder may still work on date `d` iff the deadline has not passed or it filed the comunicação by the deadline. -/
def art81MayExercise (validAlvara : Bool) (filedOn : Option Date) (d : Date) : Bool :=
  validAlvara &&
    (decide (d ≤ art81Deadline) ||
      match filedOn with
      | some f => decide (f ≤ art81Deadline)
      | none => false)

theorem art81_barred_after_deadline (d : Date) (h : art81Deadline < d) :
    art81MayExercise true none d = false := by
  simp only [art81MayExercise]
  have : ¬ d ≤ art81Deadline := by
    intro h'; show False
    exact absurd (Nat.lt_of_lt_of_le h h') (Nat.lt_irrefl _)
  simp [this]

end Law.Acts.DL_72_2023.P014
