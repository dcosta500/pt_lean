import Law.Common
import Law.Coimas.Frames

/-!
# DLR 28/2012/M (Madeira, new psychoactive substances): scope, offences, coimas, sanctions, treatment

## Articles formalized
2 (n.º 2 the 18-month suspension of sale, n.º 3 labelling), 2-A (notification of consumption by minors),
3 (the five contra-ordenações; n.º 2 sale modes), 7 (prohibition and closure of spaces, three-month cap),
9 (n.ºs 2–3 elevation by economic benefit, special attenuation), 10 (coima frames, referral to Lei 30/2000,
negligence, community work), 11 (accessory sanctions, two-year cap), 11-A (treatment), 14 (80/10/10 split of the
coimas), 15 (entry into force).

## Modelling choices and readings
* Money in cents as `Nat` (to reuse `Law.Coimas` RGCO definitions). Coimas are exact, no rounding.
* "Substance in Anexo I" (art. 2 n.º 1), "similar structure/effects to tables I and II of DL 15/93" (art. 2 n.º 2),
  "comprovativo ... da ausência de risco", "necessário para remover a ameaça" (art. 7 n.º 3), "menor em perigo"
  (art. 2-A n.º 3) are `Bool` inputs.
* Art. 3 b): the Anexo II daily maximum is a parameter: the Anexo II table is "(ver documento original)" in the DB.
  The 10-day threshold is `qty > 10 · dailyLimit` (quantity and limit in the same unit).
* Art. 10 n.º 3 refers b) to Lei 30/2000 "com as necessárias adaptações". Lei 30/2000 art. 16 (read this session)
  has two frames: n.º 1 (tables I-A … II-C) from 5000$00 to the national minimum wage (parameter), n.º 2 (I-C, III, IV)
  from 5000$00 to 30000$00. Which one fits a new substance is not stated; both are modelled. Escudos are compared
  with euros at 200,482 (DL 23/2002 art. 2, read this session), exactly, by cross-multiplication.
* Art. 10 n.º 4 makes negligence punishable without a separate maximum; RGCO art. 17 n.º 4 (read this session) then
  halves the maximum. `neg_frames_nonempty` shows every halved frame still contains its minimum.
* Art. 15 "cinco dias após a sua publicação" (publication 2012-10-25) is read as `addDays 5`; the counting
  convention is not stated in the article.

## Findings
* `literal_b_implies_a`, `readings_differ_iff_own_use`, `small_own_use_literal_harsher`,
  `lei30_n2_below_a`: depends on the reading. Art. 3 n.º 1 a) punishes «Quem produzir, detiver,
  anunciar ou publicitar, vender ou ceder, importar ou exportar qualquer substância psicoativa»
  (750–3700 € for natural persons, art. 10 n.º 1). Alínea b) punishes acquiring and holding «para
  consumo» only when «excedendo a quantidade necessária para o consumo médio e individual durante o
  período de 10 dias», and art. 10 n.º 3 sends b) to the much lighter frame of Lei 30/2000 (minimum
  5000$00 ≈ 24,94 €; under its art. 16 n.º 2 the whole frame lies below the minimum of a)).
  - «detiver» also covers holding for own use, in any quantity: every b) case is also an a) case,
    and a holder who does not exceed the 10 days is exposed to the 750 € minimum of a), so the
    threshold protects nobody;
  - b) is the special rule for holding for own use, and «detiver» only covers the other holdings:
    b) and its threshold keep their function. No defect.
  The two readings differ exactly on own-use holdings of Anexo I substances.

## Notes (not findings)
* Art. 9 n.ºs 2–3 repeat RGCO art. 18 n.ºs 2–3 word for word (only n.º 1's criteria differ): `art9_eq_rgco18`,
  `art9_atten_eq_rgco18`. Art. 11 n.º 2's two-year cap equals RGCO art. 21 n.º 2.
* The regional maxima of art. 10 n.ºs 1–2 lie below the RGCO art. 17 default maxima (`art10_within_rgco_defaults`);
  with art. 9 n.º 2 elevation the legal-person maximum of n.º 1 can reach 58 666,66 € (`art9_elevated_legal_a`).
* Frame c) (breach of a suspension) is milder than a) at both ends (`frame_c_milder`).

## Left out
Art. 2 n.ºs 1, 4 (scope list in Anexo I; power to amend the annexes by portaria); art. 2-A n.º 2 (competence),
n.º 3 (judgment, Lei 147/99); art. 7 n.º 1 (the prohibition itself; its coima is encoded); art. 9
n.º 1 (qualitative criteria); art. 11 n.º 3 (transfer of property); art. 11-A n.º 1 (voluntary
acceptance).
-/

namespace Law.Acts.DLR_28_2012_M.P007

open Law

/-! ## Art. 2: suspension of sale and labelling -/

/-- Source: DLR 28/2012/M [decreto] art. 2 n.º 2 (vigor 2017-03-09). A new substance similar to DL 15/93 tables I/II
is under precautionary suspension of sale for 18 months, lifted earlier only by a certificate of absence of risk. -/
def saleSuspended (similarToTablesIandII : Bool) (monthsSinceStart : Nat) (riskFreeCertificate : Bool) : Bool :=
  similarToTablesIandII && monthsSinceStart < 18 && !riskFreeCertificate

/-- Source: DLR 28/2012/M [decreto] art. 2 n.º 3 (vigor 2017-03-09). Products made available to the public must
identify the psychoactive constituents on the label. -/
def labellingCompliant (offeredToPublic labelIdentifiesConstituents : Bool) : Bool :=
  !offeredToPublic || labelIdentifiesConstituents

/-- After 18 months the suspension ends whatever the certificate. -/
theorem suspension_ends (s : Bool) (m : Nat) (c : Bool) (h : 18 ≤ m) : saleSuspended s m c = false := by
  unfold saleSuspended
  have : decide (m < 18) = false := by simp; omega
  simp [this]

/-! ## Art. 2-A: consumption by minors -/

inductive UseConduct | consume | acquire | holdForOwnUse
  deriving DecidableEq, Repr

/-- Who is notified. -/
structure Notifications where
  legalRepresentative : Bool
  childSupportUnit : Bool
  deriving DecidableEq, Repr

/-- Source: DLR 28/2012/M [decreto] art. 2-A n.º 1 a)–b) (vigor 2017-03-09). Consumption, acquisition or holding for
own use of an Anexo I substance by a person under 18: notify the legal representative; notify the support unit of the
health centre/hospital on reoffending or when the representative cannot be notified. -/
def minorNotifications (age : Nat) (annexI : Bool) (_c : UseConduct)
    (reoffence repUnreachable : Bool) : Notifications :=
  if age < 18 && annexI then
    ⟨!repUnreachable, reoffence || repUnreachable⟩
  else ⟨false, false⟩

/-- Someone is always notified for a minor (rule applies), and nobody for an adult. -/
theorem minor_someone_notified (age : Nat) (c : UseConduct) (r u : Bool) (h : age < 18) :
    let n := minorNotifications age true c r u
    n.legalRepresentative || n.childSupportUnit := by
  simp [minorNotifications, h]; cases u <;> simp

/-! ## Art. 3: offences -/

/-- A holding of a substance. `qty` and `dailyLimit` in the same unit; `dailyLimit` is the Anexo II maximum daily
quantity (table missing from the DB, so a parameter). -/
structure Holding where
  annexI : Bool
  forOwnUse : Bool
  qty : Nat
  dailyLimit : Nat
  deriving Repr

/-- Source: DLR 28/2012/M [decreto] art. 3 n.º 1 b) (vigor 2017-03-09). Acquiring and holding for consumption more
than the average individual consumption for 10 days (Anexo II daily maxima). -/
def art3b (h : Holding) : Bool := h.annexI && h.forOwnUse && decide (h.qty > 10 * h.dailyLimit)

/-- Source: DLR 28/2012/M [decreto] art. 3 n.º 1 a) (vigor 2017-03-09). "Quem ... detiver ... qualquer substância":
literal reading, any holding of an Anexo I substance. -/
def art3aHoldLiteral (h : Holding) : Bool := h.annexI

/-- Source: DLR 28/2012/M [decreto] art. 3 n.º 1 a) (vigor 2017-03-09). Restrictive reading: holding not for own
consumption (own-use holding left to b)). -/
def art3aHoldRestrictive (h : Holding) : Bool := h.annexI && !h.forOwnUse

/-- Trade conducts of a). Sale includes every mode of n.º 2 (street, door-to-door, exhibitions, distance/Internet). -/
inductive TradeAct | produce | advertise | sell | cede | importar | exportar
  deriving DecidableEq, Repr

inductive SaleMode | shop | street | doorToDoor | exhibition | distance
  deriving DecidableEq, Repr

/-- Source: DLR 28/2012/M [decreto] art. 3 n.º 1 a), n.º 2 (vigor 2017-03-09). Any trade act on an Anexo I substance,
whatever the sale mode, is an offence. -/
def art3aTrade (annexI : Bool) (_a : TradeAct) (_m : SaleMode) : Bool := annexI

/-- Source: DLR 28/2012/M [decreto] art. 3 n.º 1 c)–e) (vigor 2017-03-09). c) selling during a suspension of art. 2
n.º 2; d) breach of the labelling rule of art. 2 n.º 3; e) an operator of a hotel, restaurant, café, club or venue
consenting to trafficking or consumption there. -/
def art3cde (sellsWhileSuspended labellingOk operatorConsentsUse : Bool) : Bool :=
  sellsWhileSuspended || !labellingOk || operatorConsentsUse

/-- Finding that depends on the reading (with the theorems below): if «detiver» also covers holding
for own use, every b) case is an a) case. No defect if b) is the special rule for that holding. -/
theorem literal_b_implies_a (h : Holding) (hb : art3b h = true) : art3aHoldLiteral h = true := by
  simp [art3b, art3aHoldLiteral] at *; exact hb.1.1

/-- The two readings of a) differ exactly on own-use holdings of Anexo I substances, whatever the quantity. -/
theorem readings_differ_iff_own_use (h : Holding) :
    art3aHoldLiteral h ≠ art3aHoldRestrictive h ↔ (h.annexI = true ∧ h.forOwnUse = true) := by
  cases h with
  | mk a f q d => cases a <;> cases f <;> simp [art3aHoldLiteral, art3aHoldRestrictive]

/-- Below the 10-day threshold an own-use holder commits no b) offence, but under the literal reading still commits
a); under the restrictive reading, nothing. -/
theorem small_own_use_literal_harsher (h : Holding) (ha : h.annexI = true) (hu : h.forOwnUse = true)
    (hq : h.qty ≤ 10 * h.dailyLimit) :
    art3b h = false ∧ art3aHoldLiteral h = true ∧ art3aHoldRestrictive h = false := by
  simp [art3b, art3aHoldLiteral, art3aHoldRestrictive, ha, hu]; omega

/-! ## Art. 10: coima frames -/

inductive Person | natural | legal
  deriving DecidableEq, Repr

structure Frame where
  lo : Nat
  hi : Nat
  deriving DecidableEq, Repr

/-- Source: DLR 28/2012/M [decreto] art. 10 n.º 1 (vigor 2017-03-09). Art. 3 a), d), e) and art. 7 n.º 1:
natural persons 750–3700 €, legal persons 5000–44 000 €. -/
def frameADE : Person → Frame
  | .natural => ⟨75000, 370000⟩
  | .legal => ⟨500000, 4400000⟩

/-- Source: DLR 28/2012/M [decreto] art. 10 n.º 2 (vigor 2017-03-09). Art. 3 c): natural 650–3500 €,
legal 3000–30 000 €. -/
def frameC : Person → Frame
  | .natural => ⟨65000, 350000⟩
  | .legal => ⟨300000, 3000000⟩

/-- Source: Lei 30/2000 [corpo] art. 16 n.ºs 1–2 (vigor 2023-11-01). Minimum 5000$00; maximum 30000$00 (n.º 2),
in escudos. (n.º 1's maximum is the national minimum wage, a parameter.) -/
def lei30MinPTE : Nat := 5000
/-- Source: Lei 30/2000 [corpo] art. 16 n.º 2 (vigor 2023-11-01). Maximum 30000$00 for tables I-C, III, IV. -/
def lei30MaxN2PTE : Nat := 30000

/-- Source: DL 23/2002 [decreto] art. 2 (vigor 2002-02-01). Escudo amounts are euro amounts at 200,482:
`E` escudos is below `c` cents iff `E · 100000 < c · 200482`. -/
def pteBelowCents (E c : Nat) : Prop := E * 100000 < c * 200482

instance (E c : Nat) : Decidable (pteBelowCents E c) := by unfold pteBelowCents; infer_instance

inductive Offence | a | b | c | d | e | art7n1
  deriving DecidableEq, Repr

/-- Source: DLR 28/2012/M [decreto] art. 10 n.ºs 1–3 (vigor 2017-03-09). The frame of each offence; b) has none of
its own (`none`): it is punished under Lei 30/2000 "com as necessárias adaptações". -/
def frameOf : Offence → Person → Option Frame
  | .b, _ => none
  | .c, p => some (frameC p)
  | _, p => some (frameADE p)

/-- Part of the same finding, which depends on the reading of a): the minimum of Lei 30/2000
(5000$00) is below the natural-person minimum of a), and so is the whole frame of its art. 16
n.º 2. -/
theorem lei30_n2_below_a :
    pteBelowCents lei30MinPTE (frameADE .natural).lo ∧ pteBelowCents lei30MaxN2PTE (frameADE .natural).lo := by
  decide

/-- Source: DLR 28/2012/M [decreto] art. 10 n.º 4 (vigor 2017-03-09). Attempt and negligence are punishable; with
no separate maximum, RGCO art. 17 n.º 4 halves the maximum for negligence. -/
def negligentAllows (f : Frame) (c : Nat) : Prop := f.lo ≤ c ∧ Law.Coimas.n4Allows f.hi c

/-- Every halved (negligence) frame of art. 10 n.ºs 1–2 still contains its minimum. -/
theorem neg_frames_nonempty (p : Person) :
    negligentAllows (frameADE p) (frameADE p).lo ∧ negligentAllows (frameC p) (frameC p).lo := by
  cases p <;> simp [negligentAllows, Law.Coimas.n4Allows, frameADE, frameC]

/-- The regional maxima stay below the RGCO art. 17 defaults and the natural minima above the default minimum. -/
theorem art10_within_rgco_defaults :
    (frameADE .natural).hi < Law.Coimas.rgcoMaxNat ∧ (frameC .natural).hi < Law.Coimas.rgcoMaxNat ∧
    (frameADE .legal).hi < Law.Coimas.rgcoMaxLeg ∧ (frameC .legal).hi < Law.Coimas.rgcoMaxLeg ∧
    Law.Coimas.rgcoMinNat < (frameC .natural).lo := by decide

/-- Frame c) is strictly milder than a) at both ends, for both kinds of person. -/
theorem frame_c_milder (p : Person) :
    (frameC p).lo < (frameADE p).lo ∧ (frameC p).hi < (frameADE p).hi := by cases p <;> decide

/-- Source: DLR 28/2012/M [decreto] art. 10 n.º 5 (vigor 2017-03-09). A natural person may ask, within the payment
period, for the coima to be wholly or partly replaced by community work. -/
def mayRequestCommunityWork (p : Person) (daysElapsed paymentPeriod : Nat) : Bool :=
  p == .natural && decide (daysElapsed ≤ paymentPeriod)

/-! ## Art. 9: elevation and attenuation -/

/-- Source: DLR 28/2012/M [decreto] art. 9 n.º 2 (vigor 1900-01-01). With a calculable benefit `b` above the maximum
`m` and no other means to remove it, the coima may rise up to `b`, the elevation not exceeding one third of `m`. -/
def art9Allows (m b c : Nat) : Prop := c ≤ m ∨ (m < b ∧ c ≤ b ∧ 3 * c ≤ 4 * m)

/-- Source: DLR 28/2012/M [decreto] art. 9 n.º 3 (vigor 1900-01-01). Special attenuation halves both limits. -/
def art9AttenAllows (f : Frame) (c : Nat) : Prop := f.lo ≤ 2 * c ∧ 2 * c ≤ f.hi

theorem art9_eq_rgco18 (m b c : Nat) : art9Allows m b c ↔ Law.Coimas.art18Allows m b c := Iff.rfl

theorem art9_atten_eq_rgco18 (f : Frame) (c : Nat) :
    art9AttenAllows f c ↔ Law.Coimas.attenAllows f.lo f.hi c := Iff.rfl

/-- With elevation the legal-person a) maximum reaches 58 666,66 € (and no more). -/
theorem art9_elevated_legal_a (b c : Nat) (h : art9Allows (frameADE .legal).hi b c) : c ≤ 5866666 := by
  simp [art9Allows, frameADE] at h; omega

/-! ## Art. 7: prohibition and closure -/

inductive ClosureOrder | none | permanent | temporary (months : Nat)
  deriving DecidableEq, Repr

/-- Source: DLR 28/2012/M [decreto] art. 7 n.ºs 2–3 (vigor 1900-01-01). A space producing or selling Anexo I
substances is closed; if it also deals in other products it stays open, save a temporary closure of at most three
months when shown necessary to remove the threat. -/
def closureAllowed (dealsAnnexI alsoOtherProducts necessary : Bool) : ClosureOrder → Bool
  | .none => !dealsAnnexI || alsoOtherProducts
  | .permanent => dealsAnnexI && !alsoOtherProducts
  | .temporary k => dealsAnnexI && alsoOtherProducts && necessary && decide (k ≤ 3)

/-- A mixed space can never be closed permanently, nor for more than three months. -/
theorem mixed_closure_bounded (n : Bool) (o : ClosureOrder) (h : closureAllowed true true n o = true) :
    o = .none ∨ ∃ k, k ≤ 3 ∧ o = .temporary k := by
  cases o with
  | none => exact Or.inl rfl
  | permanent => simp [closureAllowed] at h
  | temporary k => simp [closureAllowed] at h; exact Or.inr ⟨k, h.2, rfl⟩

/-! ## Art. 11: accessory sanctions -/

inductive Accessory | forfeiture | activityBan | noSubsidy | noTenders | licenceSuspension
  deriving DecidableEq, Repr

/-- Source: DLR 28/2012/M [decreto] art. 11 n.ºs 1–2 (vigor 1900-01-01). Accessory sanctions b) to e) last at most two
years (24 months) from the final decision; forfeiture a) has no duration. -/
def accessoryDurationOk : Accessory → Nat → Bool
  | .forfeiture, _ => true
  | _, months => decide (months ≤ 24)

/-! ## Art. 11-A: treatment -/

/-- Source: DLR 28/2012/M [decreto] art. 11-A n.ºs 2–4 (vigor 2017-03-09). Treatment must be proposed to consumers aged
18 or more; for a minor the legal representative may ask for assistance; a private service is at the consumer's
expense. -/
def treatmentMustBeProposed (age : Nat) : Bool := decide (18 ≤ age)
/-- Source: DLR 28/2012/M [decreto] art. 11-A n.º 2 (vigor 2017-03-09). Minor, interdito or inabilitado: the
representative may ask for health-service assistance. -/
def representativeMayRequest (age : Nat) (interditoOrInabilitado : Bool) : Bool :=
  decide (age < 18) || interditoOrInabilitado
/-- Source: DLR 28/2012/M [decreto] art. 11-A n.º 4 (vigor 2017-03-09). Costs fall on the consumer iff a private
service is chosen. -/
def consumerBearsCosts (privateService : Bool) : Bool := privateService

/-- Every consumer is covered by n.º 3 (adult) or n.º 2 (minor). -/
theorem treatment_covers_all (age : Nat) (i : Bool) :
    treatmentMustBeProposed age || representativeMayRequest age i := by
  simp [treatmentMustBeProposed, representativeMayRequest]; omega

/-! ## Art. 14: distribution of the coimas -/

/-- Source: DLR 28/2012/M [decreto] art. 14 (vigor 1900-01-01). 80 % to the Region, 10 % to IASAÚDE IP-RAM,
10 % to SESARAM (milli-percent). -/
def shares : List Rate := [80000, 10000, 10000]

/-- The three shares of any coima add up exactly to the coima (in units of 10⁻⁵ cent). -/
theorem shares_exact (c : Cents) :
    scaled c 80000 + scaled c 10000 + scaled c 10000 = c * 100000 := by
  unfold scaled; omega

/-! ## Art. 15: entry into force -/

/-- Source: DLR 28/2012/M [decreto] art. 15 (vigor 1900-01-01). In force five days after publication (2012-10-25). -/
def entryIntoForce : Date := Date.addDays ⟨2012, 10, 25⟩ 5

example : entryIntoForce = ⟨2012, 10, 30⟩ := by decide

end Law.Acts.DLR_28_2012_M.P007
