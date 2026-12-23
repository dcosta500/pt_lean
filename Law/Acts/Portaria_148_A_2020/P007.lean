import Law.Common
import Law.Prazos.Counting

/-!
# Portaria 148-A/2020 — crisis distillation and crisis storage of wine (2020), batch 007

## Articles formalized
* Chapter I (crisis distillation; the beneficiary is the distiller, art. 5):
  * art. 6 — eligibility of a distiller's candidatura: one candidatura per beneficiary, each contract
    for one colour / region / DO-or-IG certification, validated certification, signatory registered
    as produtor / vitivinicultor / vitivinicultor-engarrafador, own wine, and per producer at most
    20 % of the DCP volume apt for DO/IG and at least 10 hl (`candidaturaEligible`).
  * art. 10 — payment requests: at most two per beneficiary (n.º 3), contents and guarantee equal to
    the amount requested (n.º 4), communication of expedition / denaturation at least five dias
    úteis ahead (n.º 5, `expeditionNoticeTimely`), release of the guarantee on a confirmed e-DA or an
    e-DIC (n.º 6).
* Chapter II (crisis storage):
  * art. 16 — dotação of 6 M€; upward revision only when approved < dotação and up to the dotação;
    unspent remainder reallocatable.
  * art. 17 — 0,16 €/hl per storage day, capped at 15 000 € per beneficiary (`storageSupport`).
  * art. 18 — storage period from the submission day to 30 Sep 2020 (`storageDays`).
  * art. 19 — documents and submission deadline 27 Jul 2020.
  * art. 20 — liminary exclusion (n.º 2, with the art. 15 / 19 conditions as inputs) and the
    three-tier allocation with pro rata (n.ºs 3–9, `allocate`).
  * art. 21 — payment by IFAP by 15 Oct 2020.
  * art. 23 — 1,5 % volume tolerance, beyond which the beneficiary is excluded.

## Modelling choices
* Volumes in litres (1 hl = 100 L), money in cents. Allocation amounts are `Nat` cents (they are
  never negative), floored where the statute is silent on rounding.
* art. 6 g)–h): "por produtor" / "entre o beneficiário e o produtor" are read as the sum of the
  distiller's contracts with the same producer.
* art. 10 n.º 5: "antecedência mínima de cinco dias úteis" is counted back from the expedition:
  there are at least five business days from the day of the communication, which counts, to the eve.
* art. 18: both the submission day and 30 Sep 2020 count as storage days (inclusive count).
* art. 20: the request entering the allocation is the art. 17 amount (already capped at 15 000 €).
  Tier 1 = sparkling candidaturas (art. 13 n.º 1), tier 2 = other wines with DCP 2019/2020 ≤ 1 500 hl,
  tier 3 = other wines with DCP > 1 500 hl (`tierOf`; tiers 2/3 split exactly at 1 500 hl, no gap).
  Pro rata = each request × budget / sum of the tier's requests (floored).
  "a dotação orçamental prevista para a medida" in n.ºs 6 and 8 is read in two ways:
  literally the full 6 M€ (`allocateLiteral`) or the dotação still available after the previous
  tiers (`allocate`). For tier 3, n.º 7 already limits it to "o remanescente da dotação", so both
  readings give tier 3 the remainder.
* art. 23: the tolerance is read as a shortfall of the verified against the declared volume,
  relative to the declared volume. "tolerância máxima de 1,5 %, a partir da qual" leaves the exact
  1,5 % case open: `excludedStrict` (exactly 1,5 % tolerated) vs `excludedFrom` (excluded from 1,5 %);
  they differ only there (`tolerance_readings_differ`).

## Findings
* `literal_total_le_7M`, `literal_overcommits`, `intended_within_dotacao`: depends on the reading.
  By art. 20 n.º 6 the pro rata of tier 2 applies when the requests exceed «a dotação orçamental
  prevista para a medida». Art. 16 n.º 1 gives the measure 6 M€, and n.º 2 allows a revision of the
  support only «até ao limite máximo da dotação orçamental».
  - If that dotação is the full 6 M€ of art. 16 n.º 1, it ignores the up to 1 M€ already given to
    tier 1, and tiers 1 and 2 can commit 7 M€ against 6 M€ (`literal_overcommits`).
  - If it is the dotação still available after tier 1, the total never exceeds 6 M€
    (`intended_within_dotacao`). No defect.

## Notes (not findings)
* Storage support threshold: the 15 000 € cap binds exactly when litres × days ≥ 9 375 000
  (93 750 hl·day, `cap_binds_iff`); a submission on the last day (27 Jul) gives 66 storage days
  (`min_storage_days`).
* art. 6 g)+h): a producer with less than 50 hl apt for DO/IG in the DCP can never be contracted
  (20 % of the DCP must reach 10 hl, `small_producer_excluded`).
* art. 20 caps "15.000 € por beneficiário" in each tier, and art. 15 n.º 2 lets a sparkling producer
  file a second candidatura; art. 17 caps the support per beneficiary, so the cap applies jointly.
  The allocation here works per candidatura; the joint cap is left to art. 17.
* art. 20 n.º 3 says "com DO e IG", n.º 7 "com DO e IG", while art. 13 n.º 1 says DO "e" IG wines in
  general: read as DO or IG. art. 20 n.º 9 expressly allows pro rata to fall below the 20 hl minimum
  of art. 15 n.º 4 a); so approval does not re-check it.
* art. 16 n.ºs 2 and 3 both dispose of an unspent remainder (raise support / reallocate): two
  discretionary alternatives, modelled only as bounds.
* art. 10 n.ºs 2 and 7 leave deadlines to an aviso (parameters); n.º 8 (extra controls) is
  discretionary. art. 21 n.º 3 only refers to Reg. (UE) 2016/1150 art. 40.

## Left out
Content of forms; IFAP/IVV communications (art. 10 n.º 1, art. 21 n.º 1); the EU reimbursement regime.
-/

namespace Law.Acts.Portaria_148_A_2020.P007
open Law Law.Prazos

/-! ## Chapter I — art. 6: eligibility of a distillation candidatura -/

/-- IVV registration activity of the contract signatory. -/
inductive Activity
  | produtor | vitivinicultor | vitivinicultorEngarrafador | other
  deriving DecidableEq, Repr

/-- A distillation contract between the distiller (beneficiary) and a wine producer. -/
structure Contract where
  producer : Nat            -- producer id
  litres : Nat              -- contracted volume
  colours : Nat             -- number of wine colours covered
  regions : Nat             -- number of regions covered
  certs : Nat               -- number of DO/IG certifications covered
  certValidated : Bool      -- d) certification validated by the regional certifier
  signatory : Activity      -- e)
  ownWine : Bool            -- f) made by / under responsibility of and owned by the signatory
  deriving Repr

/-- Total litres the distiller contracted with producer `p`. -/
def volumeWith (cs : List Contract) (p : Nat) : Nat :=
  ((cs.filter (·.producer == p)).map (·.litres)).sum

/-- Source: Portaria 148-A/2020 [decreto] art. 6 (vigor 2021-07-10). Cumulative conditions a)–h) of a
distillation candidatura; `submitted` = number of candidaturas of the beneficiary, `dcp p` = litres
declared apt for DO/IG in the DCP of the current campaign by producer `p`. -/
def candidaturaEligible (submitted : Nat) (cs : List Contract) (dcp : Nat → Nat) : Bool :=
  submitted ≤ 1 &&                                                        -- a)
  cs.all (fun c =>                                                        -- b) several contracts
    c.colours == 1 && c.regions == 1 && c.certs == 1 &&                   -- c)
    c.certValidated &&                                                    -- d)
    c.signatory != Activity.other &&                                      -- e)
    c.ownWine &&                                                          -- f)
    decide (5 * volumeWith cs c.producer ≤ dcp c.producer) &&             -- g) ≤ 20 %
    decide (1000 ≤ volumeWith cs c.producer))                             -- h) ≥ 10 hl

/-- g) and h) together: a producer contracted in an eligible candidatura has at least 50 hl
(5 000 L) declared apt for DO/IG. -/
theorem small_producer_excluded (n : Nat) (cs : List Contract) (dcp : Nat → Nat) (c : Contract)
    (h : candidaturaEligible n cs dcp = true) (hc : c ∈ cs) : 5000 ≤ dcp c.producer := by
  simp only [candidaturaEligible, Bool.and_eq_true, List.all_eq_true, decide_eq_true_eq] at h
  have := h.2 c hc
  omega

/-! ## Chapter I — art. 10: payment requests -/

/-- Source: Portaria 148-A/2020 [decreto] art. 10 n.ºs 3–4 (vigor 2021-07-10). A payment request is
admissible if it is at most the beneficiary's second (`index` counts from 1), states the quantity
received per the accompanying document, and carries a bank guarantee for IFAP equal to the amount. -/
def paymentRequestOK (index : Nat) (quantityPerDocument : Bool) (amount guarantee : Cents) : Bool :=
  decide (1 ≤ index ∧ index ≤ 2) && quantityPerDocument && decide (guarantee = amount)

/-- Communication to IFAP of the expedition or denaturation of the alcohol at least five dias úteis
ahead (days as `toDays`), counted back from it.

Source: Portaria 148-A/2020 [decreto] art. 10 n.º 5 (vigor 2021-07-10); DL 4/2015 [anexo] art. 87
b), c) (vigor 1900-01-01), counted back. -/
def expeditionNoticeTimely (C : Cal) (communication expedition : Nat) : Bool :=
  decide (addC C.biz (communication - 1) 5 < expedition)

/-- For an expedition on Friday 20 March 2026, Sunday the 15th is too late and Friday the 13th is in
time. -/
example :
    let timely := fun communication : Date =>
      expeditionNoticeTimely pt communication.toDays (Date.toDays ⟨2026, 3, 20⟩)
    timely ⟨2026, 3, 15⟩ = false ∧ timely ⟨2026, 3, 13⟩ = true := by decide +kernel

theorem expeditionNotice_ge_5 (C : Cal) (c e : Nat) (h : expeditionNoticeTimely C c e = true) :
    c + 5 ≤ e := by
  simp only [expeditionNoticeTimely, decide_eq_true_eq] at h
  have := addC_ge C.biz (c - 1) 5
  omega

/-- Source: Portaria 148-A/2020 [decreto] art. 10 n.º 6 (vigor 2021-07-10). The guarantee is released
only on the e-DA confirmed by the consignee, or on an e-DIC evidencing the final destination. -/
def guaranteeReleased (eDAConfirmedByConsignee eDIC : Bool) : Bool :=
  eDAConfirmedByConsignee || eDIC

/-! ## Chapter II — art. 16: dotação -/

/-- Source: Portaria 148-A/2020 [decreto] art. 16 n.º 1 (vigor 2020-07-21). 6 milhões de euros, cents. -/
def dotacao : Nat := 600000000

/-- Source: Portaria 148-A/2020 [decreto] art. 16 n.º 2 (vigor 2020-07-21). Support may be revised
(upwards) only if the approved total is below the dotação, and only up to the dotação. -/
def revisionAllowed (approved revised : Nat) : Bool :=
  decide (approved < dotacao) && decide (revised ≤ dotacao)

/-- Source: Portaria 148-A/2020 [decreto] art. 16 n.º 3 (vigor 2020-07-21). Remainder that may be
allocated to the other measures of the 2020 FEAGA programme. -/
def reallocatable (approved : Nat) : Nat := dotacao - approved

/-! ## Chapter II — art. 17–19: amount, storage period, submission -/

/-- Source: Portaria 148-A/2020 [decreto] art. 17 (vigor 2020-07-22). 15 000 € per beneficiary, cents. -/
def capPerBeneficiary : Nat := 1500000

/-- Source: Portaria 148-A/2020 [decreto] art. 17 (vigor 2020-07-22). 0,16 €/hl (16 cents per 100 L)
per storage day, capped at 15 000 € per beneficiary; floored to the cent. -/
def storageSupport (litres days : Nat) : Nat := min (16 * litres * days / 100) capPerBeneficiary

theorem cap_binds_iff (l d : Nat) :
    storageSupport l d = capPerBeneficiary ↔ 9375000 ≤ l * d := by
  unfold storageSupport capPerBeneficiary
  rw [Nat.mul_assoc]
  generalize l * d = x
  omega

/-- Source: Portaria 148-A/2020 [decreto] art. 18 (vigor 1900-01-01). Last storage day, 30 Sep 2020. -/
def storageEnd : Nat := Date.toDays ⟨2020, 9, 30⟩

/-- Source: Portaria 148-A/2020 [decreto] art. 18 (vigor 1900-01-01). Storage days from the submission
day to 30 Sep 2020, both counted. -/
def storageDays (submission : Nat) : Nat :=
  if submission ≤ storageEnd then storageEnd + 1 - submission else 0

/-- Source: Portaria 148-A/2020 [decreto] art. 19 n.º 2 (vigor 2020-07-21). Last submission day,
27 Jul 2020. -/
def submissionDeadline : Nat := Date.toDays ⟨2020, 7, 27⟩

/-- Source: Portaria 148-A/2020 [decreto] art. 19 (vigor 2020-07-21). A candidatura is formally in
order if submitted by 27 Jul 2020 with a) the storage declaration (signed, validated by the
certifier, commitment until 30 Sep) and b) the certifier's proof that the volume is in a specific
conta-corrente at submission. -/
def submissionOK (submission : Nat) (storageDeclaration contaCorrenteProof : Bool) : Bool :=
  decide (submission ≤ submissionDeadline) && storageDeclaration && contaCorrenteProof

theorem storage_window : storageEnd - submissionDeadline = 65 := by decide

/-- Every timely candidatura stores for at least 66 days. -/
theorem min_storage_days (s : Nat) (h : s ≤ submissionDeadline) : 66 ≤ storageDays s := by
  have := storage_window
  unfold storageDays
  split <;> omega

/-! ## Chapter II — art. 20: exclusion and allocation -/

/-- Source: Portaria 148-A/2020 [decreto] art. 15 (vigor 2020-07-21). Conditions referred to by
art. 20 n.º 2: one candidatura (a separate one allowed for sparkling wines, n.ºs 1–2), no mixing of
sparkling with other categories (n.º 3), at least 20 hl, stored in national territory, own wine
(n.º 4 a)–c)). -/
def art15OK (candidaturaCountOK mixesSparkling : Bool) (litres : Nat)
    (storedInPortugal ownWine : Bool) : Bool :=
  candidaturaCountOK && !mixesSparkling && decide (2000 ≤ litres) && storedInPortugal && ownWine

/-- Source: Portaria 148-A/2020 [decreto] art. 20 n.º 2 (vigor 2020-07-21). Liminary exclusion of
candidaturas not meeting art. 15 and art. 19. -/
def liminarlyExcluded (art15 art19 : Bool) : Bool := !(art15 && art19)

/-- A storage candidatura entering the selection. -/
structure Cand where
  sparkling : Bool   -- art. 13 n.º 1 sparkling-apt wines
  dcpLitres : Nat    -- producer's DCP 2019/2020 volume apt for DO/IG
  request : Nat      -- art. 17 amount, cents
  deriving Repr

/-- Source: Portaria 148-A/2020 [decreto] art. 20 n.ºs 3, 5, 7 (vigor 2020-07-21). Priority tier:
1 sparkling, 2 other wines with DCP ≤ 1 500 hl, 3 other wines with DCP > 1 500 hl. -/
def tierOf (c : Cand) : Nat :=
  if c.sparkling then 1 else if c.dcpLitres ≤ 150000 then 2 else 3

/-- Source: Portaria 148-A/2020 [decreto] art. 20 n.º 4 (vigor 2020-07-21). Specific dotação of
1 milhão de euros for sparkling candidaturas, cents. -/
def sparklingDotacao : Nat := 100000000

/-- Requests of a tier, each capped at 15 000 €. -/
def tierRequests (k : Nat) (cs : List Cand) : List Nat :=
  (cs.filter (tierOf · == k)).map (fun c => min c.request capPerBeneficiary)

/-- Source: Portaria 148-A/2020 [decreto] art. 20 n.ºs 4, 6, 8, 9 (vigor 2020-07-21). Pro rata: if the
tier's requests exceed its budget, each gets request × budget / total (floored). -/
def proRata (reqs : List Nat) (budget : Nat) : List Nat :=
  if reqs.sum ≤ budget then reqs else reqs.map (fun r => r * budget / reqs.sum)

/-- Source: Portaria 148-A/2020 [decreto] art. 20 n.ºs 3–8 (vigor 2020-07-21). Tier totals, reading
"dotação prevista para a medida" in n.ºs 6/8 as the dotação still available after earlier tiers. -/
def allocate (cs : List Cand) : Nat × Nat × Nat :=
  let t1 := (proRata (tierRequests 1 cs) sparklingDotacao).sum
  let t2 := (proRata (tierRequests 2 cs) (dotacao - t1)).sum
  let t3 := (proRata (tierRequests 3 cs) (dotacao - t1 - t2)).sum
  (t1, t2, t3)

/-- Source: Portaria 148-A/2020 [decreto] art. 20 n.ºs 3–8 (vigor 2020-07-21). Literal reading: the
tier-2 pro rata is triggered against the full 6 M€; tier 3 gets "o remanescente" (n.º 7). -/
def allocateLiteral (cs : List Cand) : Nat × Nat × Nat :=
  let t1 := (proRata (tierRequests 1 cs) sparklingDotacao).sum
  let t2 := (proRata (tierRequests 2 cs) dotacao).sum
  let t3 := (proRata (tierRequests 3 cs) (dotacao - t1 - t2)).sum
  (t1, t2, t3)

theorem sum_map_div_mul_le (b s : Nat) :
    ∀ l : List Nat, (l.map (fun r => r * b / s)).sum * s ≤ l.sum * b
  | [] => by simp
  | r :: t => by
    have ih := sum_map_div_mul_le b s t
    have h1 := Nat.div_mul_le_self (r * b) s
    simp only [List.map_cons, List.sum_cons, Nat.add_mul]
    omega

/-- A tier never receives more than its budget. -/
theorem proRata_sum_le (l : List Nat) (b : Nat) : (proRata l b).sum ≤ b := by
  unfold proRata
  split
  · assumption
  · rename_i h
    have hs : 0 < l.sum := by omega
    have := sum_map_div_mul_le b l.sum l
    rw [Nat.mul_comm l.sum b] at this
    exact Nat.le_of_mul_le_mul_right this hs

/-- Under the "dotação still available" reading the three tiers never exceed 6 M€. -/
theorem intended_within_dotacao (cs : List Cand) :
    (allocate cs).1 + (allocate cs).2.1 + (allocate cs).2.2 ≤ dotacao := by
  unfold allocate
  simp only
  have h1 := proRata_sum_le (tierRequests 1 cs) sparklingDotacao
  have h2 := proRata_sum_le (tierRequests 2 cs)
    (dotacao - (proRata (tierRequests 1 cs) sparklingDotacao).sum)
  generalize (proRata (tierRequests 1 cs) sparklingDotacao).sum = a at *
  generalize (proRata (tierRequests 2 cs) (dotacao - a)).sum = b at *
  have h3 := proRata_sum_le (tierRequests 3 cs) (dotacao - a - b)
  unfold dotacao sparklingDotacao at *
  omega

/-- Literal reading: the total is bounded only by 7 M€ (1 M€ + 6 M€). -/
theorem literal_total_le_7M (cs : List Cand) :
    (allocateLiteral cs).1 + (allocateLiteral cs).2.1 + (allocateLiteral cs).2.2 ≤ 700000000 := by
  unfold allocateLiteral
  simp only
  have h1 := proRata_sum_le (tierRequests 1 cs) sparklingDotacao
  have h2 := proRata_sum_le (tierRequests 2 cs) dotacao
  generalize (proRata (tierRequests 1 cs) sparklingDotacao).sum = a at *
  generalize (proRata (tierRequests 2 cs) dotacao).sum = b at *
  have h3 := proRata_sum_le (tierRequests 3 cs) (dotacao - a - b)
  unfold dotacao sparklingDotacao at *
  omega

/-- 100 sparkling candidaturas of 10 000 € and 400 small-producer candidaturas of 15 000 €. -/
def overcommitExample : List Cand :=
  List.replicate 100 ⟨true, 0, 1000000⟩ ++ List.replicate 400 ⟨false, 0, 1500000⟩

/-- Finding that depends on the reading: if the dotação of art. 20 n.º 6 is the full 6 M€, 7 M€ are
committed against 6 M€. If it is what is left after tier 1, tier 2 gets only the 5 M€ left and there
is no defect. -/
theorem literal_overcommits :
    allocateLiteral overcommitExample = (100000000, 600000000, 0) ∧
    allocate overcommitExample = (100000000, 500000000, 0) := by
  decide +kernel

/-! ## Chapter II — art. 21, 23 -/

/-- Source: Portaria 148-A/2020 [decreto] art. 21 n.º 2 (vigor 1900-01-01). IFAP pays by 15 Oct 2020. -/
def paymentTimely (paid : Date) : Bool := decide (paid ≤ ⟨2020, 10, 15⟩)

/-- Source: Portaria 148-A/2020 [decreto] art. 23 (vigor 1900-01-01). Exclusion when the shortfall
exceeds 1,5 % of the declared volume (exactly 1,5 % tolerated). -/
def excludedStrict (declared verified : Nat) : Bool :=
  decide (15 * declared < 1000 * (declared - verified))

/-- Source: Portaria 148-A/2020 [decreto] art. 23 (vigor 1900-01-01). Alternative reading: excluded
from a shortfall of 1,5 % ("a partir da qual"). -/
def excludedFrom (declared verified : Nat) : Bool :=
  decide (15 * declared ≤ 1000 * (declared - verified)) && decide (verified < declared)

theorem tolerance_readings_differ (d v : Nat) :
    excludedStrict d v ≠ excludedFrom d v ↔ (v < d ∧ 15 * d = 1000 * (d - v)) := by
  unfold excludedStrict excludedFrom
  by_cases h1 : 15 * d < 1000 * (d - v) <;> by_cases h2 : 15 * d ≤ 1000 * (d - v) <;>
    by_cases h3 : v < d <;> simp [h1, h2, h3] <;> omega

end Law.Acts.Portaria_148_A_2020.P007
