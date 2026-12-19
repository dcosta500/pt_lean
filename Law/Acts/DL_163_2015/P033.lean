import Law.Common

/-!
# DL 163/2015 art. 20: civil aeronautical offences under Implementing Regulation (EU) 1207/2011 (surveillance)

## Articles formalized
20 (classification of the infringements of Regulation (UE) 1207/2011 as "muito graves" (n.º 1), "graves" (n.º 2) and
"leves" (n.º 3), with the party liable for each alínea and the dated equipment duties of n.º 2 g), h), i), t) and the
dated assessment duty of n.º 1 g)).

## Modelling choices and readings
* Each live alínea is a constructor of `Offence`; the alíneas "(Revogada.)" (n.º 1 c) to f), n.º 2 d) to f)) are not
  offences and have no constructor. `gravity` gives the class, `party` the addressee named in the alínea
  (1 h) names none: `anyone`).
* The fine frames belong to DL 10/2004 and are not restated here; only the class is encoded.
* "assegurar, até D" is breached when the aircraft was not equipped on day D (inclusive). The date of equipment is an
  input (`equippedOn : Option Date`).
* n.º 2 t): the later deadline (2023-06-07) covers aircraft of art. 5 n.º 5 b) or c) of the Regulation whose first
  certificate of airworthiness predates 2020-12-07; the "sem prejuízo" clause is read as conditions of the extension:
  retrofit programme established before 2020-12-07 and no EU funding (`graceApplies`).
* The membership of an aircraft in art. 5 n.º 5 a)/b)/c) or n.º 6 of the Regulation is an input (`Cat`).

## Notes (not findings)
* n.º 2 h) and i) carry only the 2020-12-07 deadline, with no exception for the aircraft covered by n.º 2 t). Read
  literally, an older aircraft of category b) equipped in 2022 under a retrofit programme breaches h) while it is within
  the grace of t) (`literal_h_vs_t`). Both are "graves", and t) is the specific rule, so it is read as lex specialis
  (`breach2h_specific` excludes those aircraft); no finding.
* n.º 2 c) (no formal agreement at all) is "grave" while n.º 3 a) (an agreement not conforming to annex IV) is "leve"
  (`no_agreement_heavier`): consistent gradation.
* n.º 1 g): the deadline of 5 February 2015 is earlier than the publication of DL 163/2015 (Diário da República of
  2015-08-17, per the DB header): it can only reach an omission still continuing after entry into force
  (`deadline1g_before_publication`).
* n.º 2 i) lists the amending regulations only up to 2017/386 while g), h) also list 2020/587: drafting slip, no effect.

## Left out
The content of the duties under the Regulation (performance requirements, annexes), which are not in the DB text.
-/

namespace Law.Acts.DL_163_2015.P033

open Law

/-- Gravity classes of civil aeronautical offences. -/
inductive Gravity | leve | grave | muitoGrave
  deriving DecidableEq, Repr

/-- Rank of a gravity class (leve < grave < muito grave). -/
def Gravity.rank : Gravity → Nat
  | .leve => 0 | .grave => 1 | .muitoGrave => 2

/-- Addressees named in the alíneas. -/
inductive Party | ansp | atsp | operator | manufacturer | notifiedBody | anyone
  deriving DecidableEq, Repr

/-- The live (not revoked) alíneas of art. 20, labelled by n.º and alínea. -/
inductive Offence
  | n1a | n1b | n1g | n1h | n1i
  | n2a | n2b | n2c | n2g | n2h | n2i | n2j | n2k | n2l | n2m | n2n | n2o | n2p | n2q | n2r | n2s | n2t
  | n3a | n3b | n3c | n3d
  deriving DecidableEq, Repr

/-- Source: DL 163/2015 [corpo] art. 20 n.º 1 (vigor 2020-11-05). Gravity class of each live alínea (n.º 1 muito grave,
n.º 2 grave, n.º 3 leve). -/
def gravity : Offence → Gravity
  | .n1a | .n1b | .n1g | .n1h | .n1i => .muitoGrave
  | .n3a | .n3b | .n3c | .n3d => .leve
  | _ => .grave

/-- Source: DL 163/2015 [corpo] art. 20 n.º 2 (vigor 2020-11-05). Party liable under each alínea. -/
def party : Offence → Party
  | .n1a | .n1b | .n1i | .n2a | .n2b | .n2c | .n2k | .n2n | .n2o | .n2q | .n2r | .n3a => .ansp
  | .n3c => .atsp
  | .n1g | .n2g | .n2h | .n2i | .n2j | .n2s | .n2t | .n3b | .n3d => .operator
  | .n2m => .manufacturer
  | .n2p => .notifiedBody
  | .n1h | .n2l => .anyone

/-- Source: DL 163/2015 [corpo] art. 20 n.º 1 g) (vigor 2020-11-05). Deadline for the safety assessment of existing
systems: 5 February 2015. -/
def deadline1g : Date := ⟨2015, 2, 5⟩

/-- Source: DL 163/2015 [corpo] art. 20 n.º 1 g) (vigor 2020-11-05). Operator breaches 1 g) if the assessment of existing
systems was not done by 5 February 2015 (`doneOn` = date it was done, if ever). -/
def breach1g (doneOn : Option Date) : Bool :=
  match doneOn with
  | none => true
  | some d => !decide (d ≤ deadline1g)

/-- Source: DL 163/2015 [corpo] art. 20 n.º 1 h) (vigor 2020-11-05). Changing or introducing a system without a prior
safety assessment. -/
def breach1h (changedSystem assessedBefore : Bool) : Bool := changedSystem && !assessedBefore

/-- Date of publication of DL 163/2015 (Diário da República n.º 159/2015, Série I, 2015-08-17, DB header). -/
def publication : Date := ⟨2015, 8, 17⟩

/-- Aircraft categories of art. 5 n.º 5 a), b), c) and n.º 6 of Regulation 1207/2011 (input). -/
inductive Cat | a | b | c | n6 | other
  deriving DecidableEq, Repr

/-- Facts about an aircraft relevant to n.º 2 g), h), i), t). -/
structure Aircraft where
  cat : Cat
  firstCofA : Date
  equippedOn : Option Date
  retrofitProgramBefore2020 : Bool
  euFunded : Bool
  deriving Repr

/-- Source: DL 163/2015 [corpo] art. 20 n.º 2 g) (vigor 2020-11-05). Main equipment deadline of n.º 2 g), h), i):
7 December 2020. -/
def deadline2020 : Date := ⟨2020, 12, 7⟩

/-- Source: DL 163/2015 [corpo] art. 20 n.º 2 t) (vigor 2020-11-05). Extended deadline for older aircraft: 7 June 2023. -/
def deadline2023 : Date := ⟨2023, 6, 7⟩

/-- Equipped on or before day `d`. -/
def equippedBy (ac : Aircraft) (d : Date) : Bool :=
  match ac.equippedOn with
  | none => false
  | some e => decide (e ≤ d)

/-- Source: DL 163/2015 [corpo] art. 20 n.º 2 t) (vigor 2020-11-05). The extension applies: first certificate of
airworthiness before 2020-12-07, retrofit programme established before that date, and no EU funding. -/
def graceApplies (ac : Aircraft) : Bool :=
  decide (ac.firstCofA < deadline2020) && ac.retrofitProgramBefore2020 && !ac.euFunded

/-- Source: DL 163/2015 [corpo] art. 20 n.º 2 g) (vigor 2020-11-05). Literal breach of g), h) or i): aircraft of
art. 5 n.º 5 a), b) or c) not equipped by 2020-12-07. -/
def breach2ghi_literal (ac : Aircraft) : Bool :=
  (ac.cat == .a || ac.cat == .b || ac.cat == .c) && !equippedBy ac deadline2020

/-- Source: DL 163/2015 [corpo] art. 20 n.º 2 t) (vigor 2020-11-05). Breach of t): aircraft of art. 5 n.º 5 b) or c)
with first certificate before 2020-12-07 not equipped by 2023-06-07, or not entitled to the extension (no retrofit
programme, or EU-funded) and not equipped by 2020-12-07. -/
def breach2t (ac : Aircraft) : Bool :=
  (ac.cat == .b || ac.cat == .c) && decide (ac.firstCofA < deadline2020) &&
    (if graceApplies ac then !equippedBy ac deadline2023 else !equippedBy ac deadline2020)

/-- Source: DL 163/2015 [corpo] art. 20 n.º 2 h) (vigor 2020-11-05). Breach of g)/h)/i) read with t) as lex specialis:
aircraft within the extension are judged only by t). -/
def breach2ghi_specific (ac : Aircraft) : Bool :=
  breach2ghi_literal ac && !((ac.cat == .b || ac.cat == .c) && graceApplies ac)

/-- Source: DL 163/2015 [corpo] art. 20 n.º 3 d) (vigor 2020-11-05). Operator of an aircraft not equipped per art. 5
n.º 5 who omits the SUR/EUADSBX, SUR/EUEHSX or SUR/EUELSX indicators in item 18 of the flight plan. -/
def breach3d (notEquipped indicatorFiled : Bool) : Bool := notEquipped && !indicatorFiled

/-! ## Theorems -/

/-- The aircraft-equipment offences of n.º 2 g)–j), t) are "graves", the flight-plan indicator omission of n.º 3 d) "leve". -/
theorem equipment_grave_flightplan_leve :
    [Offence.n2g, .n2h, .n2i, .n2j, .n2t].all (gravity · = .grave) ∧ gravity .n3d = .leve := by decide

/-- No formal agreement (n.º 2 c)) is punished more heavily than a non-conforming one (n.º 3 a)). -/
theorem no_agreement_heavier : (gravity .n3a).rank < (gravity .n2c).rank := by decide

/-- Every muito grave offence is addressed to an air navigation service provider or operator, or to anyone (1 h)). -/
theorem muitoGrave_parties :
    ∀ o, gravity o = .muitoGrave → party o = .ansp ∨ party o = .operator ∨ party o = .anyone := by
  intro o; cases o <;> decide

/-- The deadline of n.º 1 g) precedes the publication of the decree-law. -/
theorem deadline1g_before_publication : deadline1g < publication := by decide

/-- The extended deadline of t) is later than the general deadline. -/
theorem t_deadline_later : deadline2020 < deadline2023 := by decide

/-- Literal reading of h) and t) differ: an older category-b aircraft with a retrofit programme, equipped in 2022,
breaches h) literally but not t), and not h) read with t) as lex specialis. -/
theorem literal_h_vs_t :
    let ac : Aircraft := ⟨.b, ⟨2015, 1, 1⟩, some ⟨2022, 1, 1⟩, true, false⟩
    breach2ghi_literal ac = true ∧ breach2t ac = false ∧ breach2ghi_specific ac = false := by decide

/-- With lex specialis, an aircraft within the extension never breaches g)/h)/i). -/
theorem breach2h_specific (ac : Aircraft) (hc : ac.cat = .b ∨ ac.cat = .c) (hg : graceApplies ac = true) :
    breach2ghi_specific ac = false := by
  unfold breach2ghi_specific
  rcases hc with h | h <;> simp [h, hg]

/-- Without the extension, t) and the literal g)/h)/i) coincide on older b)/c) aircraft. -/
theorem no_grace_same (ac : Aircraft) (hc : ac.cat = .b ∨ ac.cat = .c)
    (hd : decide (ac.firstCofA < deadline2020) = true) (hg : graceApplies ac = false) :
    breach2t ac = breach2ghi_literal ac := by
  unfold breach2t breach2ghi_literal
  rcases hc with h | h <;> simp [h, hd, hg]

/-- An aircraft equipped by 2020-12-07 breaches neither g)/h)/i) nor t). -/
theorem equipped_early_safe (ac : Aircraft) (h : equippedBy ac deadline2020 = true) :
    breach2ghi_literal ac = false ∧ breach2t ac = false := by
  have h23 : equippedBy ac deadline2023 = true := by
    unfold equippedBy at *
    cases he : ac.equippedOn with
    | none => simp [he] at h
    | some e =>
      simp [he] at h ⊢
      have := t_deadline_later
      show e.key ≤ deadline2023.key
      exact Nat.le_trans h (Nat.le_of_lt this)
  unfold breach2ghi_literal breach2t
  simp [h, h23]

end Law.Acts.DL_163_2015.P033
