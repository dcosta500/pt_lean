import Law.Common
import Law.Prazos.Counting

/-!
# Regulamento da CMVM 8/2018 (PRIIPs: DIF notifications, investor information, reporting), batch 007

## Articles formalized
* 5: prior notification of the DIF (Anexo 1) and its two deadlines (n.º 7: ≤ 2 business days after prospectus
  approval for public offers with a CMVM-approved prospectus; otherwise ≥ 2 business days before the DIF
  publication date), other language versions (Anexo 2, ≥ 2 business days before availability), start / cessation
  of marketing by an entity not named in the notification (Anexo 3, within 2 business days), the producer as
  alternative sender (n.º 4) and the discharging single communication (n.º 5).
* 8: when a revision of the DIF must be notified (significant change per art. 9 n.º 2, or an Anexo 4 field that
  differs from Anexo 1) and its deadline (≥ 2 business days before the publication date).
* 9: significance (n.º 2 a)–e)), who must be told (investors, or clients with a pending order), content
  (n.º 3), deadline (≤ 5 business days after publication of the revised DIF, n.º 4), and the optional single
  communication during the subscription period (n.º 5: before 0h GMT of the 2nd business day before the
  irrevocability period).
* 11: reporting regimes (n.º 1 results, n.º 2 quarterly, n.º 3 semi-annual Anexo 6, n.º 4 platforms Anexo 7,
  n.º 5 unlisted derivatives Anexo 8), reference dates and the 15-business-day deadline, nil returns (n.º 7),
  single communication (n.º 8).
* 12: market disclosure items a)–e) for public offers, 5 business days after occurrence/knowledge, one month
  after extinction for e).
* 13: retention periods (5 years after the end of the client relationship / after the operation; producer at
  least 1 year after extinction).
* 19, 21: entry into force (30 days after publication on 2018-12-21 → 2019-01-20) and the 60-day transitional
  deadline (→ 2019-03-21) with the reference-date window of n.º 1 b) and the latest-version rule of n.º 2.

## Modelling choices and readings
* Days are `Date.toDays` numbers; business days use `Law.Prazos.addC C.biz` over a calendar `C`
  (`Law.Prazos.pt` for concrete dates). "Within k business days after e" = sent ≤ `addC C.biz e k`.
* "Com antecedência mínima de k dias úteis relativamente a D" counts back from D, which is excluded:
  there are k business days from the day of sending, which counts, to the eve of D, that is
  `addC C.biz (sent - 1) k < D`. A stricter reading (k full business days strictly between) is not
  used. Art. 9 n.º 5 ("até às 0 horas (GMT) do segundo dia útil anterior") is encoded as
  `addC C.biz sent 2 < start`: two business days must lie strictly between sending and the start of
  the irrevocability period (`art9_single_stricter`: it implies the art. 8-style 2-day antecedência,
  not conversely).
* "Um mês" (12 n.º 2) and "anos" (13) use `Law.Prazos.addMonths` (corresponding day or end of month); the year
  of art. 21 / 19 counts calendar days with the start day excluded.
* Judgment inputs (significant change under the Delegated Regulation criteria, whether a communication "se
  considere feita") are `Bool` inputs.
* 12 n.º 2 "após a ocorrência ou conhecimento do facto": the trigger is a single input day (the later of the two
  is the natural reading; `art12_deadline_mono` shows a later trigger never shortens the period).

## Findings
* `art11_platform_exempt_offplatform` — art. 11 n.º 4: «Aos intermediários financeiros que disponibilizem
  plataformas de negociação eletrónica não se aplica o disposto nos números anteriores». The exemption is
  worded by entity, not by activity: read literally, an intermediary that runs a platform and is also the sole
  commercialiser (and producer) of a PRIIP sold by public offer off the platform owes neither the n.º 1 result
  report nor the n.º 2/3 reports for it, and its Anexo 7 report only covers PRIIPs traded on the platform; so no
  report on that PRIIP reaches the CMVM. Depends on the literal (entity-wide) reading; a purposive reading that
  limits the exemption to platform activity removes the gap.

## Notes (not findings)
* 9 n.º 5 is optional ("pode"): if a revised DIF is published so late that the single communication deadline
  has passed, the individual communications of n.º 4 remain due, so there is no conflict.
* 11 n.º 5 disapplies "os números anteriores" including n.º 4, but the two scopes are disjoint anyway
  (n.º 5 covers PRIIPs not marketed on platforms).
* 19 is spent (deadline 2019-03-21) but is encoded as stated.

## Left out
* The content of Anexos 1–8, the substantive criteria of the Regulamento Delegado DIF (inputs), 11
  n.º 9 (CMVM may publish) and 11 n.º 6 / 5 n.º 1 (file format), 13 "normas mais exigentes" (a floor only).
-/

namespace Law.Acts.Regulamento_da_CMVM_8_2018.P007

open Law Law.Prazos

/-! ## Art. 5 — prior notification of the DIF and marketing changes -/

/-- The communications of art. 5. -/
inductive Art5Comm
  | priorNotification      -- n.º 1 / n.º 7 (Anexo 1)
  | otherLanguage          -- n.º 2 (Anexo 2)
  | startMarketing         -- n.º 3 a) (Anexo 3)
  | ceaseMarketing         -- n.º 3 b) (Anexo 3)
  deriving DecidableEq, Repr

/-- Source: Regulamento da CMVM 8/2018 [decreto] art. 5 n.º 1 (vigor 2025-04-18). Annex of the file for each
art. 5 communication (n.º 1: Anexo 1, n.º 2: Anexo 2, n.º 3: Anexo 3). -/
def art5Annex : Art5Comm → Nat
  | .priorNotification => 1
  | .otherLanguage => 2
  | .startMarketing => 3
  | .ceaseMarketing => 3

/-- Facts relevant to the art. 5 deadlines (days are `Date.toDays` numbers). -/
structure Art5Facts where
  /-- PRIIP marketed by public offer with a prospectus approved by the CMVM (n.º 7, first branch). -/
  publicOfferCmvmProspectus : Bool
  /-- Approval date of the prospectus. -/
  prospectusApproval : Nat
  /-- Date indicated as the date of disclosure of the DIF on the producer's website. -/
  difPublication : Nat
  /-- Date from which the other language version is made available in Portugal (n.º 2). -/
  languageAvailability : Nat
  /-- Date the entity started / ceased marketing (n.º 3). -/
  marketingEvent : Nat

/-- Whether a file sent on day `sent` meets the deadline of the given communication: n.º 7 (≤ 2
business days after prospectus approval for public offers with a CMVM-approved prospectus, otherwise
≥ 2 business days before the DIF publication date), n.º 2 (≥ 2 business days before availability),
n.º 3 (within the 2 following business days). The days «de antecedência» count back.

Source: Regulamento da CMVM 8/2018 [decreto] art. 5 n.º 1, n.º 2, n.º 3, n.º 7 (vigor 2025-04-18);
DL 4/2015 [anexo] art. 87 b), c) (vigor 1900-01-01). -/
def art5Timely (C : Cal) (f : Art5Facts) (sent : Nat) : Art5Comm → Bool
  | .priorNotification =>
      if f.publicOfferCmvmProspectus then
        decide (f.prospectusApproval ≤ sent) && decide (sent ≤ addC C.biz f.prospectusApproval 2)
      else decide (addC C.biz (sent - 1) 2 < f.difPublication)
  | .otherLanguage => decide (addC C.biz (sent - 1) 2 < f.languageAvailability)
  | .startMarketing | .ceaseMarketing =>
      decide (f.marketingEvent ≤ sent) && decide (sent ≤ addC C.biz f.marketingEvent 2)

/-- Source: Regulamento da CMVM 8/2018 [decreto] art. 5 n.º 3 (vigor 2025-04-18). The n.º 3 duty arises for an
entity not named in the prior notification that starts marketing, or for any entity that ceases marketing after
the prior notification. -/
def art5n3Duty (namedInNotification startsMarketing ceasesAfterNotification : Bool) : Bool :=
  (!namedInNotification && startsMarketing) || ceasesAfterNotification

/-- Source: Regulamento da CMVM 8/2018 [decreto] art. 5 n.º 4, n.º 5 (vigor 2025-04-18). An entity's n.º 3 duty is
met by its own timely communication, by the producer's (n.º 4), or by a single communication of another entity
that is considered made for it (n.º 5). -/
def art5n3Met (dutyArises ownTimely producerTimely singleCommCovers : Bool) : Bool :=
  !dutyArises || ownTimely || producerTimely || singleCommCovers

/-! ## Art. 9 — significance and communication to retail investors -/

/-- The five significance criteria of art. 9 n.º 2 (each a judgment on the Delegated Regulation criteria). -/
structure Significance where
  /-- a) events of art. 15 n.º 2 b) and c) of the Regulamento Delegado DIF. -/
  art15Event : Bool
  /-- b) inclusion / change / deletion of references to art. 3 n.º 2 information. -/
  art3n2Ref : Bool
  /-- c) inclusion / change / deletion of cost information (art. 5 n.º 2-3). -/
  costInfo : Bool
  /-- d) inclusion / change / deletion of art. 4 information. -/
  art4Info : Bool
  /-- e) change of art. 2 n.º 2 information. -/
  art2n2Change : Bool

/-- Source: Regulamento da CMVM 8/2018 [decreto] art. 9 n.º 2 (vigor 1900-01-01). A change is significant iff
any of a)–e) applies. -/
def Significance.significant (s : Significance) : Bool :=
  s.art15Event || s.art3n2Ref || s.costInfo || s.art4Info || s.art2n2Change

/-- Source: Regulamento da CMVM 8/2018 [decreto] art. 9 n.º 1 (vigor 1900-01-01). A client must receive the
individual communication iff the revision introduced a significant change and the client invested in the PRIIP
or, during an ongoing investment process, transmitted an order. -/
def art9MustInform (s : Significance) (invested orderTransmitted : Bool) : Bool :=
  s.significant && (invested || orderTransmitted)

/-- Source: Regulamento da CMVM 8/2018 [decreto] art. 9 n.º 3 (vigor 1900-01-01). Content of the communication:
identifies the changes (a), where/how to consult the revised DIF (b), and client rights if applicable (c). -/
def art9ContentOk (identifiesChanges refersConsultation rightsApplicable refersRights : Bool) : Bool :=
  identifiesChanges && refersConsultation && (!rightsApplicable || refersRights)

/-- Source: Regulamento da CMVM 8/2018 [decreto] art. 9 n.º 4 (vigor 1900-01-01). On a durable medium, as soon as
possible and at the latest 5 business days after publication of the revised DIF on the producer's website. -/
def art9Timely (C : Cal) (durable : Bool) (published sent : Nat) : Bool :=
  durable && decide (published ≤ sent) && decide (sent ≤ addC C.biz published 5)

/-- Source: Regulamento da CMVM 8/2018 [decreto] art. 9 n.º 5 (vigor 1900-01-01). When more than one
communication is due during the subscription period, a single one may be sent, by 0h GMT of the second business
day before the start of the irrevocability period: two business days must lie strictly between sending and
`irrevocStart`. -/
def art9SingleTimely (C : Cal) (communicationsDue : Nat) (inSubscriptionPeriod : Bool)
    (sent irrevocStart : Nat) : Bool :=
  decide (2 ≤ communicationsDue) && inSubscriptionPeriod && decide (addC C.biz sent 2 < irrevocStart)

/-! ## Art. 8 — notification of revisions to the CMVM -/

/-- Source: Regulamento da CMVM 8/2018 [decreto] art. 8 n.º 1, n.º 2 (vigor 2025-04-18). After a revision of the
DIF, the CMVM must be notified iff the change is significant (as typified in art. 9 n.º 2) and/or an Anexo 4 field
differs from what was reported in Anexo 1. -/
def art8MustNotify (s : Significance) (annex4FieldDiffers : Bool) : Bool :=
  s.significant || annex4FieldDiffers

/-- The Anexo 4 file is sent at least 2 business days before the date indicated for disclosure of
the DIF on the producer's website, counted back from that date («com antecedência mínima de 2 dias
úteis relativamente à data indicada»).

Source: Regulamento da CMVM 8/2018 [decreto] art. 8 n.º 3 (vigor 2025-04-18); DL 4/2015 [anexo] art.
87 b), c) (vigor 1900-01-01). -/
def art8Timely (C : Cal) (sent difPublication : Nat) : Bool :=
  decide (addC C.biz (sent - 1) 2 < difPublication)

/-- For Tuesday 17 March 2026, a file sent on Sunday the 15th is too late and one sent on Friday the
13th is in time, in art. 8 n.º 3 and in art. 5 n.ºs 2 and 7. -/
example :
    let alvo := Law.Date.toDays ⟨2026, 3, 17⟩
    let facts : Art5Facts := ⟨false, 0, alvo, alvo, 0⟩
    let sunday := Law.Date.toDays ⟨2026, 3, 15⟩
    let friday := Law.Date.toDays ⟨2026, 3, 13⟩
    art8Timely pt sunday alvo = false ∧ art8Timely pt friday alvo = true ∧
    art5Timely pt facts sunday .priorNotification = false ∧
    art5Timely pt facts friday .priorNotification = true ∧
    art5Timely pt facts sunday .otherLanguage = false ∧
    art5Timely pt facts friday .otherLanguage = true := by decide +kernel

/-- The art. 9 n.º 5 single-communication deadline is strictly tighter than a 2-business-day antecedência. -/
theorem art9_single_stricter (C : Cal) (n : Nat) (sub : Bool) (sent start : Nat)
    (h : art9SingleTimely C n sub sent start = true) : art8Timely C sent start = true := by
  have hmono := addC_mono_s C.biz (Nat.sub_le sent 1) 2
  simp [art9SingleTimely, art8Timely] at *
  omega

/-- A significant change always triggers both the CMVM notification (art. 8) and, for investors, the client
communication (art. 9); a mere Anexo 4 field change triggers only the former. -/
theorem art8_art9_alignment (s : Significance) (f inv ord : Bool) :
    (art9MustInform s inv ord = true → art8MustNotify s f = true) ∧
    (s.significant = false → art9MustInform s inv ord = false) := by
  cases h : s.significant <;> simp [art9MustInform, art8MustNotify, h]

/-! ## Art. 11 — reporting to the CMVM -/

/-- Profile of an entity / PRIIP pair for art. 11. -/
structure Art11Profile where
  /-- The entity is a financial intermediary that provides an electronic trading platform (n.º 4). -/
  platformIntermediary : Bool
  /-- The PRIIP is traded on that entity's platform. -/
  tradedOnOwnPlatform : Bool
  /-- The PRIIP is an unlisted derivative not marketed on electronic trading platforms (n.º 5). -/
  unlistedDerivativeOffPlatform : Bool
  /-- The entity is (a / the common representative of the) commercialiser(s) of the PRIIP. -/
  commercialiser : Bool
  /-- The entity is the producer of the PRIIP. -/
  producer : Bool
  /-- The PRIIP is in continuous commercialisation (n.º 2) rather than a closed one (n.º 1). -/
  continuous : Bool

/-- Reports an entity owes for a PRIIP under art. 11. -/
inductive Art11Report
  | results       -- n.º 1, Anexo 5
  | quarterly     -- n.º 2, Anexo 5
  | flows         -- n.º 3, Anexo 6
  | platform      -- n.º 4, Anexo 7
  | derivatives   -- n.º 5, Anexo 8
  deriving DecidableEq, Repr

/-- Source: Regulamento da CMVM 8/2018 [decreto] art. 11 n.º 1, n.º 2, n.º 3, n.º 4, n.º 5 (vigor 2025-04-18).
Whether the entity owes the given report for the PRIIP: n.º 4 disapplies n.º 1-3 to platform intermediaries
(literally: to the entity), which report Anexo 7 for PRIIPs traded on their platform; n.º 5 disapplies n.º 1-4 to
unlisted derivatives not marketed on platforms, reported in Anexo 8 by the commercialiser. -/
def art11Owes (p : Art11Profile) : Art11Report → Bool
  | .results => !p.unlistedDerivativeOffPlatform && !p.platformIntermediary && p.commercialiser && !p.continuous
  | .quarterly => !p.unlistedDerivativeOffPlatform && !p.platformIntermediary && p.commercialiser && p.continuous
  | .flows => !p.unlistedDerivativeOffPlatform && !p.platformIntermediary && (p.producer || p.commercialiser)
  | .platform => !p.unlistedDerivativeOffPlatform && p.platformIntermediary && p.tradedOnOwnPlatform
  | .derivatives => p.unlistedDerivativeOffPlatform && p.commercialiser

/-- Source: Regulamento da CMVM 8/2018 [decreto] art. 11 n.º 2 (vigor 2025-04-18). Quarterly reference dates
(month, day): 31 March, 30 June, 30 September, 31 December. -/
def quarterlyRefs : List (Nat × Nat) := [(3, 31), (6, 30), (9, 30), (12, 31)]

/-- Source: Regulamento da CMVM 8/2018 [decreto] art. 11 n.º 3, n.º 4, n.º 5 (vigor 2025-04-18). Semi-annual
reference dates (month, day): 30 June and 31 December. -/
def semiannualRefs : List (Nat × Nat) := [(6, 30), (12, 31)]

/-- Source: Regulamento da CMVM 8/2018 [decreto] art. 11 n.º 1, n.º 2, n.º 3, n.º 4, n.º 5, n.º 7 (vigor 2025-04-18).
Every art. 11 report (including a nil return, n.º 7) is due within 15 business days after the end of the
commercialisation (n.º 1) or of the reference period (n.º 2-5). -/
def art11Deadline (C : Cal) (periodEnd : Nat) : Nat := addC C.biz periodEnd 15

/-- Source: Regulamento da CMVM 8/2018 [decreto] art. 11 n.º 8 (vigor 2025-04-18). Where several entities share the
duty, a single communication discharges the others to the extent it is considered made. -/
def art11Met (ownTimely otherCommCovers : Bool) : Bool := ownTimely || otherCommCovers

/-- Every semi-annual reference date is also a quarterly one. -/
theorem semiannual_sub_quarterly : semiannualRefs.all (fun r => quarterlyRefs.contains r) = true := by decide

/-- FINDING (reading-dependent): a platform intermediary that is the commercialiser and producer of a PRIIP that
is not traded on its platform (e.g. sold by public offer) owes no art. 11 report on it at all. -/
theorem art11_platform_exempt_offplatform (cont : Bool) :
    ∀ r, art11Owes ⟨true, false, false, true, true, cont⟩ r = false := by
  intro r; cases r <;> cases cont <;> rfl

/-- The same PRIIP marketed by a non-platform entity owes the result (or quarterly) report and Anexo 6. -/
theorem art11_nonplatform_reports (cont : Bool) :
    art11Owes ⟨false, false, false, true, true, cont⟩ .flows = true ∧
    (art11Owes ⟨false, false, false, true, true, cont⟩ .results ||
     art11Owes ⟨false, false, false, true, true, cont⟩ .quarterly) = true := by
  cases cont <;> decide

/-- Under n.º 5 the producer of an unlisted off-platform derivative owes nothing; only the commercialiser reports. -/
theorem art11_derivative_producer_free (plat traded cont : Bool) :
    ∀ r, art11Owes ⟨plat, traded, true, false, true, cont⟩ r = false := by
  intro r; cases r <;> cases plat <;> cases traded <;> cases cont <;> rfl

/-! ## Art. 12 — market disclosure for public offers -/

/-- Items of art. 12 n.º 1. -/
inductive Art12Item
  | changeProducerOrCommercialiser  -- a)
  | suspension                      -- b)
  | extinctionDateOpenEnded         -- c)
  | offerResults                    -- d)
  | extinctionReason                -- e)
  deriving DecidableEq, Repr

/-- Source: Regulamento da CMVM 8/2018 [decreto] art. 12 n.º 1, n.º 2 (vigor 1900-01-01). Latest disclosure date
(through the CMVM system, only when there is a public offer of PRIIPs): 5 business days after the occurrence or
knowledge of the fact (`trigger`, a day number), except e), due within one month of the extinction date. -/
def art12Deadline (C : Cal) (item : Art12Item) (trigger : Nat) (extinction : Date) : Nat :=
  if item = .extinctionReason then (addMonths extinction 1).toDays else addC C.biz trigger 5

/-- Source: Regulamento da CMVM 8/2018 [decreto] art. 12 n.º 1, n.º 2, n.º 3 (vigor 1900-01-01). Disclosure duty met:
no public offer, or disclosed by the deadline by the entity itself or by a single communication covering it. -/
def art12Met (C : Cal) (publicOffer : Bool) (item : Art12Item) (trigger : Nat) (extinction : Date)
    (disclosed : Nat) (otherCommCovers : Bool) : Bool :=
  !publicOffer || decide (disclosed ≤ art12Deadline C item trigger extinction) || otherCommCovers

/-- A later trigger (e.g. later knowledge) never shortens the 5-business-day period. -/
theorem art12_deadline_mono (C : Cal) (item : Art12Item) (ext : Date) {t t' : Nat} (h : t ≤ t') :
    art12Deadline C item t ext ≤ art12Deadline C item t' ext := by
  unfold art12Deadline
  by_cases he : item = .extinctionReason
  · rw [if_pos he, if_pos he]; exact Nat.le_refl _
  · rw [if_neg he, if_neg he]; exact addC_mono_s _ h _

/-- Item e) for an extinction on 31 January 2027 is due by 28 February 2027 (end-of-month rule). -/
example : addMonths ⟨2027, 1, 31⟩ 1 = ⟨2027, 2, 28⟩ := by decide

/-! ## Art. 13 — retention -/

/-- Source: Regulamento da CMVM 8/2018 [decreto] art. 13 n.º 1 a), b) (vigor 1900-01-01). The commercialiser keeps
client contracts until 5 years after the end of the client relationship (a) and the proof of DIF delivery /
declarations until 5 years after the operation (b): earliest date each may be discarded. -/
def art13CommercialiserUntil (start : Date) : Date := addMonths start (5 * 12)

/-- Source: Regulamento da CMVM 8/2018 [decreto] art. 13 n.º 2, n.º 3 (vigor 1900-01-01). The producer keeps the
risk-indicator support and the review records for at least one year after the PRIIP's extinction. -/
def art13ProducerUntil (extinction : Date) : Date := addMonths extinction 12

/-- Source: Regulamento da CMVM 8/2018 [decreto] art. 13 n.º 1, n.º 2, n.º 3 (vigor 1900-01-01). A record may be
discarded on `d` iff `d` is on or after the end of its retention period (a floor: stricter rules prevail). -/
def art13MayDiscard (retainUntil d : Date) : Bool := decide (retainUntil.toDays ≤ d.toDays)

/-! ## Art. 19, 21 — entry into force and transitional regime -/

/-- Source: Regulamento da CMVM 8/2018 [decreto] art. 21 (vigor 1900-01-01). Entry into force 30 days after
publication (DR 246/2018, 2018-12-21), start day excluded. -/
def entryIntoForce : Date := Date.addDays ⟨2018, 12, 21⟩ 30

/-- Source: Regulamento da CMVM 8/2018 [decreto] art. 19 n.º 1 (vigor 1900-01-01). 60 days from entry into force
for the n.º 1 a) notifications and n.º 1 b) reports. -/
def transitionalDeadline : Date := entryIntoForce.addDays 60

/-- Source: Regulamento da CMVM 8/2018 [decreto] art. 19 n.º 1 b) (vigor 1900-01-01). Art. 11 reports covered by the
transitional deadline: reference date between 1 January 2018 and the entry into force. -/
def art19CoversReport (ref : Date) : Bool :=
  decide ((⟨2018, 1, 1⟩ : Date).toDays ≤ ref.toDays) && decide (ref.toDays ≤ entryIntoForce.toDays)

/-- Source: Regulamento da CMVM 8/2018 [decreto] art. 19 n.º 2 (vigor 1900-01-01). For a DIF revised more than once
between 1 January 2018 and the entry into force, only the latest version (largest revision date) is notified. -/
def art19VersionToNotify (revisions : List Nat) : Option Nat := revisions.max?

theorem entryIntoForce_eq : entryIntoForce = ⟨2019, 1, 20⟩ := by decide +kernel
theorem transitionalDeadline_eq : transitionalDeadline = ⟨2019, 3, 21⟩ := by decide +kernel

/-- The 2018 quarterly reference dates (all four) fall within art. 19 n.º 1 b). -/
theorem art19_covers_2018_quarters :
    quarterlyRefs.all (fun r => art19CoversReport ⟨2018, r.1, r.2⟩) = true := by decide +kernel

/-- For the 31 December 2018 reference date the transitional deadline is later than the ordinary art. 11 one
(15 business days, national calendar). -/
theorem art19_extends_dec2018 :
    art11Deadline pt (Date.toDays ⟨2018, 12, 31⟩) < transitionalDeadline.toDays := by decide +kernel

end Law.Acts.Regulamento_da_CMVM_8_2018.P007
