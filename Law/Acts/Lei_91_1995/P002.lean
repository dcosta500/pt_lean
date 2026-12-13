import Law.Common

/-!
# Lei 91/1995 (AUGI): art. 57, deadlines for administration and conversion title

## Articles formalized
* 57 n.ºs 1 to 3: an AUGI must have a validly constituted comissão de administração by 31 December 2024 and a
  título de reconversão by 31 December 2026; the câmara municipal may delimit AUGI with the municipal-initiative
  modality (without the support of the joint administration) until 31 December 2024; the n.º 1 deadline does not
  apply to a commission elected under art. 8.º n.º 4.

## Modelling choices and readings
* "Até 31 de dezembro" is inclusive: a fact on that day is in time.
* "Validamente constituída" and "título de reconversão" are facts supplied as inputs: the date on which the
  commission was validly constituted (`none` if never) and the date on which the title was issued (`none` if never).
* Art. 57 n.º 3 speaks of "o prazo fixado no n.º 1" but only mentions the "comissão de administração". Main
  reading (`narrow`): it lifts only the commission deadline; the title deadline still applies. The broad reading
  (lifting both) is `Reading.broad`; the two differ exactly on the AUGI whose title is late or missing.
* The consequence of failure is not stated in art. 57; the definitions only say whether the deadline was met.
  "Para efeitos de aplicação da presente lei" is not given further content.
* N.º 2 is a power ("pode"): `municipalInitiativeAllowed` only says whether the date of delimitation is in time.

## Findings
None.

## Left out
* The content of art. 8.º n.º 4 (when a new commission is elected after annexation or splitting of AUGI), and the
  effects of missing the deadlines.
-/

namespace Law.Acts.Lei_91_1995.P002

open Law

/-- Source: Lei 91/1995 [corpo] art. 57 n.º 1 (vigor 2021-11-05). Deadline for a validly constituted comissão de administração: 31 December 2024. -/
def commissionDeadline : Date := ⟨2024, 12, 31⟩

/-- Source: Lei 91/1995 [corpo] art. 57 n.º 1 (vigor 2021-11-05). Deadline for the título de reconversão: 31 December 2026. -/
def titleDeadline : Date := ⟨2026, 12, 31⟩

/-- Source: Lei 91/1995 [corpo] art. 57 n.º 2 (vigor 2021-11-05). Last day on which the câmara municipal may delimit AUGI with the municipal-initiative modality: 31 December 2024. -/
def municipalDelimitationDeadline : Date := ⟨2024, 12, 31⟩

/-- Reading of art. 57 n.º 3: which deadline(s) of n.º 1 the exemption lifts. -/
inductive Reading
  /-- Only the commission deadline (the exemption names the "comissão de administração"). -/
  | narrow
  /-- Both deadlines of n.º 1 ("o prazo fixado no n.º 1"). -/
  | broad
  deriving DecidableEq, Repr

/-- Source: Lei 91/1995 [corpo] art. 57 n.º 1 and n.º 3 (vigor 2021-11-05). The AUGI met the commission deadline: the
commission was validly constituted on or before 31 Dec 2024 (`constitutedOn`, `none` if never), or it was elected under
art. 8.º n.º 4 (`electedUnderArt8n4`) and the deadline does not apply. -/
def commissionDeadlineMet (constitutedOn : Option Date) (electedUnderArt8n4 : Bool) : Bool :=
  electedUnderArt8n4 ||
    match constitutedOn with
    | some d => decide (d ≤ commissionDeadline)
    | none => false

/-- Source: Lei 91/1995 [corpo] art. 57 n.º 1 and n.º 3 (vigor 2021-11-05). The AUGI met the title deadline: the
título de reconversão exists on or before 31 Dec 2026 (`issuedOn`, `none` if never); under the broad reading of n.º 3 a
commission elected under art. 8.º n.º 4 also lifts this deadline. -/
def titleDeadlineMet (r : Reading) (issuedOn : Option Date) (electedUnderArt8n4 : Bool) : Bool :=
  (r == Reading.broad && electedUnderArt8n4) ||
    match issuedOn with
    | some d => decide (d ≤ titleDeadline)
    | none => false

/-- Source: Lei 91/1995 [corpo] art. 57 n.os 1 and 3 (vigor 2021-11-05). Both n.º 1 deadlines are met. -/
def meetsArt57 (r : Reading) (constitutedOn issuedOn : Option Date) (electedUnderArt8n4 : Bool) : Bool :=
  commissionDeadlineMet constitutedOn electedUnderArt8n4 && titleDeadlineMet r issuedOn electedUnderArt8n4

/-- Source: Lei 91/1995 [corpo] art. 57 n.º 2 (vigor 2021-11-05). The câmara may delimit the AUGI fixing municipal
initiative without the support of the joint administration, if it does so by 31 Dec 2024. -/
def municipalInitiativeAllowed (delimitedOn : Date) : Bool :=
  decide (delimitedOn ≤ municipalDelimitationDeadline)

/-- The commission deadline falls two years before the title deadline. -/
theorem commission_deadline_before_title : commissionDeadline < titleDeadline := by decide

/-- The commission deadline is exactly inclusive: the last day is in time and the next day is not. -/
theorem commission_last_day :
    commissionDeadlineMet (some ⟨2024, 12, 31⟩) false = true ∧
    commissionDeadlineMet (some ⟨2025, 1, 1⟩) false = false := by
  decide

/-- Exemption of n.º 3 always meets the commission deadline, whatever the date (or absence) of constitution. -/
theorem exempt_commission_always_ok (c : Option Date) : commissionDeadlineMet c true = true := by
  simp [commissionDeadlineMet]

/-- Under the narrow reading the exemption does not help with the title deadline. -/
theorem narrow_exemption_keeps_title (i : Option Date) :
    titleDeadlineMet .narrow i true = titleDeadlineMet .narrow i false := by
  simp [titleDeadlineMet]

/-- The two readings differ exactly for AUGI with a commission elected under art. 8.º n.º 4 and a title missing or late. -/
theorem readings_differ_iff (c i : Option Date) (e : Bool) :
    meetsArt57 .narrow c i e ≠ meetsArt57 .broad c i e ↔
      e = true ∧ titleDeadlineMet .narrow i true = false := by
  cases e <;> simp [meetsArt57, titleDeadlineMet, commissionDeadlineMet]

/-- Meeting the deadlines is monotone in the dates: an earlier constitution is never worse. -/
theorem commission_monotone (d d' : Date) (h : d ≤ d') (e : Bool)
    (ok : commissionDeadlineMet (some d') e = true) : commissionDeadlineMet (some d) e = true := by
  simp only [commissionDeadlineMet, Bool.or_eq_true, decide_eq_true_eq] at ok ⊢
  cases ok with
  | inl h1 => exact Or.inl h1
  | inr h2 =>
    right
    have h' : d.key ≤ d'.key := h
    have h2' : d'.key ≤ commissionDeadline.key := h2
    show d.key ≤ commissionDeadline.key
    omega

/-- Delimitation by municipal initiative is allowed on 2024-12-31 and not on 2025-01-01. -/
theorem municipal_cliff :
    municipalInitiativeAllowed ⟨2024, 12, 31⟩ = true ∧ municipalInitiativeAllowed ⟨2025, 1, 1⟩ = false := by
  decide

end Law.Acts.Lei_91_1995.P002
