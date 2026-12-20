import Law.Common
import Law.Coimas.Ambiente

/-!
# DL 107/2009 (protection of public-water reservoirs, lagoons and lakes): zones, conditioned and
# prohibited activities, authorisation procedure, contra-ordenações, validity of opinions

## Articles formalized
12 (width of the zona terrestre de protecção: 500 m, PEOT adjustment up to 1000 m or below 500 m
keeping the zona reservada; 500 m downstream strip for albufeiras), 20 (activities subject to the
binding opinion of the ARH; 25-day / 15-day opinion periods with tacit approval; RJUE periods for
urbanistic operations; forestry needs AFN authorisation preceded by a favourable ARH opinion;
agricultural activities with the same effects are barred), 21 (activities prohibited in the zona
reservada, the art. 22 works exception, the fence exception; POAAP extension of the fertiliser ban
to a strip wider than 100 m), 26 (lagoons and lakes: which albufeira provisions apply; coastal
lagoon aquaculture regime and its 25-day opinion; navigation restriction motives), 27 (authorisation
procedure: 25-day tacit approval, 10-day completeness check with suspension, 30-day reply period
and liminar dismissal; most restrictive regime prevails), 28 (REN: 5-day forwarding, 25-day period
counted from the CCDR's receipt; most restrictive regime prevails), 31 (classification of the
contra-ordenações into leve / grave / muito grave under Lei 50/2006, "sem prejuízo de sanção mais
grave" under DL 226-A/2007, attempt only for grave / muito grave with halved limits, priority of
special regimes), 32 n.º 2 (publicity when the coima exceeds half the abstract maximum), 33
(competence of ARH, municipalities and maritime authorities by alínea), 35 n.ºs 3 and 5 (one-year
lapse of ARH authorisations/opinions; nullity), 41 (entry into force 15 days after publication).

## Modelling choices and readings
* Distances are whole metres. The zona reservada width (100 m) is taken from art. 3 v) (read this
  session) and defined locally.
* Day counts of administrative periods are `Nat` inputs counted by the caller; the statute only says
  "dias". The generic `silenceOutcome` encodes "entendendo-se como deferimento a ausência de
  pronúncia dentro do referido prazo": an express answer given within the period counts; an express
  answer after it does not undo the tacit approval (reading).
* Art. 20 n.º 2 / n.º 3: for urbanistic operations the RJUE periods apply ("sem prejuízo" in n.º 3);
  the RJUE period is a parameter (RJUE not read this session).
* Art. 21: the exception "obras que venham a ser autorizadas nos termos do artigo 22.º" is applied
  to the items that are works (a), b), c), e), h)); reading.
* Art. 27: a request for elements (n.º 5) or a conference convocation (n.º 6) suspends the 25-day
  decision period only if made within 10 days of receipt; the suspension lasts until the elements
  arrive (or the conference clears all doubts). A request made after day 10 has no suspensive effect
  (reading of "No prazo de 10 dias").
* Art. 31 is modelled by paragraph and printed alínea letter. Frames are those of Lei 50/2006 art. 22
  (`Law.Coimas.Ambiente.t15`, current text; the reference is dynamic). Attempt (n.º 4) halves both
  limits; it is not punishable for n.ºs 1 and 6 (leve).
* Art. 32 n.º 2: the "montante máximo da coima abstractamente aplicável" for an attempt is read as
  the halved maximum.
* Art. 35 n.º 3: "decorrido um ano" is one calendar year (29 February → 28 February).

## Findings
* `art31_organic_fertiliser_two_gravities`: depends on the reading. Art. 31 n.º 2 ab) makes a grave
  offence of «A aplicação, na zona reservada ou na zona terrestre de protecção, de fertilizantes
  orgânicos no solo», and n.º 3 x) a muito grave one of «O emprego ou armazenamento, na zona
  terrestre de protecção, […] de adubos ou fertilizantes orgânicos ou químicos». N.º 7 resolves only
  the concurrence with special regimes.
  - both cover the same conduct, the zona reservada being part of the zona terrestre de protecção
    (arts. 3 v), x), 21): it has two gravities, with different frames (e.g. singular, negligence:
    2 000–20 000 € and 10 000–100 000 €);
  - n.º 2 ab) is the special rule for organic fertilisers applied to the soil, and n.º 3 x) is left
    with the storage and the other products: only the grave frame applies. No defect.

## Notes (not findings)
* Art. 31 n.º 3 prints two alíneas q) and no r) (DB text). Both q) are muito grave and both fall in
  the municipal range "o) a v)" of art. 33 n.º 2, so nothing turns on it (`art33_both_q_municipal`).
* Art. 31 n.º 2 u) (golf, ZTP, grave) and n.º 3 ai) (golf, zona reservada, muito grave) overlap in
  the zona reservada, unlike n.º 2 p) and ac) which say "fora da zona reservada"; specialty (zone
  subset) resolves it (`art31_golf_overlap`).
* Art. 31 n.º 3 x) (any use or storage of fertilisers in the ZTP) swallows the conditions of n.º 3
  z), aa), ab); all are muito grave, so harmless.
* Art. 12 n.º 4 sets no bounds on the PEOT adjustment of the downstream strip.
* Art. 26 n.º 4 repeats the measuring line of art. 3 v) for lagoons; redundant.

## Left out
Art. 12 n.º 1, art. 26 n.º 5 (objectives), art. 27 n.ºs 1–3, 10 and art. 28 n.ºs 1, 4–6 (procedure
and competence), art. 32 n.ºs 1, 3 (accessory sanctions "sempre que a gravidade … o justifique": a
Bool input only), art. 33 n.º 4, art. 35 n.ºs 1, 2, 4 (non-preclusion, binding effect, grounds).
-/

namespace Law.Acts.DL_107_2009.P007

open Law
open Law.Coimas.Ambiente (Grav Who Cul Frame t15)

/-! ## Art. 41 — entry into force -/

/-- Publication date of DL 107/2009 (Diário da República n.º 94/2009, Série I de 2009-05-15). -/
def publication : Date := ⟨2009, 5, 15⟩

/-- Source: DL 107/2009 [decreto] art. 41 (vigor 1900-01-01). "entra em vigor 15 dias após a data da sua publicação". -/
def entryIntoForce : Date := publication.addDays 15

theorem art41_vigor : entryIntoForce = ⟨2009, 5, 30⟩ := by decide +kernel

/-! ## Art. 12 — zona terrestre de protecção -/

/-- Source: DL 107/2009 [decreto] art. 3 v) (vigor 1900-01-01). «Zona reservada»: "a faixa, medida na horizontal,
com a largura de 100 m" (metres). -/
def zonaReservadaWidth : Nat := 100

/-- Source: DL 107/2009 [decreto] art. 12 n.º 2 (vigor 1900-01-01). Default width "500 m"; with a plano especial
de ordenamento do território the width may be adjusted (`adjusted`). -/
def art12_width (peot : Bool) (adjusted : Option Nat) : Nat :=
  if peot then adjusted.getD 500 else 500

/-- Source: DL 107/2009 [decreto] art. 12 n.ºs 2, 3 (vigor 1900-01-01). A width is lawful when it is 500 m, or, with a
PEOT, at most 1000 m; a width below 500 m must still safeguard the zona reservada. -/
def art12_validWidth (peot : Bool) (w : Nat) : Bool :=
  w == 500 || (peot && w ≤ 1000 && (500 ≤ w || zonaReservadaWidth ≤ w))

/-- Lawful widths: exactly 500 m without a PEOT; any width in [100, 1000] m with one. -/
theorem art12_valid_iff (peot : Bool) (w : Nat) :
    art12_validWidth peot w = true ↔ (w = 500 ∨ (peot = true ∧ 100 ≤ w ∧ w ≤ 1000)) := by
  cases peot <;> simp [art12_validWidth, zonaReservadaWidth] <;> omega

/-- Under any lawful width, a point in the zona reservada lies inside the zona terrestre de protecção. -/
theorem art12_reservada_inside (peot : Bool) (w d : Nat) (hv : art12_validWidth peot w = true)
    (hd : d ≤ zonaReservadaWidth) : d ≤ w := by
  have := (art12_valid_iff peot w).1 hv
  unfold zonaReservadaWidth at hd; omega

/-- Source: DL 107/2009 [decreto] art. 12 n.º 4 (vigor 1900-01-01). In albufeiras de águas públicas the ZTP also covers
"uma faixa de 500 m a jusante da barragem", adjustable by PEOT; 0 for lagoons and lakes. -/
def art12_downstreamStrip (albufeira peot : Bool) (adjusted : Option Nat) : Nat :=
  if albufeira then (if peot then adjusted.getD 500 else 500) else 0

/-! ## Generic tacit approval -/

/-- Outcome of an opinion or decision subject to "entendendo-se como deferimento a ausência de pronúncia dentro do
referido prazo": an express answer on day `d ≤ deadline` counts; otherwise favourable (tacit). -/
def silenceOutcome (expressDay : Option Nat) (favourable : Bool) (deadline : Nat) : Bool :=
  match expressDay with
  | some d => if d ≤ deadline then favourable else true
  | none => true

theorem silence_is_approval (deadline : Nat) (fav : Bool) : silenceOutcome none fav deadline = true := rfl

/-- Only an express, timely, unfavourable answer can block. -/
theorem silence_blocks_iff (e : Option Nat) (fav : Bool) (deadline : Nat) :
    silenceOutcome e fav deadline = false ↔ ∃ d, e = some d ∧ d ≤ deadline ∧ fav = false := by
  cases e with
  | none => simp [silenceOutcome]
  | some d => by_cases h : d ≤ deadline <;> simp [silenceOutcome, h]

/-! ## Art. 20 — conditioned activities in the ZTP of albufeiras -/

/-- Activities listed in art. 20 n.º 1 (with the facts each exception needs). -/
inductive Art20Act
  /-- a) tourist developments -/
  | turismo
  /-- b) golf courses; `aia` = subject to environmental impact assessment -/
  | golfe (aia : Bool)
  /-- c) industrial establishments; `excepted` = those of Lei da Água art. 20 n.º 3 a) or art. 19 n.º 3 h) -/
  | industrial (excepted : Bool)
  /-- d) livestock holdings; `excepted` = those of Lei da Água art. 20 n.º 3 b) -/
  | pecuaria (excepted : Bool)
  /-- e) industrial parks / business areas -/
  | parqueIndustrial
  /-- f) urbanistic operations, subdivisions, demolitions -/
  | urbanistica
  /-- g) prospecting, research and exploitation of mineral masses -/
  | massasMinerais
  /-- h) occasional camps; `organised` = under programmes organised for that purpose -/
  | acampamento (organised : Bool)
  | other
  deriving DecidableEq, Repr

/-- Source: DL 107/2009 [decreto] art. 20 n.º 1 (vigor 2010-06-28). Activities "sujeitas a parecer prévio vinculativo
da ARH territorialmente competente", with the exceptions of b), c), d), h). -/
def art20_needsOpinion : Art20Act → Bool
  | .turismo => true
  | .golfe aia => !aia
  | .industrial ex => !ex
  | .pecuaria ex => !ex
  | .parqueIndustrial => true
  | .urbanistica => true
  | .massasMinerais => true
  | .acampamento org => org
  | .other => false

/-- Source: DL 107/2009 [decreto] art. 20 n.ºs 2, 3 (vigor 2010-06-28). Opinion period: the RJUE periods (arts. 13 to
13-B, parameter `rjueDays`) for urbanistic operations; otherwise "25 dias contados da recepção do processo". -/
def art20_opinionDeadline (a : Art20Act) (rjueDays : Nat) : Nat :=
  if a == .urbanistica then rjueDays else 25

/-- Source: DL 107/2009 [decreto] art. 20 n.ºs 1, 3 (vigor 2010-06-28). The activity may proceed (as far as this
article goes) when no opinion is needed or the binding opinion is favourable, expressly or tacitly. -/
def art20_mayProceed (a : Art20Act) (rjueDays : Nat) (expressDay : Option Nat) (fav : Bool) : Bool :=
  !art20_needsOpinion a || silenceOutcome expressDay fav (art20_opinionDeadline a rjueDays)

/-- Source: DL 107/2009 [decreto] art. 20 n.ºs 4, 5 (vigor 2010-06-28). Forestry with significant soil mobilisation,
risks for the water or erosion (`effects`) needs AFN authorisation "precedida de parecer prévio favorável da ARH",
the ARH opinion being due in 15 days with tacit approval. -/
def art20_forestryAllowed (effects : Bool) (arhDay : Option Nat) (arhFav afnAuth : Bool) : Bool :=
  !effects || (silenceOutcome arhDay arhFav 15 && afnAuth)

/-- Source: DL 107/2009 [decreto] art. 20 n.º 6 (vigor 2010-06-28). Agricultural activities "não podem implicar
significativas mobilizações do solo, representar riscos … ou conduzir ao aumento da erosão". -/
def art20_agricultureAllowed (effects : Bool) : Bool := !effects

/-- The same effects are an absolute bar for agriculture but only a licensing condition for forestry. -/
theorem art20_forestry_vs_agriculture :
    art20_agricultureAllowed true = false ∧ art20_forestryAllowed true none true true = true :=
  ⟨rfl, rfl⟩

/-- An AFN authorisation never suffices against a timely unfavourable ARH opinion. -/
theorem art20_arh_veto (d : Nat) (h : d ≤ 15) : art20_forestryAllowed true (some d) false true = false := by
  simp [art20_forestryAllowed, silenceOutcome, h]

/-! ## Art. 21 — prohibitions in the zona reservada -/

/-- Activities of art. 21 n.º 1 a) to m). -/
inductive Art21Act
  | loteamento | construcao | ampliacao | aquicultura | aterros
  /-- f) fences; `onlyAlternative` = the only viable alternative for the safety of people and property -/
  | vedacao (onlyAlternative : Bool)
  | gado | vias | massasMinerais | golfe | fertilizantesOrganicos | abandonoEmbarcacoes
  | other
  deriving DecidableEq, Repr

/-- Items that are works, to which the art. 22 exception can apply (reading). -/
def Art21Act.isWorks : Art21Act → Bool
  | .loteamento | .construcao | .ampliacao | .aterros | .vias => true
  | _ => false

/-- Source: DL 107/2009 [decreto] art. 21 n.º 1 (vigor 1900-01-01). Prohibited in the zona reservada "com excepção das
obras que venham a ser autorizadas nos termos do artigo 22.º"; fences excepted when the only viable alternative. -/
def art21_prohibited (a : Art21Act) (art22Authorised : Bool) : Bool :=
  match a with
  | .other => false
  | .vedacao only => !only
  | a => !(a.isWorks && art22Authorised)

/-- Source: DL 107/2009 [decreto] art. 21 n.º 2 (vigor 1900-01-01). A POAAP may extend the fertiliser ban to a strip
"com uma largura superior a 100 m"; without it the ban covers the zona reservada. -/
def art21_fertStrip (poaap : Option Nat) : Nat :=
  match poaap with
  | some w => if 100 < w then w else zonaReservadaWidth
  | none => zonaReservadaWidth

/-- The fertiliser ban always covers at least the zona reservada. -/
theorem art21_fertStrip_ge (p : Option Nat) : zonaReservadaWidth ≤ art21_fertStrip p := by
  cases p with
  | none => simp [art21_fertStrip]
  | some w => by_cases h : 100 < w <;> simp [art21_fertStrip, zonaReservadaWidth, h] <;> omega

/-- The fertiliser ban has no exception (art. 22 does not reach it). -/
theorem art21_fert_absolute (b : Bool) : art21_prohibited .fertilizantesOrganicos b = true := rfl

/-! ## Art. 26 — lagoons and lakes -/

/-- Provisions of the albufeira regime named in art. 26 n.ºs 2 and 3. -/
inductive Prov | a17_1c | a17_1f | a17_3 | a18_2a | a21_1d | a23 | a24 | otherAlbufeira
  deriving DecidableEq, Repr

/-- Source: DL 107/2009 [decreto] art. 26 n.ºs 1 to 3 (vigor 1900-01-01). Without a PEOT the albufeira regime applies
to lagoons and lakes, except art. 17 n.º 1 c), n.º 3, art. 18 n.º 2 a), arts. 23 and 24; for coastal lagoons also
except art. 17 n.º 1 f) and art. 21 n.º 1 d). With a PEOT, the plan governs (`false` here). -/
def art26_applies (peot coastal : Bool) : Prov → Bool
  | .a17_1c | .a17_3 | .a18_2a | .a23 | .a24 => false
  | .a17_1f | .a21_1d => !peot && !coastal
  | .otherAlbufeira => !peot

/-- Regime of aquaculture in coastal lagoons. -/
inductive AquaRegime | titulo | opinion (days : Nat) deriving DecidableEq, Repr

/-- Source: DL 107/2009 [decreto] art. 26 n.º 3 (vigor 1900-01-01). Aquaculture in coastal lagoons needs a water-use
title "se envolver utilização de recursos hídricos" or else a binding ARH opinion within 25 days (tacit approval). -/
def art26_aquaRegime (usesWater : Bool) : AquaRegime :=
  if usesWater then .titulo else .opinion 25

/-- Source: DL 107/2009 [decreto] art. 26 n.º 6 (vigor 1900-01-01). Recreational navigation may be restricted by
portaria only outside maritime jurisdiction and on one of the listed grounds (safety, sensitive ecosystems,
incompatibility with other uses, degradation or pollution). -/
def art26_navRestrictionAllowed (maritime safety ecosystems incompatibility pollution : Bool) : Bool :=
  !maritime && (safety || ecosystems || incompatibility || pollution)

/-! ## Arts. 27 and 28 — authorisation procedure -/

/-- Facts of an authorisation procedure, days counted from the ARH's receipt. -/
structure Art27Proc where
  /-- day of the request for elements (n.º 5) or conference convocation (n.º 6), if any -/
  requestDay : Option Nat
  /-- days from that request until all elements arrive or the conference clears all doubts -/
  replyDays : Nat
  /-- elements complete and sufficient -/
  sufficient : Bool
  deriving DecidableEq, Repr

/-- Source: DL 107/2009 [decreto] art. 27 n.º 5 (vigor 1900-01-01). The request suspends only if made "No prazo de 10
dias a contar da data da recepção". -/
def Art27Proc.suspends (p : Art27Proc) : Bool :=
  match p.requestDay with
  | some d => d ≤ 10
  | none => false

/-- Source: DL 107/2009 [decreto] art. 27 n.º 8 (vigor 1900-01-01). Liminar dismissal if the elements are not sent "no
prazo de 30 dias a contar da notificação" or are deficient or insufficient. -/
def art27_dismissed (p : Art27Proc) : Bool :=
  p.suspends && (30 < p.replyDays || !p.sufficient)

/-- Source: DL 107/2009 [decreto] art. 27 n.ºs 4, 5, 7 (vigor 1900-01-01). Decision period: "25 dias a contar da data
da sua recepção", suspended while the requested elements are outstanding. -/
def art27_deadline (p : Art27Proc) : Nat :=
  25 + (if p.suspends then p.replyDays else 0)

/-- Source: DL 107/2009 [decreto] art. 27 n.ºs 4, 8 (vigor 1900-01-01). Granted: not dismissed, and an express
favourable decision or silence within the (suspended) period. -/
def art27_granted (p : Art27Proc) (expressDay : Option Nat) (fav : Bool) : Bool :=
  !art27_dismissed p && silenceOutcome expressDay fav (art27_deadline p)

/-- Whenever the request is not dismissed, the tacit approval forms at the latest on day 55 after receipt. -/
theorem art27_deadline_le_55 (p : Art27Proc) (h : art27_dismissed p = false) : art27_deadline p ≤ 55 := by
  cases p with
  | mk r n s =>
    cases r with
    | none => simp [art27_deadline, Art27Proc.suspends]
    | some d =>
      by_cases hd : d ≤ 10
      · simp [art27_deadline, art27_dismissed, Art27Proc.suspends, hd] at h ⊢; omega
      · simp [art27_deadline, Art27Proc.suspends, hd]

/-- Source: DL 107/2009 [decreto] art. 27 n.º 9 (vigor 1900-01-01), art. 28 n.º 7 (vigor 1900-01-01). Where several
regimes (POAAP, POOC/POE, REN, classified areas) apply, "prevalece o regime mais restritivo": allowed only if
allowed under each. -/
def mostRestrictive (allowedUnder : List Bool) : Bool := allowedUnder.all id

/-- Source: DL 107/2009 [decreto] art. 28 n.ºs 2, 3 (vigor 1900-01-01). In REN areas the ARH forwards the request to
the CCDR "no prazo de cinco dias", and the 25-day period of art. 27 n.º 4 runs from the CCDR's receipt. Returns the
deadline counted from the ARH's receipt, and whether the forwarding was timely. -/
def art28_renDeadline (forwardDay transitDays : Nat) : Nat × Bool :=
  (forwardDay + transitDays + 25, decide (forwardDay ≤ 5))

/-- In REN areas the period always ends later than the plain 25 days, unless forwarding and delivery are immediate. -/
theorem art28_ren_later (f t : Nat) (h : 0 < f + t) : 25 < (art28_renDeadline f t).1 := by
  simp [art28_renDeadline]; omega

/-! ## Art. 31 — contra-ordenações -/

/-- Paragraphs of art. 31 that classify offences. -/
inductive Para | n1 | n2 | n3 | n6 deriving DecidableEq, Repr

/-- Source: DL 107/2009 [decreto] art. 31 n.ºs 1, 2, 3, 6 (vigor 1900-01-01). n.º 1 and n.º 6: "contra-ordenação
ambiental leve"; n.º 2: "grave"; n.º 3: "muito grave", "nos termos da Lei n.º 50/2006". -/
def Para.grav : Para → Grav
  | .n1 | .n6 => .leve
  | .n2 => .grave
  | .n3 => .mg

/-- Alínea letters in statutory order. -/
def alpha : List String :=
  ["a","b","c","d","e","f","g","h","i","j","l","m","n","o","p","q","r","s","t","u","v","x","z",
   "aa","ab","ac","ad","ae","af","ag","ah","ai","aj","al","am","an","ao","ap","aq","ar","as","at","au","av"]

def pos (s : String) : Nat := alpha.idxOf s

/-- Source: DL 107/2009 [decreto] art. 31 n.ºs 1 to 3 (vigor 1900-01-01). Printed alínea letters: n.º 1 a) to ae);
n.º 2 a) to av); n.º 3 a) to p), q), q), s) to z), aa) to ar) (the DB text prints q) twice and no r)). -/
def letters : Para → List String
  | .n1 => alpha.take 28
  | .n2 => alpha
  | .n3 => (alpha.take 16) ++ ["q"] ++ (alpha.drop 17).take 23
  | .n6 => []

theorem letters_counts :
    (letters .n1).length = 28 ∧ (letters .n2).length = 44 ∧ (letters .n3).length = 40 ∧
    (letters .n1).getLast? = some "ae" ∧ (letters .n2).getLast? = some "av" ∧
    (letters .n3).getLast? = some "ar" ∧ "r" ∉ letters .n3 := by decide

/-- Source: DL 107/2009 [decreto] art. 31 n.ºs 1, 2 (vigor 1900-01-01). "Sem prejuízo de sanção mais grave aplicável
por força do regime jurídico da utilização dos recursos hídricos" (DL 226-A/2007): the heavier class prevails. -/
def art31_class (p : Para) (other226A : Option Grav) : Grav :=
  match other226A with
  | some g => if p.grav.rank < g.rank then g else p.grav
  | none => p.grav

/-- Source: DL 107/2009 [decreto] art. 31 n.ºs 4, 5, 7 (vigor 1900-01-01). Applicable frame (cents, Lei 50/2006
art. 22): "A tentativa é punível nas contra-ordenações mencionadas nos n.os 2 e 3, sendo os limites … reduzidos a
metade"; "A negligência é sempre punível"; in concurrence with a special regime (RAN, forest, hunting, inland
fisheries …) that regime applies (`none` here). -/
def art31_frame (p : Para) (w : Who) (c : Cul) (attempt specialRegime : Bool) : Option Frame :=
  if specialRegime then none
  else
    let f := t15 p.grav w c
    if attempt then
      (if p == .n2 || p == .n3 then some ⟨f.lo / 2, f.hi / 2⟩ else none)
    else some f

/-- An attempted leve offence is not punishable. -/
theorem art31_attempt_leve_unpunished (w : Who) (c : Cul) :
    art31_frame .n1 w c true false = none ∧ art31_frame .n6 w c true false = none := by
  cases w <;> cases c <;> decide

/-- Negligence is punishable in every paragraph. -/
theorem art31_negligence_punishable (p : Para) (w : Who) : (art31_frame p w .neg false false).isSome := by
  cases p <;> cases w <;> decide

/-- For a singular person, the halved minimum of an attempted muito grave offence (5 000 €) is still at least the
minimum of a completed grave one, negligent or doloso (2 000 € / 4 000 €). -/
theorem art31_attempt_mg_above_grave (c : Cul) :
    (t15 .grave .sing c).lo ≤ (t15 .mg .sing .neg).lo / 2 := by cases c <;> decide

/-- Zones relevant to the fertiliser and golf offences. The zona reservada is part of the ZTP (art. 3 v), x);
art. 21 heading "zona reservada da zona terrestre de protecção"). -/
inductive Zone | planoAgua | reservada | ztpRest | outside deriving DecidableEq, Repr

def Zone.inZTP : Zone → Bool | .reservada | .ztpRest => true | _ => false

/-- Source: DL 107/2009 [decreto] art. 31 n.º 2 ab) (vigor 1900-01-01). "A aplicação, na zona reservada ou na zona
terrestre de protecção, de fertilizantes orgânicos no solo" — grave. -/
def n2ab (organic : Bool) (z : Zone) : Bool := organic && (z == .reservada || z.inZTP)

/-- Source: DL 107/2009 [decreto] art. 31 n.º 3 x) (vigor 1900-01-01). "O emprego ou armazenamento, na zona terrestre
de protecção, de pesticidas … ou de adubos ou fertilizantes orgânicos ou químicos" — muito grave. -/
def n3x (fertiliser : Bool) (z : Zone) : Bool := fertiliser && z.inZTP

/-- Classes under which a use of fertiliser falls. -/
def fertiliserClasses (organic : Bool) (z : Zone) : List Grav :=
  (if n2ab organic z then [Grav.grave] else []) ++ (if n3x true z then [Grav.mg] else [])

/-- Finding that depends on the reading: if art. 31 n.ºs 2 ab) and 3 x) cover the same conduct,
applying organic fertiliser anywhere in the ZTP (including the zona reservada, where art. 21 n.º 1
l) prohibits it) is both grave and muito grave, with different frames. No defect if n.º 2 ab) is the
special rule. -/
theorem art31_organic_fertiliser_two_gravities (z : Zone) (hz : z.inZTP = true) (w : Who) (c : Cul) :
    fertiliserClasses true z = [.grave, .mg] ∧ t15 .grave w c ≠ t15 .mg w c := by
  cases z <;> simp_all [Zone.inZTP, fertiliserClasses, n2ab, n3x] <;> cases w <;> cases c <;> decide

/-- Chemical fertilisers are only muito grave: the overlap is specific to organic ones. -/
theorem art31_chemical_only_mg (z : Zone) (hz : z.inZTP = true) : fertiliserClasses false z = [.mg] := by
  cases z <;> simp_all [Zone.inZTP, fertiliserClasses, n2ab, n3x]

/-- Source: DL 107/2009 [decreto] art. 31 n.º 2 u) (vigor 1900-01-01), n.º 3 ai) (vigor 1900-01-01). Golf: "na zona
terrestre de protecção" (grave) / "na zona reservada" (muito grave). -/
def golfClasses (z : Zone) : List Grav :=
  (if z.inZTP then [Grav.grave] else []) ++ (if z == .reservada then [Grav.mg] else [])

/-- Note: golf in the zona reservada falls under both, but n.º 3 ai) is the special case (zone subset). -/
theorem art31_golf_overlap :
    golfClasses .reservada = [.grave, .mg] ∧ golfClasses .ztpRest = [.grave] := by decide

/-! ## Art. 32 — publicity -/

/-- Source: DL 107/2009 [decreto] art. 32 n.º 2 (vigor 1900-01-01). Publicity of a conviction for offences of n.ºs 2
and 3 of art. 31 "quando a medida concreta da coima aplicada ultrapasse metade do montante máximo da coima
abstractamente aplicável". -/
def art32_publicity (p : Para) (concrete abstractMax : Nat) : Bool :=
  (p == .n2 || p == .n3) && decide (abstractMax < 2 * concrete)

theorem art32_no_publicity_leve (c m : Nat) :
    art32_publicity .n1 c m = false ∧ art32_publicity .n6 c m = false := ⟨rfl, rfl⟩

/-- A coima at the minimum of a non-attempt frame never triggers publicity (every minimum is at most half the
maximum). -/
theorem art32_minimum_no_publicity (p : Para) (w : Who) (c : Cul) :
    art32_publicity p (t15 p.grav w c).lo (t15 p.grav w c).hi = false := by
  cases p <;> cases w <;> cases c <;> decide

/-! ## Art. 33 — competence -/

def inRange (s a b : String) : Bool := pos a ≤ pos s && pos s ≤ pos b && s ∈ alpha

/-- Source: DL 107/2009 [decreto] art. 33 n.º 2 (vigor 1900-01-01). Municipalities are also competent for art. 31
n.º 1 l), q); n.º 2 p) to v), ac), ao), aq); n.º 3 a) to d), f), h) to l), o) to v), ac), ad), af) to aj). -/
def art33_municipal : Para → String → Bool
  | .n1, s => s == "l" || s == "q"
  | .n2, s => inRange s "p" "v" || s == "ac" || s == "ao" || s == "aq"
  | .n3, s => inRange s "a" "d" || s == "f" || inRange s "h" "l" || inRange s "o" "v" ||
              s == "ac" || s == "ad" || inRange s "af" "aj"
  | .n6, _ => false

/-- Competent entities. -/
inductive Entity | arh | municipality | maritime deriving DecidableEq, Repr

/-- Source: DL 107/2009 [decreto] art. 33 n.ºs 1 to 3, 5 (vigor 1900-01-01). The ARH is always competent;
municipalities for the alíneas of n.º 2; maritime authorities where the water body is under maritime jurisdiction. -/
def art33_competent (e : Entity) (p : Para) (l : String) (maritimeJurisdiction : Bool) : Bool :=
  match e with
  | .arh => true
  | .municipality => art33_municipal p l
  | .maritime => maritimeJurisdiction

/-- Every letter art. 33 n.º 2 names singly exists in the printed text of art. 31. -/
theorem art33_refs_exist :
    ["l", "q"].all (· ∈ letters .n1) ∧ ["p", "v", "ac", "ao", "aq"].all (· ∈ letters .n2) ∧
    ["a", "d", "f", "h", "l", "o", "v", "ac", "ad", "af", "aj"].all (· ∈ letters .n3) := by decide

/-- Both printed q) of art. 31 n.º 3 are within the municipal range "o) a v)". -/
theorem art33_both_q_municipal : art33_municipal .n3 "q" = true := by decide

/-- Offences under art. 31 n.º 6 (POAAP breaches not listed) are for the ARH (and maritime authorities) only. -/
theorem art33_n6_not_municipal (l : String) : art33_competent .municipality .n6 l false = false := rfl

/-! ## Art. 35 — lapse and nullity -/

/-- One calendar year later (29 February → 28 February). -/
def plusOneYear (t : Date) : Date :=
  ⟨t.y + 1, t.m, min t.d (Date.daysInMonth (t.y + 1) t.m)⟩

/-- Source: DL 107/2009 [decreto] art. 35 n.º 3 (vigor 1900-01-01). ARH authorisations and opinions "caducam decorrido
um ano após a data da sua emissão, salvo se nesse prazo as entidades competentes tiverem procedido ao respectivo
licenciamento, autorização ou à admissão da comunicação prévia". -/
def art35_inForce (issue now : Date) (licensing : Option Date) : Bool :=
  match licensing with
  | some l => decide (l ≤ plusOneYear issue) || decide (now ≤ plusOneYear issue)
  | none => decide (now ≤ plusOneYear issue)

/-- Licensing obtained within the year keeps the opinion in force indefinitely. -/
theorem art35_licensed_in_time (issue now l : Date) (h : l ≤ plusOneYear issue) :
    art35_inForce issue now (some l) = true := by
  simp [art35_inForce, h]

/-- Source: DL 107/2009 [decreto] art. 35 n.º 5 (vigor 1900-01-01). Licences, authorisations and admitted prior
communications "concedidas em violação do presente decreto-lei ou dos regulamentos dos POAAP" are null. -/
def art35_null (violatesDLorPOAAP : Bool) : Bool := violatesDLorPOAAP

end Law.Acts.DL_107_2009.P007
