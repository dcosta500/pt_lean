import Law.Insolvencia.CIRE

/-!
# CIRE — duty to file and qualification of the insolvency (DL 53/2004, anexo)

Sections 1 and 9 of `Law.Insolvencia.CIRE`, with the same namespace.

## Formalized
* The duty to file: art. 18 n.ºs 1–3 and art. 20 n.º 1 g).
* The qualification: art. 186 n.ºs 1–3, 5; art. 188 n.ºs 1, 3; art. 189 n.º 2; art. 191 n.º 1 a)
  and c).

## Findings
* `deadline_never_later`, `deadline_capped`, `g_duration_gap_examples`, `inhib_bounds`,
  `limited_deadline_shorter` and `limited_keeps_credits`, described in the header of
  `Law.Insolvencia.CIRE`.

## Other properties
* `n5_consistent`: art. 186 n.º 5 agrees with art. 18 n.º 2 b).

## Triaged out
* Listed in the header of `Law.Insolvencia.CIRE`.
-/

namespace Law.Insolvencia.CIRE
open Law Date

/-! ## 1. Insolvency situation and the duty to file (arts. 3, 18, 20) -/

/-- Filing deadline (day number): 30 days after (actual or due) knowledge.
Source: DL 53/2004 [anexo] art. 18 n.º 1 (vigor 2022-04-11) "O devedor deve requerer a declaração da
sua insolvência dentro dos 30 dias seguintes à data do conhecimento da situação de insolvência, tal
como descrita no n.º 1 do artigo 3.º, ou à data em que devesse conhecê-la." -/
def fileDeadline (knowledge : Date) : Nat := knowledge.toDays + 30

/-- Debtor profile for the filing duty. -/
structure Debtor where
  natural : Bool        -- pessoa singular
  entrepreneur : Bool   -- titular de uma empresa
  inPERSuspension : Bool -- apresentado a PER durante a suspensão do art. 17.º-E n.ºs 1–2
  deriving DecidableEq, Repr

/-- Whether the duty to file applies.
Source: DL 53/2004 [anexo] art. 18 n.º 2 a)–b) (vigor 2022-04-11) "Excetuam-se do dever de
apresentação à insolvência: a) As empresas que se tenham apresentado a processo especial de
revitalização durante o período de suspensão …; b) As pessoas singulares que não sejam titulares de
uma empresa na data em que incorram em situação de insolvência." -/
def dutyToFile (d : Debtor) : Bool :=
  !d.inPERSuspension && !(d.natural && !d.entrepreneur)

/-- Knowledge date taking into account the irrebuttable presumption for enterprise holders:
knowledge is deemed acquired three months after the start `d0` of a generalized default of one of
the types of art. 20 n.º 1 g).
Source: DL 53/2004 [anexo] art. 18 n.º 3 (vigor 2022-04-11) "Quando o devedor seja titular de uma
empresa, presume-se de forma inilidível o conhecimento da situação de insolvência decorridos pelo
menos três meses sobre o incumprimento generalizado de obrigações de algum dos tipos referidos na
alínea g) do n.º 1 do artigo 20.º" -/
def deemedKnowledge (d : Debtor) (actual : Date) (d0 : Option Date) : Date :=
  match d0 with
  | none => actual
  | some s =>
    if d.entrepreneur && (addMonths s 3).toDays < actual.toDays then addMonths s 3 else actual

/-- The 18 n.º 3 presumption can only advance the deadline, never postpone it. -/
theorem deadline_never_later (d : Debtor) (actual : Date) (d0 : Option Date) :
    fileDeadline (deemedKnowledge d actual d0) ≤ fileDeadline actual := by
  unfold fileDeadline deemedKnowledge
  cases d0 with
  | none => exact Nat.le_refl _
  | some s =>
    simp only
    split
    · rename_i h
      simp only [Bool.and_eq_true, decide_eq_true_eq] at h
      omega
    · omega

/-- For an enterprise holder, the filing deadline never exceeds 3 months + 30 days after the start
of a generalized 20 n.º 1 g) default, whatever the actual knowledge date. -/
theorem deadline_capped (d : Debtor) (he : d.entrepreneur = true) (actual s : Date) :
    fileDeadline (deemedKnowledge d actual (some s)) ≤ (addMonths s 3).toDays + 30 := by
  unfold fileDeadline deemedKnowledge
  simp only [he, Bool.true_and]
  split
  · omega
  · rename_i h
    simp only [decide_eq_true_eq] at h
    omega

/-- Creditor standing on ground g) under the *duration* reading ("incumprimento generalizado, nos
últimos seis meses" = a default that has lasted six months): standing arises at `d0 + 6 months`.
Source: DL 53/2004 [anexo] art. 20 n.º 1 g) (vigor 2004-09-15) "Incumprimento generalizado, nos
últimos seis meses, de dívidas de algum dos seguintes tipos: i) Tributárias; ii) De contribuições
e quotizações para a segurança social; iii) Dívidas emergentes de contrato de trabalho …; iv)
Rendas …" -/
def standingGDuration (d0 : Date) : Nat := (addMonths d0 6).toDays

/-- Under the duration reading of 20 n.º 1 g), the debtor's own filing deadline (18 n.º 3: 3
months + 30 days) expires before creditors acquire standing on that ground (6 months): e.g. a
default starting 31 Jan 2026 gives a deadline of 30 May 2026 (30 Apr + 30 days) vs standing on 31
Jul 2026; likewise for defaults starting 31 Aug 2026 and 30 Nov 2027 (checked by evaluation). -/
theorem g_duration_gap_examples :
    (addMonths ⟨2026, 1, 31⟩ 3).toDays + 30 < standingGDuration ⟨2026, 1, 31⟩ ∧
    (addMonths ⟨2026, 8, 31⟩ 3).toDays + 30 < standingGDuration ⟨2026, 8, 31⟩ ∧
    (addMonths ⟨2027, 11, 30⟩ 3).toDays + 30 < standingGDuration ⟨2027, 11, 30⟩ := by decide

/-! ## 9. Qualification of insolvency (arts. 186–189, 191) -/

/-- Inhibition frame (years), both for administering third-party assets and for trade/office.
Source: DL 53/2004 [anexo] art. 189 n.º 2 b) (vigor 2022-04-11) "Decretar a inibição das pessoas
afetadas para administrarem patrimónios de terceiros, por um período de 2 a 10 anos"; c) "Declarar
essas pessoas inibidas para o exercício do comércio durante um período de 2 a 10 anos …" -/
def inhibMin : Nat := 2
def inhibMax : Nat := 10
def inhibOK (y : Nat) : Prop := inhibMin ≤ y ∧ y ≤ inhibMax

/-- End of an inhibition of `y` years from the final judgment `t` (art. 279 c)). -/
def inhibEnd (t : Date) (y : Nat) : Date := addMonths t (12 * y)

/-- For every judgment date and every admissible length, the inhibition ends between the 2-year and
the 10-year anniversaries, and longer inhibitions never end earlier. -/
theorem inhib_bounds (t : Date) (y : Nat) (h : inhibOK y) :
    (inhibEnd t inhibMin).key ≤ (inhibEnd t y).key ∧
    (inhibEnd t y).key ≤ (inhibEnd t inhibMax).key := by
  simp only [inhibOK, inhibMin, inhibMax] at h
  exact ⟨addMonths_le_len t (by simp only [inhibMin]; omega),
    addMonths_le_len t (by simp only [inhibMax]; omega)⟩

/-- Effects of the culpable-insolvency judgment. -/
inductive Effect189 | identify | inhibAdmin | inhibCommerce | lossCredits | indemnify
  deriving DecidableEq, Repr

/-- Full incident.
Source: DL 53/2004 [anexo] art. 189 n.º 2 a)–e) (vigor 2022-04-11). -/
def effectsFull : List Effect189 :=
  [.identify, .inhibAdmin, .inhibCommerce, .lossCredits, .indemnify]

/-- Limited incident (insufficient estate).
Source: DL 53/2004 [anexo] art. 191 n.º 1 c) (vigor 2017-07-01) "Da sentença que qualifique a
insolvência como culposa constam apenas as menções referidas nas alíneas a) a c) e e) do n.º 2 do
artigo 189.º" -/
def effectsLimited : List Effect189 := [.identify, .inhibAdmin, .inhibCommerce, .indemnify]

/-- In the limited incident the affected persons keep their own credits on the insolvency (no 189
n.º 2 d) forfeiture) while remaining liable to indemnify the creditors (e)). -/
theorem limited_keeps_credits :
    (∀ e ∈ effectsLimited, e ∈ effectsFull) ∧ Effect189.lossCredits ∉ effectsLimited ∧
      Effect189.indemnify ∈ effectsLimited := by decide

/-- Deadlines (in days from the declaration judgment) to allege culpability: full incident 15 days
after the report assembly (held between day 45 and day 60) or, if the assembly is dispensed, 15
days after the filing of the art. 155 report (188 n.º 1 names its own reference date there, so the
day-45 rule of 36 n.º 4 is not used; the report-filing day is an input), limited incident 45 days.
Source: DL 53/2004 [anexo] art. 188 n.º 1 (vigor 2022-04-11) "… no prazo perentório de 15 dias
após a assembleia de apreciação do relatório ou, no caso de dispensa da realização desta, após a
junção aos autos do relatório a que se refere o artigo 155.º …"
Source: DL 53/2004 [anexo] art. 36 n.º 1 n) (vigor 2017-07-01) "Designa dia e hora, entre os 45 e
os 60 dias subsequentes, para a realização da reunião da assembleia de credores …"
Source: DL 53/2004 [anexo] art. 191 n.º 1 a) (vigor 2017-07-01) "… é, nos casos do n.º 1 do
artigo 39.º, de 45 dias contados da data da sentença de declaração de insolvência". -/
def allegeFull (reference : Nat) : Nat := reference + 15
def allegeLimited : Nat := 45

/-- When the report assembly is held, the limited incident's deadline is always shorter (by 15–30
days) than the full one. (With the assembly dispensed the comparison depends on the report-filing
day, which the Code does not fix.) -/
theorem limited_deadline_shorter (assembly : Nat) (h : 45 ≤ assembly ∧ assembly ≤ 60) :
    allegeLimited + 15 ≤ allegeFull assembly ∧ allegeFull assembly ≤ allegeLimited + 30 := by
  unfold allegeFull allegeLimited; omega

/-- Extension of the 15 days is capped at six months after the assembly.
Source: DL 53/2004 [anexo] art. 188 n.º 3 (vigor 2022-04-11) "A prorrogação prevista no número
anterior não pode, em caso algum, exceder os seis meses após a assembleia de apreciação do
relatório …" -/
def allegeExtendedMax (assemblyDate : Date) : Date := addMonths assemblyDate 6

/-- Culpable insolvency, general clause (186 n.º 1) and the *iuris et de iure* list (186 n.º 2);
the n.º 3 presumption only supplies the grave fault (reading "presume-se unicamente a existência
de culpa grave"), causation must still be shown.
Source: DL 53/2004 [anexo] art. 186 n.ºs 1–3 (vigor 2022-04-11). -/
def culpable (s actDate : Date) (dolusOrGrave causal n2Fact n3Omission : Bool) : Prop :=
  n2Fact = true ∨
    (inWin s win186 actDate ∧ (dolusOrGrave = true ∨ n3Omission = true) ∧ causal = true)

/-- The mere delay in filing by a natural person not obliged to file never makes the insolvency
culpable.
Source: DL 53/2004 [anexo] art. 186 n.º 5 (vigor 2022-04-11) "Se a pessoa singular insolvente não
estiver obrigada a apresentar-se à insolvência, esta não será considerada culposa em virtude da mera
omissão ou retardamento na apresentação, ainda que determinante de um agravamento da situação
económica do insolvente." -/
def n3OmissionFiling (d : Debtor) (lateFiling : Bool) : Bool := dutyToFile d && lateFiling

/-- 186 n.º 5 is consistent with 18 n.º 2 b): the non-filing presumption never fires for a
non-entrepreneur natural person. -/
theorem n5_consistent (d : Debtor) (hn : d.natural = true) (he : d.entrepreneur = false)
    (late : Bool) :
    n3OmissionFiling d late = false := by
  simp [n3OmissionFiling, dutyToFile, hn, he]

end Law.Insolvencia.CIRE
