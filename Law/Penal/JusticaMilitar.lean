import Law.Common

/-!
# Código de Justiça Militar: penalty frames, war-time aggravation, desertion, readings

## What is formalized (sources: `Lei 100/2003 [anexo]`, the CJM as consolidated in `data/dre.sqlite3`,
vigor 1900-01-01 = original text, 2004-09-14 for arts. 9, 20, 27, 53, 56, 58, 68, 74, 79; the CP
`DL 48/1995 [corpo]` for the general part the CJM imports through its art. 2 n.º 1)

* General part: art. 2 n.º 1 (CP subsidiarity), arts. 8–9 (tempo de guerra and its equivalents),
  art. 12 (attempt always punishable), art. 14 (prison 1 month – 25 years, absolute cap), art. 16
  (extra conditional release), art. 20 n.ºs 2–3 (expulsão > 8 years, reserva compulsiva > 5 years),
  art. 23 (dispensa de pena if the abstract penalty is below 5 years), art. 24 (reincidence, 10-year
  lapse). Re-stated CP rules: arts. 23 n.ºs 1–2, 41 n.ºs 1–3, 61 n.º 2, 73 n.º 1 a)–b), 74 n.º 1,
  75 n.º 2, 76 n.º 1, 202 a)–c).
* Special part: all 180 penalty numbers / alíneas of arts. 25–106 (73 articles), with time tags
  (guerra / paz / qualquer) and dolo/negligence, including the computed aggravations of arts. 37 n.º 2
  (minimum doubled), 41 n.º 2 and 44 n.º 2 (+⅕ on the minimum), 75 n.º 1 (+⅓ on the minimum), 87
  n.º 2 (+¼ on the maximum), 87 n.º 3 and 90 n.º 2 (halving); situation-graded families (combat ⊃ area
  of operations ⊃ war ⊃ peace) of arts. 59, 61, 65, 66, 67, 71, 80, 90.
* Desertion as a decision procedure: arts. 72 (10-day deadlines, halved in war), 73 n.º 1 (24-hour
  periods), 74 (rank × time × art. 74 n.º 3 × negligence), 75 (qualification, n.º 3 area of operations),
  76–77 (civilians: "as penas do n.º 2 do artigo 74.º").
* Theft and robbery of war material (arts. 83, 84 + 53 n.ºs 2–4) as value-tiered functions of the value
  `v` and the UC `u` (both parameters), compared with CP 203/204/210.
* Art. 87 n.º 1 a)–g) as a literal applicability relation and as a sequential (first-match) function.

Time unit: a tick = 1/60 month (½ day), so a year is 720 ticks and ⅓, ¼, ⅕, ½ of every statutory
limit is exact. Values and UC in cents (Nat).

## FINDINGS (all proved below)
* `dano_qualificado_inversion`: **peacetime "dano qualificado" is milder than simple damage**. Art. 80
  n.º 1 c) (damage of art. 79 causing grave injury or considerably high loss, in peacetime: 2–8 years)
  has both limits strictly below art. 79 n.º 1 (3–10 years, vigor 2004-09-14). Causing a
  grave injury lowers the frame. (The other 52 qualified→base pairs all dominate strictly:
  `qualified_dominate`.)
* `death_result_null`: the "se a ofensa vier a produzir a morte" aggravation is void for grave assault
  of a superior or subordinate (86 n.º 3 b) = 86 n.º 2 = 8–16; same in 93), whereas it is effective
  for billeting (52 n.º 1 b) ≻ 51 n.º 2) and in the CP (147 on 144). `insub_eq_abuse` (∀ n): arts. 86
  and 93 have identical frames number by number.
* `art74_ou_bare_frame_dead` (∀ rank, qualification, negligence, duration): under the literal "ou" of
  art. 74 n.º 3 the bare peacetime frame of art. 74 n.ºs 1 b)/2 b) (1–4 years) is never the applicable
  frame: it only applies when the qualifiers of art. 75 are present, and then art. 75 n.º 1 always lifts
  its minimum. Under the conjunctive reading it is live (`art74_e_bare_frame_live`). `art74_cliff`
  (∀ duration): qualified peacetime desertion goes from 40 days – 3 years at 20 days to 1 y 4 m – 4 years
  at 21 days (minimum ×12).
* `civil_harsher_than_soldier` (∀ duration), `civil_harsher_e`: arts. 76/77 give mobilised civilians and
  requisitioned suppliers "as penas do n.º 2 do artigo 74.º" without the n.º 3 mitigation, so in peace
  a deserting civilian (1–4 years) is always punished more than an unqualified deserting soldier (1 month
  – 3 years) under the literal reading, and for ≤ 20 days under the conjunctive one.
* `desert_qualif_dominates`, `desert_war_dominates`, `desert_days_mono`, `desert_officer_dominates`,
  `desert_75_3_top` (∀ readings, ranks, durations): the desertion procedure is monotone in qualification,
  war, duration and rank, and 75 n.º 3 is its top.
* `art83_gap_iff`, `art83_gap_nonmonotone` (∀ UC ≥ 1): art. 83 n.º 1 covers only "elevado" and
  "diminuto" value; values in (1 UC, 50 UC] have no CJM frame. If the CP fills the gap (art. 2), the
  theft of war material worth 1 UC is 1–4 years but worth 1 UC + 1 cent is CP 203 (up to 3 years or a
  fine): non-monotone. Reading n.º 1 b) as "não elevado" is monotone (`art83_mono`) and dominates CP
  203/204 at every value (`art83_dominates_cp`). `art83_breakin_diminuto`: break-in theft of diminuto
  war material is 4–10 years (no 204 n.º 4 exclusion), the CP gives ≤ 3 years or a fine;
  `art83Q_dominates_cp`: with the break-in flag on both sides the CJM still dominates.
* `roubo_dominates_iff`, `roubo_window_ceiling` (∀ UC, value, danger, death): robbery of war material
  dominates common robbery **except exactly** for values in (50 UC, 200 UC] without danger or death,
  where CJM 53 n.º 2 (4–10, via 84 n.º 2) has a ceiling 5 years below CP 210 n.º 2 b) (3–15).
* `art87_overlaps`: read literally, art. 87 n.º 1 d) ("fora dos casos referidos na alínea anterior")
  also catches refusal to fight (a), 15–25 vs 2–8) and b)/c) overlap aboard in the area of operations.
  `art87_first_is_max` (all 32 fact patterns): the sequential reading always picks an applicable alínea
  and it is the most severe applicable one, so "first match" and "most severe" agree.
  `art87_war_mono`; presence of assembled soldiers matters only in peace; `art87_e_eq_d`: peacetime
  disobedience aboard = ordinary wartime disobedience.
* `aggMax4_breach_iff`, `art87_collective_a`: the collective +¼ (87 n.º 2) on alínea a) gives 31 y 3 m,
  beyond the absolute 25-year cap of art. 14 n.º 3 (∀ frames: breach iff max > 20 years).
  `half_below_min_iff`, `half_cases`: the halving of 87 n.º 3 / 90 n.º 2 yields a 15-day minimum for
  87 n.º 1 g) and for unarmed followers in 90 n.º 1 c), below the 1-month minimum of art. 14 n.º 2.
* `art9_alt_redundant`, `art9_literal`: art. 9's "capítulos I a V do livro II" must mean Livro II
  ("Do processo"): read as chapters of the special part it would add no article (redundant); read
  literally it extends the wartime equivalence to procedure (arts. 107–127) and exactly excludes
  chapter VI (wartime military courts, 128–137). `art9_all_crimes`, `desertion_peace_mission`: every
  crime is a wartime crime in siege / Geneva / peace-support contexts; desertion there takes 120 hours.
* `war_dominates_peace` (15 families), `situation_monotone` (∀ situations and side conditions),
  `art66_war_dominates_peace`, `art61_monotone`, `art90_roles`: wartime aggravation is monotone and
  strict in every time-graded family.
* `catalogue_wf`: every frame is within art. 14; `above_cp_regra`: 13 frames reach 25 years, above the
  CP's "em regra" 20. `reincid_never_empties`: CP 76 never empties a frame.
* `art12_extends_attempt`: 28 intentional numbers (max ≤ 3 years) are attempt-punishable only because
  of art. 12; `attempt_frames_wf`: all attempt frames stay within art. 14. `att_le`, `att_mono`,
  `att_nonempty_iff` (∀ frames).
* `dispensa_counts`: art. 23 admits dispensa for 59 numbers, CP 74's 6-month threshold for one.
  `art16_adds_iff` (∀ sentence < 2 years): art. 16 adds anything to CP 61 n.º 2 iff the sentence exceeds
  1 year. `reinc_window`, `reinc_cp_implies_cjm`, `reinc_custody_mono` (∀): military reincidence reaches
  lapses in (5, 10] years that the CP drops. `peace_expulsion`: among peace-only frames only espionage
  (34) can ever reach expulsion (> 8 years) (residual alíneas 71 n.º 1 c), 81 b), 87 n.º 1 g), 90 n.º 1 c)
  are tagged peace-only).
* `cp_parallels_dominate`, `cp_parallels_identical`: 17 CJM/CP parallels (25/308, 33/316, 34/317,
  50/131–132, 86/143–147, 87 g)/348, 84/210) all dominate; 33 and peacetime 34 are verbatim CP 316/317
  frames. `art26_2c_not_dominating`: 26 n.º 2 c) (5–12) does not dominate 26 n.º 1 (5–15).

## Left out
* Livro II (procedure, courts, arts. 107–137) except the chapter map used for art. 9; arts. 1, 3–7,
  10–11, 13, 15, 17–19, 21–22 (definitions and non-quantitative rules); art. 48/97 (superior
  responsibility: "pena correspondente"), art. 49 (imprescriptibility), art. 82 (commerce: refers to
  art. 83 frames), art. 91 (equiparation), art. 94 (justifications); "se pena mais grave lhe não
  couber" subsidiarity clauses are not modelled. Optional special attenuations (26 n.º 3, 27 n.º 3,
  66 n.º 2, 67 n.º 3) only via the generic `att`.
* CJM value terms ("valor elevado", "consideravelmente elevado", "diminuto") are taken from CP art. 202
  via art. 2 n.º 1; the CJM itself does not define them. Desertion "dias" = the desertion's duration.
-/

namespace Law.Penal.JusticaMilitar

/-! ## Units, frames, general part -/

/-- Months in ticks (1 tick = 1/60 month = ½ day), so ⅓, ¼, ⅕, ½ of every statutory limit is exact. -/
def mo (n : Nat) : Nat := 60 * n
/-- Years in ticks. -/
def yr (n : Nat) : Nat := 720 * n
/-- Days in ticks (a month counted as 30 days). -/
def dias (n : Nat) : Nat := 2 * n

/-- A penalty frame: prison minimum / maximum (ticks); `fine = true` iff an alternative fine exists
(never the case in the CJM: art. 14 n.º 1 "O crime estritamente militar é punível com pena de prisão"). -/
structure Frame where
  lo : Nat
  hi : Nat
  fine : Bool := false
  deriving DecidableEq, Repr

/-- "pena de prisão de a a b". -/
def rng (a b : Nat) : Frame := ⟨a, b, false⟩

/-- Source: Lei 100/2003 [anexo] art. 14 n.º 2 (vigor 1900-01-01)
"A pena de prisão tem a duração mínima de 1 mês e a duração máxima de 25 anos." -/
def minPrison : Nat := mo 1
/-- Source: Lei 100/2003 [anexo] art. 14 n.ºs 2–3 (vigor 1900-01-01)
"Em caso algum pode ser excedido o limite máximo referido no número anterior." -/
def maxPrison : Nat := yr 25

/-- "pena de prisão até h" (minimum from art. 14 n.º 2). -/
def upTo (h : Nat) : Frame := rng minPrison h

/-- `q` at least as severe as `b`: both limits ≥, and `q` has a fine alternative only if `b` has. -/
def dominates (q b : Frame) : Bool := b.lo ≤ q.lo && b.hi ≤ q.hi && (!q.fine || b.fine)

/-- Well-formed CJM frame (art. 14 n.ºs 1–3): prison only, 1 month ≤ min ≤ max ≤ 25 years.
Source: Lei 100/2003 [anexo] art. 14 n.ºs 1–3 (vigor 1900-01-01) -/
def wf (f : Frame) : Bool := minPrison ≤ f.lo && f.lo ≤ f.hi && f.hi ≤ maxPrison && !f.fine

/-! ### Código Penal general part, re-stated locally (applies by CJM art. 2 n.º 1) -/

/-- Source: Lei 100/2003 [anexo] art. 2 n.º 1 (vigor 1900-01-01) "As disposições do Código Penal são
aplicáveis aos crimes de natureza estritamente militar em tudo o que não for contrariado pela presente
lei." — recorded as the flag under which CP rules below are imported. -/
def cpSubsidiary : Bool := true

/-- Source: DL 48/1995 [corpo] art. 41 n.º 1 (vigor 2007-09-15) "A pena de prisão tem, em regra, a
duração mínima de 1 mês e a duração máxima de 20 anos." -/
def cpMaxRegra : Nat := yr 20
/-- Source: DL 48/1995 [corpo] art. 41 n.ºs 2–3 (vigor 2007-09-15) "O limite máximo da pena de prisão
é de 25 anos nos casos previstos na lei." -/
def cpCap : Nat := yr 25

/-- Source: DL 48/1995 [corpo] art. 23 n.º 1 (vigor 1900-01-01) "Salvo disposição em contrário, a
tentativa só é punível se ao crime consumado respectivo corresponder pena superior a 3 anos de prisão." -/
def cpAttemptPunishable (f : Frame) : Bool := decide (f.hi > yr 3)

/-- Source: Lei 100/2003 [anexo] art. 12 (vigor 1900-01-01) "A tentativa de crimes estritamente
militares é punível qualquer que seja a pena aplicável ao crime consumado." -/
def cjmAttemptPunishable (_f : Frame) : Bool := true

/-- Special attenuation (also the attempt frame, CP art. 23 n.º 2).
Source: DL 48/1995 [corpo] art. 73 n.º 1 a)–b) (vigor 2017-11-21) "a) O limite máximo da pena de
prisão é reduzido de um terço; b) O limite mínimo da pena de prisão é reduzido a um quinto se for
igual ou superior a 3 anos e ao mínimo legal se for inferior". The "mínimo legal" is the CJM's own
1 month (art. 14 n.º 2). -/
def att (f : Frame) : Frame :=
  ⟨if f.lo ≥ yr 3 then f.lo / 5 else minPrison, f.hi - f.hi / 3, f.fine⟩

/-- Source: DL 48/1995 [corpo] art. 23 n.º 2 (vigor 1900-01-01) "A tentativa é punível com a pena
aplicável ao crime consumado, especialmente atenuada." -/
def attemptFrame (f : Frame) : Frame := att f

/-- Reincidence effect. Source: DL 48/1995 [corpo] art. 76 n.º 1 (vigor 1900-01-01) "o limite mínimo
da pena aplicável ao crime é elevado de um terço e o limite máximo permanece inalterado." -/
def reincid (f : Frame) : Frame := ⟨f.lo * 4 / 3, f.hi, f.fine⟩

/-! ### Aggravation / attenuation operators of the CJM special part -/

/-- "O mínimo das penas … é agravado de um terço".
Source: Lei 100/2003 [anexo] art. 75 n.º 1 (vigor 1900-01-01) -/
def aggMin3 (f : Frame) : Frame := ⟨f.lo * 4 / 3, f.hi, f.fine⟩
/-- "A pena é agravada de um quinto no seu limite mínimo".
Source: Lei 100/2003 [anexo] art. 41 n.º 2 (vigor 1900-01-01); art. 44 n.º 2 (vigor 1900-01-01) -/
def aggMin5 (f : Frame) : Frame := ⟨f.lo * 6 / 5, f.hi, f.fine⟩
/-- "o limite mínimo da pena aplicável é agravado para o dobro".
Source: Lei 100/2003 [anexo] art. 37 n.º 2 (vigor 1900-01-01) -/
def dblMin (f : Frame) : Frame := ⟨2 * f.lo, f.hi, f.fine⟩
/-- "as penas são agravadas de um quarto do seu limite máximo".
Source: Lei 100/2003 [anexo] art. 87 n.º 2 (vigor 1900-01-01) -/
def aggMax4 (f : Frame) : Frame := ⟨f.lo, f.hi * 5 / 4, f.fine⟩
/-- "reduzidas a metade na sua duração máxima e mínima" / "reduzidas a metade nos seus limites mínimo
e máximo". Source: Lei 100/2003 [anexo] art. 87 n.º 3 (vigor 1900-01-01); art. 90 n.º 2
(vigor 1900-01-01) -/
def half (f : Frame) : Frame := ⟨f.lo / 2, f.hi / 2, f.fine⟩

/-! ## Situations ("tempo de guerra", "área de operações", "acção de combate") -/

/-- Time tag of a provision. -/
inductive Tm | guerra | paz | qualquer
  deriving DecidableEq, Repr

/-- Operational situation, ordered by severity: combat ⊂ area of operations ⊂ war. -/
inductive Sit | combate | areaOps | guerraFora | paz
  deriving DecidableEq, Repr

def Sit.rank : Sit → Nat
  | .combate => 3 | .areaOps => 2 | .guerraFora => 1 | .paz => 0

def Sit.war (s : Sit) : Bool := s != .paz
def Sit.inArea (s : Sit) : Bool := s == .combate || s == .areaOps

/-! ## Special part: penalty frames (Lei 100/2003 [anexo], Livro I, Título II) -/

/-- Source: Lei 100/2003 [anexo] art. 25 (vigor 1900-01-01) "de 15 a 25 anos". -/
def c25 : Frame := rng (yr 15) (yr 25)
/-- Source: Lei 100/2003 [anexo] art. 26 n.º 1 (vigor 1900-01-01) "de 5 a 15 anos". -/
def c26_1 : Frame := rng (yr 5) (yr 15)
/-- Source: Lei 100/2003 [anexo] art. 26 n.º 2 (vigor 1900-01-01) "de 15 a 25 anos, no caso da
alínea a), de 12 a 20 anos, no caso da alínea b), e de 5 a 12 anos, no caso da alínea c)". -/
def c26_2 : Nat → Frame
  | 0 => rng (yr 15) (yr 25) | 1 => rng (yr 12) (yr 20) | _ => rng (yr 5) (yr 12)
/-- Source: Lei 100/2003 [anexo] art. 27 n.º 1 (vigor 2004-09-14) "de 12 a 20 anos". -/
def c27_1 : Frame := rng (yr 12) (yr 20)
/-- Source: Lei 100/2003 [anexo] art. 27 n.º 2 (vigor 2004-09-14) "de 15 a 25 anos". -/
def c27_2 : Frame := rng (yr 15) (yr 25)
/-- Source: Lei 100/2003 [anexo] art. 28 n.º 1 (vigor 1900-01-01) "de 5 a 15 anos". -/
def c28_1 : Frame := rng (yr 5) (yr 15)
/-- Source: Lei 100/2003 [anexo] art. 28 n.º 2 (vigor 1900-01-01) "de 3 a 10 anos". -/
def c28_2 : Frame := rng (yr 3) (yr 10)
/-- Source: Lei 100/2003 [anexo] art. 29 n.º 1 (vigor 1900-01-01) "de 3 a 10 anos". -/
def c29_1 : Frame := rng (yr 3) (yr 10)
/-- Source: Lei 100/2003 [anexo] art. 29 n.º 2 (vigor 1900-01-01) "até 2 anos". -/
def c29_2 : Frame := upTo (yr 2)
/-- Source: Lei 100/2003 [anexo] art. 30 n.º 1 (vigor 1900-01-01) "de 2 a 8 anos". -/
def c30_1 : Frame := rng (yr 2) (yr 8)
/-- Source: Lei 100/2003 [anexo] art. 30 n.ºs 2–3 (vigor 1900-01-01) "até 5 anos". -/
def c30_2 : Frame := upTo (yr 5)
/-- Source: Lei 100/2003 [anexo] art. 30 n.º 4 (vigor 1900-01-01) "Se às condutas … se não seguirem
os efeitos neles previstos, a pena é especialmente atenuada." -/
def c30_4 (f : Frame) : Frame := att f
/-- Source: Lei 100/2003 [anexo] art. 31 (vigor 1900-01-01) "de 1 a 5 anos" (em tempo de guerra). -/
def c31 : Frame := rng (yr 1) (yr 5)
/-- Source: Lei 100/2003 [anexo] art. 32 (vigor 1900-01-01) "de 2 a 8 anos" (em tempo de paz). -/
def c32 : Frame := rng (yr 2) (yr 8)
/-- Source: Lei 100/2003 [anexo] art. 33 n.ºs 1–2 (vigor 1900-01-01) "de 2 a 8 anos". -/
def c33_1 : Frame := rng (yr 2) (yr 8)
/-- Source: Lei 100/2003 [anexo] art. 33 n.º 3 (vigor 1900-01-01) "de 3 a 10 anos". -/
def c33_3 : Frame := rng (yr 3) (yr 10)
/-- Source: Lei 100/2003 [anexo] art. 33 n.º 4 (vigor 1900-01-01) "por negligência … até 3 anos". -/
def c33_4 : Frame := upTo (yr 3)
/-- Source: Lei 100/2003 [anexo] art. 34 n.º 1 (vigor 1900-01-01) "de 3 a 10 anos, em tempo de paz,
e de 5 a 15 anos, em tempo de guerra". -/
def c34_1 (guerra : Bool) : Frame := if guerra then rng (yr 5) (yr 15) else rng (yr 3) (yr 10)
/-- Source: Lei 100/2003 [anexo] art. 34 n.º 2 (vigor 1900-01-01) "de 5 a 15 anos, em tempo de paz,
e de 8 a 16 anos, em tempo de guerra". -/
def c34_2 (guerra : Bool) : Frame := if guerra then rng (yr 8) (yr 16) else rng (yr 5) (yr 15)
/-- Source: Lei 100/2003 [anexo] art. 35 (vigor 1900-01-01) "a) Em tempo de guerra, na pena de 1 a 4
anos de prisão; b) Em tempo de paz, na pena de 1 mês a 1 ano de prisão." -/
def c35 (guerra : Bool) : Frame := if guerra then rng (yr 1) (yr 4) else upTo (yr 1)
/-- Source: Lei 100/2003 [anexo] art. 36 n.º 1 (vigor 1900-01-01) "de 2 a 10 anos". -/
def c36 : Frame := rng (yr 2) (yr 10)
/-- Source: Lei 100/2003 [anexo] art. 37 n.º 1 (vigor 1900-01-01) "de 1 a 6 anos". -/
def c37_1 : Frame := rng (yr 1) (yr 6)
/-- Source: Lei 100/2003 [anexo] art. 37 n.º 2 (vigor 1900-01-01) (minimum doubled). -/
def c37_2 : Frame := dblMin c37_1
/-- Source: Lei 100/2003 [anexo] art. 38 (vigor 1900-01-01) "de 3 meses a 6 anos". -/
def c38 : Frame := rng (mo 3) (yr 6)
/-- Source: Lei 100/2003 [anexo] art. 39 (vigor 1900-01-01) "de 1 a 5 anos". -/
def c39 : Frame := rng (yr 1) (yr 5)
/-- Source: Lei 100/2003 [anexo] art. 40 (vigor 1900-01-01) "na pena de 5 a 12 anos de prisão". -/
def c40 : Frame := rng (yr 5) (yr 12)
/-- Source: Lei 100/2003 [anexo] art. 41 n.º 1 (vigor 1900-01-01) "de 10 a 25 anos". Same frame:
art. 42 (vigor 1900-01-01), art. 43 n.º 1 (vigor 1900-01-01), art. 47 n.º 1 (vigor 1900-01-01). -/
def c41_1 : Frame := rng (yr 10) (yr 25)
/-- Source: Lei 100/2003 [anexo] art. 41 n.º 2 (vigor 1900-01-01) "agravada de um quinto no seu
limite mínimo … sobre membros de instituição humanitária". -/
def c41_2 : Frame := aggMin5 c41_1
/-- Source: Lei 100/2003 [anexo] art. 44 n.º 1 (vigor 1900-01-01) "de 10 a 20 anos". -/
def c44_1 : Frame := rng (yr 10) (yr 20)
/-- Source: Lei 100/2003 [anexo] art. 44 n.º 2 (vigor 1900-01-01) "agravada de um quinto no seu
limite mínimo se o agente causar a morte ou lesão grave". -/
def c44_2 : Frame := aggMin5 c44_1
/-- Source: Lei 100/2003 [anexo] art. 44 n.º 3 (vigor 1900-01-01) "de 1 mês a 3 anos". -/
def c44_3 : Frame := upTo (yr 3)
/-- Source: Lei 100/2003 [anexo] art. 44 n.º 4 (vigor 1900-01-01) "de 2 a 8 anos". -/
def c44_4 : Frame := rng (yr 2) (yr 8)
/-- Source: Lei 100/2003 [anexo] art. 45 n.º 1 (vigor 1900-01-01) "de 4 a 10 anos, no caso da alínea
a), e de 2 a 8 anos, no caso da alínea b)". -/
def c45 (violencia : Bool) : Frame := if violencia then rng (yr 4) (yr 10) else rng (yr 2) (yr 8)
/-- Source: Lei 100/2003 [anexo] art. 46 (vigor 1900-01-01) "de 5 a 15 anos". -/
def c46 : Frame := rng (yr 5) (yr 15)
/-- Source: Lei 100/2003 [anexo] art. 47 n.º 2 (vigor 1900-01-01) "sem perfídia … de 1 a 5 anos". -/
def c47_2 : Frame := rng (yr 1) (yr 5)
/-- Source: Lei 100/2003 [anexo] art. 50 (vigor 1900-01-01) "de 15 a 25 anos". Same frame: art. 57
(vigor 1900-01-01), art. 85 (vigor 1900-01-01), art. 92 (vigor 1900-01-01). -/
def c50 : Frame := rng (yr 15) (yr 25)
/-- Source: Lei 100/2003 [anexo] art. 51 n.º 1 (vigor 1900-01-01) "de 1 a 4 anos". -/
def c51_1 : Frame := rng (yr 1) (yr 4)
/-- Source: Lei 100/2003 [anexo] art. 51 n.º 2 (vigor 1900-01-01) "de 5 a 12 anos". -/
def c51_2 : Frame := rng (yr 5) (yr 12)
/-- Source: Lei 100/2003 [anexo] art. 52 n.º 1 a) (vigor 1900-01-01) "de 2 a 8 anos, no caso do n.º 1
do artigo anterior". -/
def c52_1a : Frame := rng (yr 2) (yr 8)
/-- Source: Lei 100/2003 [anexo] art. 52 n.º 1 b) (vigor 1900-01-01) "de 8 a 16 anos, no caso do n.º 2
do artigo anterior". -/
def c52_1b : Frame := rng (yr 8) (yr 16)
/-- Source: Lei 100/2003 [anexo] art. 52 n.º 2 (vigor 1900-01-01) "de 2 a 6 anos". -/
def c52_2 : Frame := rng (yr 2) (yr 6)
/-- Source: Lei 100/2003 [anexo] art. 53 n.º 1 (vigor 2004-09-14) "de 2 a 8 anos, em caso de roubo". -/
def c53_1r : Frame := rng (yr 2) (yr 8)
/-- Source: Lei 100/2003 [anexo] art. 53 n.º 1 (vigor 2004-09-14) "e de 2 a 6 anos, em caso de
extorsão". -/
def c53_1e : Frame := rng (yr 2) (yr 6)
/-- Source: Lei 100/2003 [anexo] art. 53 n.º 2 (vigor 2004-09-14) "Sendo a coisa subtraída de valor
elevado, o agente é condenado na pena de 4 a 10 anos de prisão." -/
def c53_2 : Frame := rng (yr 4) (yr 10)
/-- Source: Lei 100/2003 [anexo] art. 53 n.º 3 (vigor 2004-09-14) "A pena de prisão de 5 a 15 anos". -/
def c53_3 : Frame := rng (yr 5) (yr 15)
/-- Source: Lei 100/2003 [anexo] art. 53 n.º 4 (vigor 2004-09-14) "de 8 a 16 anos". -/
def c53_4 : Frame := rng (yr 8) (yr 16)
/-- Source: Lei 100/2003 [anexo] art. 54 (vigor 1900-01-01) "de 2 a 8 anos". -/
def c54 : Frame := rng (yr 2) (yr 8)
/-- Source: Lei 100/2003 [anexo] art. 55 (vigor 1900-01-01) "de 1 mês a 1 ano". Same frame: art. 100
(vigor 1900-01-01). -/
def c55 : Frame := upTo (yr 1)
/-- Source: Lei 100/2003 [anexo] art. 56 n.º 1 (vigor 2004-09-14) "de 1 mês a 6 anos". -/
def c56 : Frame := upTo (yr 6)
/-- Source: Lei 100/2003 [anexo] art. 58 n.º 1 (vigor 2004-09-14) "de 12 a 20 anos, nos casos das
alíneas a) a c), e de 8 a 16 anos, nos casos das alíneas d) e e)". -/
def c58_1 (ac : Bool) : Frame := if ac then rng (yr 12) (yr 20) else rng (yr 8) (yr 16)
/-- Source: Lei 100/2003 [anexo] art. 58 n.º 2 (vigor 2004-09-14) "em qualquer tempo … de 5 a 12 anos". -/
def c58_2 : Frame := rng (yr 5) (yr 12)
/-- Source: Lei 100/2003 [anexo] art. 59 a)–c) (vigor 1900-01-01) "a) … de 8 a 16 anos, em tempo de
guerra e na área de operações; b) … de 2 a 8 anos, em tempo de guerra, fora da área de operações;
c) … de 1 a 4 anos, em tempo de paz." -/
def c59 (s : Sit) : Frame :=
  if s.inArea then rng (yr 8) (yr 16) else if s.war then rng (yr 2) (yr 8) else rng (yr 1) (yr 4)
/-- Source: Lei 100/2003 [anexo] art. 60 (vigor 1900-01-01) "de 5 a 12 anos". Same frame: art. 104
(vigor 1900-01-01). -/
def c60 : Frame := rng (yr 5) (yr 12)
/-- Source: Lei 100/2003 [anexo] art. 61 a)–c) (vigor 1900-01-01) "a) Em tempo de guerra e existindo
risco de ataque iminente, … de 12 a 20 anos; b) … não existindo risco …, de 5 a 12 anos; c) Em tempo
de paz, … de 1 a 4 anos." -/
def c61 (guerra risco : Bool) : Frame :=
  if guerra then (if risco then rng (yr 12) (yr 20) else rng (yr 5) (yr 12)) else rng (yr 1) (yr 4)
/-- Source: Lei 100/2003 [anexo] art. 62 (vigor 1900-01-01) "de 1 mês a 2 anos"; same frame: art. 63
n.º 1 (vigor 1900-01-01), art. 95 (vigor 1900-01-01). -/
def c62 : Frame := upTo (yr 2)
/-- Source: Lei 100/2003 [anexo] art. 63 n.º 3 (vigor 1900-01-01) "de 2 a 8 anos se do facto referido
na alínea e) do n.º 1 resultar a perda de vidas humanas". -/
def c63_3 : Frame := rng (yr 2) (yr 8)
/-- Source: Lei 100/2003 [anexo] art. 64 (vigor 1900-01-01) "de 1 a 4 anos, no caso da alínea a), e de
1 mês a 1 ano, nos demais casos". -/
def c64 (a : Bool) : Frame := if a then rng (yr 1) (yr 4) else upTo (yr 1)
/-- Source: Lei 100/2003 [anexo] art. 65 n.ºs 1–2 (vigor 1900-01-01) "de 2 a 8 anos, na área de
operações [/ estando nomeado para … operações de guerra]; … de 1 a 4 anos, fora da área de operações
[/ nos demais casos]". -/
def c65 (area : Bool) : Frame := if area then rng (yr 2) (yr 8) else rng (yr 1) (yr 4)
/-- Source: Lei 100/2003 [anexo] art. 66 n.º 1 a)–e) (vigor 1900-01-01) "a) … de 12 a 20 anos, em
tempo de guerra e em acção de combate; b) … de 5 a 12 anos, … na área de operações, mas fora de acção
de combate; c) … de 2 a 8 anos, em tempo de guerra, mas fora da área de operações; d) … de 1 mês a 3
anos, em tempo de paz, se for a bordo de navio a navegar ou aeronave em voo; e) … de 1 mês a 1 ano,
em tempo de paz." -/
def c66 (s : Sit) (bordo : Bool) : Frame :=
  match s with
  | .combate => rng (yr 12) (yr 20)
  | .areaOps => rng (yr 5) (yr 12)
  | .guerraFora => rng (yr 2) (yr 8)
  | .paz => if bordo then upTo (yr 3) else upTo (yr 1)
/-- Source: Lei 100/2003 [anexo] art. 67 n.º 1 a)–d) (vigor 1900-01-01) "a) … de 5 a 12 anos, em tempo
de guerra e em acção de combate; b) … de 2 a 8 anos, … na área de operações …; c) … de 1 a 4 anos,
em tempo de guerra, mas fora da área de operações; d) … de 1 mês a 1 ano, em tempo de paz." -/
def c67_1 (s : Sit) : Frame :=
  match s with
  | .combate => rng (yr 5) (yr 12)
  | .areaOps => rng (yr 2) (yr 8)
  | .guerraFora => rng (yr 1) (yr 4)
  | .paz => upTo (yr 1)
/-- Source: Lei 100/2003 [anexo] art. 67 n.º 2 (vigor 1900-01-01) "a) … de 1 a 4 anos, em tempo de
guerra; b) … de 1 a 6 meses, em tempo de paz." -/
def c67_2 (guerra : Bool) : Frame := if guerra then rng (yr 1) (yr 4) else rng (mo 1) (mo 6)
/-- Source: Lei 100/2003 [anexo] art. 68 n.º 1 (vigor 2004-09-14) "a) Em tempo de guerra, … de 1 a 4
anos; b) Em tempo de paz, … de 1 mês a 1 ano". -/
def c68_1 (guerra : Bool) : Frame := if guerra then rng (yr 1) (yr 4) else upTo (yr 1)
/-- Source: Lei 100/2003 [anexo] art. 68 n.º 2 (vigor 2004-09-14) "de 1 a 4 anos". -/
def c68_2 : Frame := rng (yr 1) (yr 4)
/-- Source: Lei 100/2003 [anexo] art. 69 (vigor 1900-01-01) "a) … de 2 a 8 anos, em tempo de guerra;
b) … de 1 mês a 1 ano, em tempo de paz." -/
def c69 (guerra : Bool) : Frame := if guerra then rng (yr 2) (yr 8) else upTo (yr 1)
/-- Source: Lei 100/2003 [anexo] art. 70 n.º 1 (vigor 1900-01-01) "de 5 a 12 anos". -/
def c70_1 : Frame := rng (yr 5) (yr 12)
/-- Source: Lei 100/2003 [anexo] art. 70 n.º 2 (vigor 1900-01-01) "de 1 a 4 anos". -/
def c70_2 : Frame := rng (yr 1) (yr 4)
/-- Source: Lei 100/2003 [anexo] art. 70 n.º 3 (vigor 1900-01-01) "de 1 mês a 2 anos". -/
def c70_3 : Frame := upTo (yr 2)
/-- Source: Lei 100/2003 [anexo] art. 70 n.º 4 (vigor 1900-01-01) "de 1 a 4 anos". -/
def c70_4 : Frame := rng (yr 1) (yr 4)
/-- Source: Lei 100/2003 [anexo] art. 71 n.º 1 (vigor 1900-01-01) "a) … de 2 a 8 anos, em tempo de
guerra e em operações; b) … de 1 mês a 3 anos, em tempo de guerra, mas fora do caso previsto na alínea
anterior; c) … de 1 mês a 1 ano, nos demais casos." Modelling choice: "em operações" is read as
the area of operations (`Sit.inArea`). -/
def c71_1 (s : Sit) : Frame :=
  if s.inArea then rng (yr 2) (yr 8) else if s.war then upTo (yr 3) else upTo (yr 1)
/-- Source: Lei 100/2003 [anexo] art. 71 n.º 2 (vigor 1900-01-01) "a) Em tempo de guerra, … de 1 a 4
anos; b) Em tempo de paz, … de 1 mês a 1 ano." -/
def c71_2 (guerra : Bool) : Frame := if guerra then rng (yr 1) (yr 4) else upTo (yr 1)
/-- Source: Lei 100/2003 [anexo] art. 71 n.º 3 (vigor 1900-01-01) "de 2 a 8 anos". -/
def c71_3 : Frame := rng (yr 2) (yr 8)
/-- Source: Lei 100/2003 [anexo] art. 78 n.º 1 (vigor 1900-01-01) "de 2 a 8 anos". -/
def c78_1 : Frame := rng (yr 2) (yr 8)
/-- Source: Lei 100/2003 [anexo] art. 78 n.º 2 (vigor 1900-01-01) "até 3 anos". -/
def c78_2 : Frame := upTo (yr 3)
/-- Source: Lei 100/2003 [anexo] art. 78 n.º 3 (vigor 1900-01-01) "de 1 mês a 2 anos". -/
def c78_3 : Frame := upTo (yr 2)
/-- Source: Lei 100/2003 [anexo] art. 79 n.º 1 (vigor 2004-09-14) "de 3 a 10 anos". -/
def c79_1 : Frame := rng (yr 3) (yr 10)
/-- Source: Lei 100/2003 [anexo] art. 79 n.º 2 (vigor 2004-09-14) "de 2 a 8 anos". -/
def c79_2 : Frame := rng (yr 2) (yr 8)
/-- Source: Lei 100/2003 [anexo] art. 80 n.º 1 (vigor 1900-01-01) "a) … de 8 a 16 anos, se o crime for
cometido em tempo de guerra e na área de operações; b) … de 5 a 12 anos, … em tempo de guerra, fora
dos casos previstos na alínea anterior; c) … de 2 a 8 anos, se o crime for cometido em tempo de paz." -/
def c80_1 (s : Sit) : Frame :=
  if s.inArea then rng (yr 8) (yr 16) else if s.war then rng (yr 5) (yr 12) else rng (yr 2) (yr 8)
/-- Source: Lei 100/2003 [anexo] art. 80 n.º 2 (vigor 1900-01-01) "de 8 a 16 anos". -/
def c80_2 : Frame := rng (yr 8) (yr 16)
/-- Source: Lei 100/2003 [anexo] art. 81 (vigor 1900-01-01) "a) … de 1 a 6 anos, … em tempo de guerra;
b) … de 1 mês a 3 anos, em todos os demais casos." -/
def c81 (guerra : Bool) : Frame := if guerra then rng (yr 1) (yr 6) else upTo (yr 3)
/-- Source: Lei 100/2003 [anexo] art. 83 n.º 1 a) (vigor 1900-01-01) "de 2 a 8 anos, se o valor da
coisa furtada for elevado". -/
def c83_1a : Frame := rng (yr 2) (yr 8)
/-- Source: Lei 100/2003 [anexo] art. 83 n.º 1 b) (vigor 1900-01-01) "de 1 a 4 anos, se o valor da
coisa furtada for diminuto". -/
def c83_1b : Frame := rng (yr 1) (yr 4)
/-- Source: Lei 100/2003 [anexo] art. 83 n.º 2 (vigor 1900-01-01) "a pena de prisão de 4 a 10 anos". -/
def c83_2 : Frame := rng (yr 4) (yr 10)
/-- Source: Lei 100/2003 [anexo] art. 83 n.º 3 (vigor 1900-01-01) "apenas por objecto o uso … de 1 a 3
anos". -/
def c83_3 : Frame := rng (yr 1) (yr 3)
/-- Source: Lei 100/2003 [anexo] art. 84 n.º 1 (vigor 1900-01-01) "na pena de 2 a 8 anos de prisão". -/
def c84_1 : Frame := rng (yr 2) (yr 8)
/-- Insubordination / abuse of authority by physical offence, n.ºs 1, 2, 3 a), 3 b), 4.
Source: Lei 100/2003 [anexo] art. 86 (vigor 1900-01-01) "de 2 a 8 anos … de 8 a 16 anos … a) … de 5
a 12 anos, no caso do n.º 1; b) … de 8 a 16 anos, no caso do n.º 2 … 4 - … de 5 a 12 anos". -/
def c86 : Nat → Frame
  | 1 => rng (yr 2) (yr 8) | 2 => rng (yr 8) (yr 16) | 3 => rng (yr 5) (yr 12)
  | 4 => rng (yr 8) (yr 16) | _ => rng (yr 5) (yr 12)
/-- Source: Lei 100/2003 [anexo] art. 93 (vigor 1900-01-01), n.ºs 1, 2, 3 a), 3 b), 4 (same indexing
as `c86`): "de 2 a 8 anos … de 8 a 16 anos … de 5 a 12 anos … de 8 a 16 anos … de 5 a 12 anos". -/
def c93 : Nat → Frame
  | 1 => rng (yr 2) (yr 8) | 2 => rng (yr 8) (yr 16) | 3 => rng (yr 5) (yr 12)
  | 4 => rng (yr 8) (yr 16) | _ => rng (yr 5) (yr 12)
/-- Source: Lei 100/2003 [anexo] art. 88 (vigor 1900-01-01) "de 2 a 8 anos"; same frame: arts. 96,
98, 101 (vigor 1900-01-01). -/
def c88 : Frame := rng (yr 2) (yr 8)
/-- Source: Lei 100/2003 [anexo] art. 89 n.º 1 (vigor 1900-01-01) "a) Em tempo de guerra, … de 2 a 8
anos; b) Em tempo de paz, … de 1 a 4 anos." -/
def c89_1 (guerra : Bool) : Frame := if guerra then rng (yr 2) (yr 8) else rng (yr 1) (yr 4)
/-- Source: Lei 100/2003 [anexo] art. 89 n.º 2 (vigor 1900-01-01) "a) … de 1 a 4 anos, nos casos da
alínea a) do número anterior; b) … de 1 mês a 2 anos, nos casos da alínea b)". -/
def c89_2 (guerra : Bool) : Frame := if guerra then rng (yr 1) (yr 4) else upTo (yr 2)
/-- Source: Lei 100/2003 [anexo] art. 89 n.º 3 (vigor 1900-01-01) "de 1 mês a 3 anos". -/
def c89_3 : Frame := upTo (yr 3)
/-- Collective insubordination; `armado = false` applies n.º 2 halving.
Source: Lei 100/2003 [anexo] art. 90 n.ºs 1–2 (vigor 1900-01-01) "a) Em tempo de guerra e na área de
operações, … de 8 a 16 anos os que actuarem como chefes ou instigadores … e … de 5 a 12 anos os
demais …; b) Em tempo de guerra, fora da área de operações, … de 5 a 12 anos … e … de 2 a 8 anos …;
c) Nos casos não previstos …, … de 2 a 8 anos … e … de 1 mês a 2 anos …" ; "2 - … desarmados … reduzidas
a metade nos seus limites mínimo e máximo." -/
def c90 (s : Sit) (chefe armado : Bool) : Frame :=
  let f :=
    if s.inArea then (if chefe then rng (yr 8) (yr 16) else rng (yr 5) (yr 12))
    else if s.war then (if chefe then rng (yr 5) (yr 12) else rng (yr 2) (yr 8))
    else (if chefe then rng (yr 2) (yr 8) else upTo (yr 2))
  if armado then f else half f
/-- Source: Lei 100/2003 [anexo] art. 99 (vigor 1900-01-01) "a) … de 4 a 10 anos, se o seu procedimento
causar alarme …; b) … de 1 mês a 1 ano, nos demais casos." -/
def c99 (a : Bool) : Frame := if a then rng (yr 4) (yr 10) else upTo (yr 1)
/-- Source: Lei 100/2003 [anexo] art. 102 (vigor 1900-01-01) "a) Em tempo de guerra, com a pena de 1 a
4 anos de prisão; b) Em tempo de paz, com a pena de 1 mês a 2 anos de prisão." Same: art. 103. -/
def c102 (guerra : Bool) : Frame := if guerra then rng (yr 1) (yr 4) else upTo (yr 2)
/-- Source: Lei 100/2003 [anexo] art. 105 n.º 1 (vigor 1900-01-01) "na pena de 2 a 8 anos de prisão". -/
def c105_1 : Frame := rng (yr 2) (yr 8)
/-- Source: Lei 100/2003 [anexo] art. 105 n.º 2 (vigor 1900-01-01) "por negligência, … de 1 mês a 1
ano". -/
def c105_2 : Frame := upTo (yr 1)
/-- Source: Lei 100/2003 [anexo] art. 106 (vigor 1900-01-01) "de 2 a 8 anos, em tempo de guerra, e de 1
mês a 2 anos, em tempo de paz". -/
def c106 (guerra : Bool) : Frame := if guerra then rng (yr 2) (yr 8) else upTo (yr 2)

/-! ### Desertion (arts. 72–77) -/

/-- Source: Lei 100/2003 [anexo] art. 72 n.º 1 (vigor 1900-01-01) "por 10 dias consecutivos" / "dentro
do prazo de 10 dias"; n.º 2 "Em tempo de guerra, os prazos referidos no número anterior são reduzidos a
metade." -/
def desertDays (guerra : Bool) : Nat := if guerra then 10 / 2 else 10

/-- Source: Lei 100/2003 [anexo] art. 73 n.º 1 (vigor 1900-01-01) "Os dias de ausência ilegítima …
contam-se por períodos de vinte e quatro horas desde o momento em que se verifique a falta."
`horas` = hours of illegitimate absence. -/
def deserted (guerra : Bool) (horas : Nat) : Bool := decide (horas ≥ 24 * desertDays guerra)

inductive Posto | oficial | sargPraca
  deriving DecidableEq, Repr

/-- Source: Lei 100/2003 [anexo] art. 74 n.ºs 1–2 (vigor 2004-09-14) "1 - O oficial … a) Em tempo de
guerra, … de 5 a 12 anos; b) Em tempo de paz, … de 1 a 4 anos. 2 - Os sargentos e as praças … a) Em
tempo de guerra, … de 2 a 8 anos; b) Em tempo de paz, … de 1 a 4 anos." -/
def c74 (p : Posto) (guerra : Bool) : Frame :=
  match p, guerra with
  | .oficial, true => rng (yr 5) (yr 12)
  | .sargPraca, true => rng (yr 2) (yr 8)
  | _, false => rng (yr 1) (yr 4)

/-- Source: Lei 100/2003 [anexo] art. 74 n.º 3 (vigor 2004-09-14) "Nos casos previstos nas alíneas b)
do n.os 1 e 2, se não concorrerem os elementos qualificadores previstos no artigo seguinte ou se a
deserção não exceder o período de 20 dias, é aplicada a pena de prisão de 1 mês a 3 anos." -/
def c74_3 : Frame := upTo (yr 3)
/-- Source: Lei 100/2003 [anexo] art. 74 n.º 5 (vigor 2004-09-14) "Se a deserção for cometida por
negligência, é aplicada a pena de prisão de 1 mês a 1 ano." -/
def c74_5 : Frame := upTo (yr 1)
/-- Source: Lei 100/2003 [anexo] art. 75 n.º 3 (vigor 1900-01-01) "É aplicada a pena de prisão de 12 a
20 anos ao militar que, em tempo de guerra, cometa o crime de deserção ausentando-se da área de
operações." -/
def c75_3 : Frame := rng (yr 12) (yr 20)

/-- The two readings of the connective in art. 74 n.º 3: the literal "ou" and the conjunctive "e". -/
inductive R74 | ou | e
  deriving DecidableEq, Repr

/-- Whether art. 74 n.º 3 applies. Source: Lei 100/2003 [anexo] art. 74 n.º 3 (vigor 2004-09-14) -/
def n3Applies (r : R74) (qualif : Bool) (diasDesercao : Nat) : Bool :=
  match r with
  | .ou => !qualif || decide (diasDesercao ≤ 20)
  | .e => !qualif && decide (diasDesercao ≤ 20)

/-- Frame for military desertion: arts. 74 n.ºs 1–3, 5 and 75 n.ºs 1, 3. The art. 75 n.º 1 "+⅓ on the
minimum" applies to whichever art. 74 frame is selected ("O mínimo das penas previstas no artigo
anterior").
Source: Lei 100/2003 [anexo] art. 74 (vigor 2004-09-14); art. 75 (vigor 1900-01-01) -/
def desertFrame (r : R74) (p : Posto) (guerra qualif negl saiArea : Bool) (d : Nat) : Frame :=
  if guerra && saiArea && !negl then c75_3
  else
    let b := if negl then c74_5 else if !guerra && n3Applies r qualif d then c74_3 else c74 p guerra
    if qualif then aggMin3 b else b

/-- Civilians in mobilisation / requisition: "cabendo-lhes as penas do n.º 2 do artigo 74.º".
Source: Lei 100/2003 [anexo] art. 76 (vigor 1900-01-01); art. 77 (vigor 1900-01-01) "é punido com as
penas do n.º 2 do artigo 74.º" -/
def civilFrame (guerra : Bool) : Frame := c74 .sargPraca guerra

/-! ## Catalogue -/

/-- A provision: reference, article number, frame, time tag, intentional (attempt presupposes a
decision to commit the crime, CP art. 22 n.º 1). -/
structure Prov where
  ref : String
  art : Nat
  f : Frame
  tm : Tm := .qualquer
  dolo : Bool := true
  deriving Repr

/-- Source: Lei 100/2003 [anexo] arts. 25–43 (vigor 1900-01-01 / 2004-09-14 per article, see the
frame definitions above). -/
def catalogue25to43 : List Prov := [
  ⟨"25", 25, c25, .qualquer, true⟩,
  ⟨"26.1", 26, c26_1, .qualquer, true⟩,
  ⟨"26.2a", 26, c26_2 0, .guerra, true⟩,
  ⟨"26.2b", 26, c26_2 1, .guerra, true⟩,
  ⟨"26.2c", 26, c26_2 2, .guerra, true⟩,
  ⟨"27.1", 27, c27_1, .guerra, true⟩,
  ⟨"27.2", 27, c27_2, .guerra, true⟩,
  ⟨"28.1", 28, c28_1, .qualquer, true⟩,
  ⟨"28.2", 28, c28_2, .qualquer, true⟩,
  ⟨"29.1", 29, c29_1, .qualquer, true⟩,
  ⟨"29.2", 29, c29_2, .qualquer, true⟩,
  ⟨"30.1", 30, c30_1, .qualquer, true⟩,
  ⟨"30.2", 30, c30_2, .qualquer, true⟩,
  ⟨"30.3", 30, c30_2, .qualquer, true⟩,
  ⟨"31", 31, c31, .guerra, true⟩,
  ⟨"32", 32, c32, .paz, true⟩,
  ⟨"33.1", 33, c33_1, .qualquer, true⟩,
  ⟨"33.2", 33, c33_1, .qualquer, true⟩,
  ⟨"33.3", 33, c33_3, .qualquer, true⟩,
  ⟨"33.4", 33, c33_4, .qualquer, false⟩,
  ⟨"34.1 paz", 34, c34_1 false, .paz, true⟩,
  ⟨"34.1 guerra", 34, c34_1 true, .guerra, true⟩,
  ⟨"34.2 paz", 34, c34_2 false, .paz, true⟩,
  ⟨"34.2 guerra", 34, c34_2 true, .guerra, true⟩,
  ⟨"35a", 35, c35 true, .guerra, true⟩,
  ⟨"35b", 35, c35 false, .paz, true⟩,
  ⟨"36.1", 36, c36, .qualquer, true⟩,
  ⟨"37.1", 37, c37_1, .qualquer, true⟩,
  ⟨"37.2", 37, c37_2, .qualquer, true⟩,
  ⟨"38", 38, c38, .qualquer, true⟩,
  ⟨"39", 39, c39, .qualquer, true⟩,
  ⟨"40", 40, c40, .guerra, true⟩,
  ⟨"41.1", 41, c41_1, .guerra, true⟩,
  ⟨"41.2", 41, c41_2, .guerra, true⟩,
  ⟨"42", 42, c41_1, .guerra, true⟩,
  ⟨"43.1", 43, c41_1, .guerra, true⟩,
]

/-- Source: Lei 100/2003 [anexo] arts. 44–60 (vigor 1900-01-01 / 2004-09-14 per article, see the
frame definitions above). -/
def catalogue44to60 : List Prov := [
  ⟨"44.1", 44, c44_1, .guerra, true⟩,
  ⟨"44.2", 44, c44_2, .guerra, true⟩,
  ⟨"44.3", 44, c44_3, .guerra, true⟩,
  ⟨"44.4", 44, c44_4, .guerra, true⟩,
  ⟨"45.1a", 45, c45 true, .guerra, true⟩,
  ⟨"45.1b", 45, c45 false, .guerra, true⟩,
  ⟨"46", 46, c46, .guerra, true⟩,
  ⟨"47.1", 47, c41_1, .guerra, true⟩,
  ⟨"47.2", 47, c47_2, .guerra, true⟩,
  ⟨"50", 50, c50, .guerra, true⟩,
  ⟨"51.1", 51, c51_1, .guerra, true⟩,
  ⟨"51.2", 51, c51_2, .guerra, true⟩,
  ⟨"52.1a", 52, c52_1a, .guerra, true⟩,
  ⟨"52.1b", 52, c52_1b, .guerra, true⟩,
  ⟨"52.2", 52, c52_2, .qualquer, true⟩,
  ⟨"53.1 roubo", 53, c53_1r, .guerra, true⟩,
  ⟨"53.1 extorsao", 53, c53_1e, .guerra, true⟩,
  ⟨"53.2", 53, c53_2, .guerra, true⟩,
  ⟨"53.3", 53, c53_3, .guerra, true⟩,
  ⟨"53.4", 53, c53_4, .guerra, true⟩,
  ⟨"54", 54, c54, .qualquer, true⟩,
  ⟨"55", 55, c55, .qualquer, true⟩,
  ⟨"56.1", 56, c56, .qualquer, true⟩,
  ⟨"57", 57, c50, .guerra, true⟩,
  ⟨"58.1 a-c", 58, c58_1 true, .guerra, true⟩,
  ⟨"58.1 d-e", 58, c58_1 false, .guerra, true⟩,
  ⟨"58.2", 58, c58_2, .qualquer, true⟩,
  ⟨"59a", 59, c59 .areaOps, .guerra, true⟩,
  ⟨"59b", 59, c59 .guerraFora, .guerra, true⟩,
  ⟨"59c", 59, c59 .paz, .paz, true⟩,
  ⟨"60", 60, c60, .guerra, true⟩,
]

/-- Source: Lei 100/2003 [anexo] arts. 61–70 (vigor 1900-01-01 / 2004-09-14 per article, see the
frame definitions above). -/
def catalogue61to70 : List Prov := [
  ⟨"61a", 61, c61 true true, .guerra, true⟩,
  ⟨"61b", 61, c61 true false, .guerra, true⟩,
  ⟨"61c", 61, c61 false false, .paz, true⟩,
  ⟨"62", 62, c62, .qualquer, true⟩,
  ⟨"63.1", 63, c62, .qualquer, true⟩,
  ⟨"63.3", 63, c63_3, .qualquer, true⟩,
  ⟨"64a", 64, c64 true, .guerra, true⟩,
  ⟨"64b-c", 64, c64 false, .guerra, true⟩,
  ⟨"65.1a", 65, c65 true, .guerra, true⟩,
  ⟨"65.1b", 65, c65 false, .guerra, true⟩,
  ⟨"65.2a", 65, c65 true, .guerra, true⟩,
  ⟨"65.2b", 65, c65 false, .guerra, true⟩,
  ⟨"66.1a", 66, c66 .combate false, .guerra, true⟩,
  ⟨"66.1b", 66, c66 .areaOps false, .guerra, true⟩,
  ⟨"66.1c", 66, c66 .guerraFora false, .guerra, true⟩,
  ⟨"66.1d", 66, c66 .paz true, .paz, true⟩,
  ⟨"66.1e", 66, c66 .paz false, .paz, true⟩,
  ⟨"67.1a", 67, c67_1 .combate, .guerra, true⟩,
  ⟨"67.1b", 67, c67_1 .areaOps, .guerra, true⟩,
  ⟨"67.1c", 67, c67_1 .guerraFora, .guerra, true⟩,
  ⟨"67.1d", 67, c67_1 .paz, .paz, true⟩,
  ⟨"67.2a", 67, c67_2 true, .guerra, true⟩,
  ⟨"67.2b", 67, c67_2 false, .paz, true⟩,
  ⟨"68.1a", 68, c68_1 true, .guerra, true⟩,
  ⟨"68.1b", 68, c68_1 false, .paz, true⟩,
  ⟨"68.2", 68, c68_2, .qualquer, true⟩,
  ⟨"69a", 69, c69 true, .guerra, true⟩,
  ⟨"69b", 69, c69 false, .paz, true⟩,
  ⟨"70.1", 70, c70_1, .guerra, true⟩,
  ⟨"70.2", 70, c70_2, .guerra, true⟩,
  ⟨"70.3", 70, c70_3, .qualquer, true⟩,
  ⟨"70.4", 70, c70_4, .qualquer, true⟩,
]

/-- Source: Lei 100/2003 [anexo] arts. 71–81 (vigor 1900-01-01 / 2004-09-14 per article, see the
frame definitions above). -/
def catalogue71to81 : List Prov := [
  ⟨"71.1a", 71, c71_1 .areaOps, .guerra, false⟩,
  ⟨"71.1b", 71, c71_1 .guerraFora, .guerra, false⟩,
  ⟨"71.1c", 71, c71_1 .paz, .paz, false⟩,
  ⟨"71.2a", 71, c71_2 true, .guerra, false⟩,
  ⟨"71.2b", 71, c71_2 false, .paz, false⟩,
  ⟨"71.3", 71, c71_3, .qualquer, false⟩,
  ⟨"74.1a", 74, c74 .oficial true, .guerra, true⟩,
  ⟨"74.1b", 74, c74 .oficial false, .paz, true⟩,
  ⟨"74.2a", 74, c74 .sargPraca true, .guerra, true⟩,
  ⟨"74.2b", 74, c74 .sargPraca false, .paz, true⟩,
  ⟨"74.3", 74, c74_3, .paz, true⟩,
  ⟨"74.5", 74, c74_5, .qualquer, false⟩,
  ⟨"75.1 on 74.1a", 75, aggMin3 (c74 .oficial true), .guerra, true⟩,
  ⟨"75.1 on 74.2a", 75, aggMin3 (c74 .sargPraca true), .guerra, true⟩,
  ⟨"75.1 on 74.1b/2b", 75, aggMin3 (c74 .sargPraca false), .paz, true⟩,
  ⟨"75.3", 75, c75_3, .guerra, true⟩,
  ⟨"76/77 guerra", 76, civilFrame true, .guerra, true⟩,
  ⟨"76/77 paz", 76, civilFrame false, .paz, true⟩,
  ⟨"78.1", 78, c78_1, .guerra, true⟩,
  ⟨"78.2", 78, c78_2, .guerra, true⟩,
  ⟨"78.3", 78, c78_3, .guerra, true⟩,
  ⟨"79.1", 79, c79_1, .qualquer, true⟩,
  ⟨"79.2", 79, c79_2, .qualquer, true⟩,
  ⟨"80.1a", 80, c80_1 .areaOps, .guerra, true⟩,
  ⟨"80.1b", 80, c80_1 .guerraFora, .guerra, true⟩,
  ⟨"80.1c", 80, c80_1 .paz, .paz, true⟩,
  ⟨"80.2", 80, c80_2, .qualquer, true⟩,
  ⟨"81a", 81, c81 true, .guerra, false⟩,
  ⟨"81b", 81, c81 false, .paz, false⟩,
]

/-- Source: Lei 100/2003 [anexo] arts. 83–93 (vigor 1900-01-01 / 2004-09-14 per article, see the
frame definitions above). -/
def catalogue83to93 : List Prov := [
  ⟨"83.1a", 83, c83_1a, .qualquer, true⟩,
  ⟨"83.1b", 83, c83_1b, .qualquer, true⟩,
  ⟨"83.2", 83, c83_2, .qualquer, true⟩,
  ⟨"83.3", 83, c83_3, .qualquer, true⟩,
  ⟨"84.1", 84, c84_1, .qualquer, true⟩,
  ⟨"85", 85, c50, .guerra, true⟩,
  ⟨"86.1", 86, c86 1, .qualquer, true⟩,
  ⟨"86.2", 86, c86 2, .qualquer, true⟩,
  ⟨"86.3a", 86, c86 3, .qualquer, true⟩,
  ⟨"86.3b", 86, c86 4, .qualquer, true⟩,
  ⟨"86.4", 86, c86 5, .qualquer, true⟩,
  ⟨"87.1a", 87, rng (yr 15) (yr 25), .guerra, true⟩,
  ⟨"87.1b", 87, rng (yr 8) (yr 16), .guerra, true⟩,
  ⟨"87.1c", 87, rng (yr 5) (yr 12), .guerra, true⟩,
  ⟨"87.1d", 87, rng (yr 2) (yr 8), .guerra, true⟩,
  ⟨"87.1e", 87, rng (yr 2) (yr 8), .paz, true⟩,
  ⟨"87.1f", 87, rng (yr 1) (yr 4), .paz, true⟩,
  ⟨"87.1g", 87, upTo (yr 1), .paz, true⟩,
  ⟨"88", 88, c88, .qualquer, true⟩,
  ⟨"89.1a", 89, c89_1 true, .guerra, true⟩,
  ⟨"89.1b", 89, c89_1 false, .paz, true⟩,
  ⟨"89.2a", 89, c89_2 true, .guerra, true⟩,
  ⟨"89.2b", 89, c89_2 false, .paz, true⟩,
  ⟨"89.3", 89, c89_3, .guerra, true⟩,
  ⟨"90.1a chefe", 90, c90 .areaOps true true, .guerra, true⟩,
  ⟨"90.1a outros", 90, c90 .areaOps false true, .guerra, true⟩,
  ⟨"90.1b chefe", 90, c90 .guerraFora true true, .guerra, true⟩,
  ⟨"90.1b outros", 90, c90 .guerraFora false true, .guerra, true⟩,
  ⟨"90.1c chefe", 90, c90 .paz true true, .paz, true⟩,
  ⟨"90.1c outros", 90, c90 .paz false true, .paz, true⟩,
  ⟨"92", 92, c50, .guerra, true⟩,
  ⟨"93.1", 93, c93 1, .qualquer, true⟩,
  ⟨"93.2", 93, c93 2, .qualquer, true⟩,
  ⟨"93.3a", 93, c93 3, .qualquer, true⟩,
  ⟨"93.3b", 93, c93 4, .qualquer, true⟩,
  ⟨"93.4", 93, c93 5, .qualquer, true⟩,
]

/-- Source: Lei 100/2003 [anexo] arts. 95–106 (vigor 1900-01-01 / 2004-09-14 per article, see the
frame definitions above). -/
def catalogue95to106 : List Prov := [
  ⟨"95", 95, c62, .qualquer, true⟩,
  ⟨"96", 96, c88, .qualquer, true⟩,
  ⟨"98", 98, c88, .qualquer, true⟩,
  ⟨"99a", 99, c99 true, .qualquer, true⟩,
  ⟨"99b", 99, c99 false, .qualquer, true⟩,
  ⟨"100", 100, c55, .qualquer, true⟩,
  ⟨"101", 101, c88, .qualquer, true⟩,
  ⟨"102a", 102, c102 true, .guerra, true⟩,
  ⟨"102b", 102, c102 false, .paz, true⟩,
  ⟨"103a", 103, c102 true, .guerra, true⟩,
  ⟨"103b", 103, c102 false, .paz, true⟩,
  ⟨"104", 104, c60, .guerra, true⟩,
  ⟨"105.1", 105, c105_1, .guerra, true⟩,
  ⟨"105.2", 105, c105_2, .guerra, false⟩,
  ⟨"106 guerra", 106, c106 true, .guerra, true⟩,
  ⟨"106 paz", 106, c106 false, .paz, true⟩
]

/-- All penalty frames of Livro I, Título II (arts. 25–106) as consolidated.
Time tags: residual alíneas ("nos demais casos", "em todos os demais casos", "nos casos não previstos
nas alíneas anteriores") of arts. 71 n.º 1 c), 81 b), 87 n.º 1 g) and 90 n.º 1 c) are tagged `.paz`,
because the preceding alíneas exhaust "tempo de guerra".
Source: Lei 100/2003 [anexo] arts. 25–106 (vigor 1900-01-01 / 2004-09-14 per article, see the frame
definitions above). -/
def catalogue : List Prov :=
  catalogue25to43 ++ catalogue44to60 ++ catalogue61to70 ++ catalogue71to81 ++ catalogue83to93 ++
    catalogue95to106

/-! ## Código Penal comparison frames (re-stated locally) -/

/-- Source: DL 48/1995 [corpo] art. 203 n.º 1 (vigor 2017-05-01) "pena de prisão até 3 anos ou com
pena de multa". -/
def cp203 : Frame := ⟨mo 1, yr 3, true⟩
/-- Source: DL 48/1995 [corpo] art. 204 n.º 1 (vigor 2017-05-01) "pena de prisão até cinco anos ou com
pena de multa até 600 dias". -/
def cp204_1 : Frame := ⟨mo 1, yr 5, true⟩
/-- Source: DL 48/1995 [corpo] art. 204 n.º 2 (vigor 2017-05-01) "pena de prisão de 2 a 8 anos". -/
def cp204_2 : Frame := rng (yr 2) (yr 8)
/-- Source: DL 48/1995 [corpo] art. 210 n.º 1 (vigor 2017-05-01) "de 1 a 8 anos". -/
def cp210_1 : Frame := rng (yr 1) (yr 8)
/-- Source: DL 48/1995 [corpo] art. 210 n.º 2 (vigor 2017-05-01) "de 3 a 15 anos". -/
def cp210_2 : Frame := rng (yr 3) (yr 15)
/-- Source: DL 48/1995 [corpo] art. 210 n.º 3 (vigor 2017-05-01) "de 8 a 16 anos". -/
def cp210_3 : Frame := rng (yr 8) (yr 16)
/-- Source: DL 48/1995 [corpo] art. 308 (vigor 1900-01-01) "de 10 a 20 anos". -/
def cp308 : Frame := rng (yr 10) (yr 20)
/-- Source: DL 48/1995 [corpo] art. 316 n.ºs 1–2 (vigor 2015-08-09) "de 2 a 8 anos". -/
def cp316_1 : Frame := rng (yr 2) (yr 8)
/-- Source: DL 48/1995 [corpo] art. 316 n.º 3 (vigor 2015-08-09) "de 3 a 10 anos". -/
def cp316_3 : Frame := rng (yr 3) (yr 10)
/-- Source: DL 48/1995 [corpo] art. 316 n.º 5 (vigor 2015-08-09) "por negligência … até 3 anos". -/
def cp316_5 : Frame := upTo (yr 3)
/-- Source: DL 48/1995 [corpo] art. 317 n.º 1 (vigor 1900-01-01) "de 3 a 10 anos". -/
def cp317_1 : Frame := rng (yr 3) (yr 10)
/-- Source: DL 48/1995 [corpo] art. 317 n.º 2 (vigor 1900-01-01) "de 5 a 15 anos". -/
def cp317_2 : Frame := rng (yr 5) (yr 15)
/-- Source: DL 48/1995 [corpo] art. 131 (vigor 1900-01-01) "de 8 a 16 anos". -/
def cp131 : Frame := rng (yr 8) (yr 16)
/-- Source: DL 48/1995 [corpo] art. 132 n.º 1 (vigor 2025-04-18) "de 12 a 25 anos". -/
def cp132 : Frame := rng (yr 12) (yr 25)
/-- Source: DL 48/1995 [corpo] art. 143 n.º 1 (vigor 2025-04-18) "até 3 anos ou com pena de multa". -/
def cp143 : Frame := ⟨mo 1, yr 3, true⟩
/-- Source: DL 48/1995 [corpo] art. 144 (vigor 2007-09-15) "de dois a dez anos". -/
def cp144 : Frame := rng (yr 2) (yr 10)
/-- Source: DL 48/1995 [corpo] art. 147 n.º 1 (vigor 1900-01-01) "agravada de um terço nos seus
limites mínimo e máximo". -/
def cpAgg3 (f : Frame) : Frame := ⟨f.lo * 4 / 3, f.hi * 4 / 3, f.fine⟩
/-- Source: DL 48/1995 [corpo] art. 147 n.º 2 (vigor 1900-01-01) "agravada de um quarto nos seus
limites mínimo e máximo". -/
def cpAgg4 (f : Frame) : Frame := ⟨f.lo * 5 / 4, f.hi * 5 / 4, f.fine⟩
/-- Source: DL 48/1995 [corpo] art. 348 n.º 1 (vigor 1900-01-01) "pena de prisão até 1 ano ou com pena
de multa até 120 dias". -/
def cp348 : Frame := ⟨mo 1, yr 1, true⟩

/-! ## General part: compliance, attempt, dispensa, reincidence, conditional release, expulsion -/

/-- **Every** CJM frame (180 numbers/alíneas of arts. 25–106, incl. the computed 37 n.º 2, 41 n.º 2,
44 n.º 2 and 75 n.º 1 aggravations) is prison-only and lies in [1 month, 25 years] (art. 14). -/
theorem catalogue_wf : catalogue.all (fun p => wf p.f) = true := by decide

theorem catalogue_size : catalogue.length = 180 ∧ (catalogue.map (·.art)).eraseDups.length = 73 := by
  constructor <;> rfl

/-- 13 frames reach 25 years, above the CP's "em regra" 20 years (CP art. 41 n.º 1); the CJM's own
art. 14 n.º 2 has no "em regra" 20-year ceiling. -/
theorem above_cp_regra :
    (catalogue.filter (fun p => decide (p.f.hi > cpMaxRegra))).map (·.ref) =
      ["25", "26.2a", "27.2", "41.1", "41.2", "42", "43.1", "47.1", "50", "57", "85", "87.1a", "92"] ∧
    (catalogue.filter (fun p => decide (p.f.hi > cpMaxRegra))).all (fun p => p.f.hi == cpCap) = true := by
  decide

/-- Art. 12 vs CP art. 23 n.º 1: attempt of these 28 intentional numbers would be unpunishable under
the CP (max ≤ 3 years) and is punishable only because of CJM art. 12. -/
theorem art12_extends_attempt :
    (catalogue.filter (fun p => p.dolo && !cpAttemptPunishable p.f)).map (·.ref) =
      ["29.2", "35b", "44.3", "55", "62", "63.1", "64b-c", "66.1d", "66.1e", "67.1d", "67.2b", "68.1b",
       "69b", "70.3", "74.3", "78.2", "78.3", "83.3", "87.1g", "89.2b", "89.3", "90.1c outros", "95",
       "99b", "100", "102b", "103b", "106 paz"] := by decide

/-- Every attempt frame (CP 23 n.º 2 + 73) of an intentional CJM crime is a non-empty frame within
art. 14 — art. 12 never produces an empty or sub-minimum attempt frame. -/
theorem attempt_frames_wf :
    catalogue.all (fun p => !p.dolo || wf (attemptFrame p.f)) = true := by decide

/-- Universal: special attenuation never raises a limit. -/
theorem att_le (f : Frame) (h : minPrison ≤ f.lo) : dominates f (att f) = true := by
  unfold att dominates
  by_cases h3 : f.lo ≥ yr 3 <;> simp [h3] <;> simp [minPrison, mo, yr] at * <;> omega

/-- Universal: special attenuation is monotone. -/
theorem att_mono (f g : Frame) (hl : f.lo ≤ g.lo) (hh : f.hi ≤ g.hi) (hf : f.fine = g.fine) :
    dominates (att g) (att f) = true := by
  unfold att dominates
  by_cases h1 : f.lo ≥ yr 3 <;> by_cases h2 : g.lo ≥ yr 3 <;> simp [h1, h2, hf] <;>
    simp [minPrison, mo, yr] at * <;> omega

/-- Universal: below a 3-year minimum the attenuated frame is non-empty iff the max is ≥ 89 ticks. -/
theorem att_nonempty_iff (f : Frame) (h : f.lo < yr 3) :
    (att f).lo ≤ (att f).hi ↔ 89 ≤ f.hi := by
  unfold att
  have : ¬ f.lo ≥ yr 3 := by omega
  simp [this, minPrison, mo]; omega

/-- Art. 23 CJM (dispensa de pena when "a pena abstractamente aplicável [é] inferior a 5 anos") vs CP
art. 74 n.º 1 ("não superior a 6 meses"): 59 CJM numbers qualify under art. 23, only one (67 n.º 2 b))
would under the CP threshold. -/
theorem dispensa_counts :
    (catalogue.filter (fun p => decide (p.f.hi < yr 5))).length = 59 ∧
    (catalogue.filter (fun p => decide (p.f.hi ≤ mo 6))).map (·.ref) = ["67.2b"] := by decide

/-- CP art. 76 n.º 1 (reincidence: minimum +⅓, maximum unchanged) never empties a CJM frame. -/
theorem reincid_never_empties :
    catalogue.all (fun p => decide ((reincid p.f).lo ≤ p.f.hi)) = true := by decide

/-- Source: Lei 100/2003 [anexo] art. 20 n.º 2 (vigor 2004-09-14) "pode ser aplicada ao militar
condenado em pena de prisão superior a 8 anos". -/
def expulsaoAdmissivel (pena : Nat) : Bool := decide (pena > yr 8)
/-- Source: Lei 100/2003 [anexo] art. 20 n.º 3 (vigor 2004-09-14) "desde que tenha sido condenado em
pena de prisão superior a 5 anos". -/
def reservaAdmissivel (pena : Nat) : Bool := decide (pena > yr 5)

theorem expulsao_implies_reserva (pena : Nat) :
    expulsaoAdmissivel pena = true → reservaAdmissivel pena = true := by
  simp [expulsaoAdmissivel, reservaAdmissivel, yr]; omega

/-- Among the frames reserved to peacetime, only espionage (34 n.ºs 1–2) can ever lead to expulsion
(art. 20 n.º 2), and only six can lead to compulsory reserve (art. 20 n.º 3). Only the abstract
maximum is compared with the thresholds; the conditions of art. 20 n.º 2 a)–b) are not modelled. -/
theorem peace_expulsion :
    (catalogue.filter (fun p => p.tm == .paz && expulsaoAdmissivel p.f.hi)).map (·.ref) =
      ["34.1 paz", "34.2 paz"] ∧
    (catalogue.filter (fun p => p.tm == .paz && reservaAdmissivel p.f.hi)).map (·.ref) =
      ["32", "34.1 paz", "34.2 paz", "80.1c", "87.1e", "90.1c chefe"] := by decide

/-- CP conditional release: half served and at least 6 months.
Source: DL 48/1995 [corpo] art. 61 n.º 2 (vigor 2021-12-24) "quando se encontrar cumprida metade da
pena e no mínimo 6 meses". (`s` = sentence, `t` = time served, ticks.) -/
def cpLC (s t : Nat) : Prop := s ≤ 2 * t ∧ mo 6 ≤ t
/-- Source: Lei 100/2003 [anexo] art. 16 n.º 1 (vigor 1900-01-01) "Aos condenados na pena de prisão de
duração inferior a 2 anos pode … ser ainda concedida liberdade condicional, encontrando-se cumpridos 6
meses da pena, quando tenham praticado um acto de valor ou prestado serviços relevantes." -/
def cjmLC (s t : Nat) : Prop := s < yr 2 ∧ mo 6 ≤ t

/-- Art. 16 adds something to CP art. 61 n.º 2 exactly for sentences above 1 year (and below 2): for
sentences ≤ 1 year the CP time threshold is already reached at 6 months. Only the time thresholds are
compared: the material conditions (CP 61 n.º 2 a)–b) prognosis, art. 16's "acto de valor ou serviços
relevantes", consent under CP 61 n.º 1) are not modelled. -/
theorem art16_adds_iff (s : Nat) (hs : s < yr 2) :
    (∀ t, cjmLC s t → cpLC s t) ↔ s ≤ yr 1 := by
  constructor
  · intro h
    have := h (mo 6) ⟨hs, Nat.le_refl _⟩
    simp [cpLC, mo, yr] at *; omega
  · intro h t ht
    simp [cjmLC, cpLC, mo, yr] at *; omega

/-- Source: Lei 100/2003 [anexo] art. 24 n.º 2 (vigor 1900-01-01) "não releva para a reincidência se
entre a sua prática e a do crime seguinte tiverem decorrido mais de 10 anos, não se computando neste
prazo o tempo durante o qual o agente tenha cumprido medida processual, pena ou medida de segurança
privativas da liberdade". -/
def reincRelevaCJM (intervalo custodia : Nat) : Bool := decide (intervalo - custodia ≤ yr 10)
/-- Source: DL 48/1995 [corpo] art. 75 n.º 2 (vigor 1900-01-01) "se entre a sua prática e a do crime
seguinte tiverem decorrido mais de 5 anos". -/
def reincRelevaCP (intervalo custodia : Nat) : Bool := decide (intervalo - custodia ≤ yr 5)

theorem reinc_cp_implies_cjm (i c : Nat) :
    reincRelevaCP i c = true → reincRelevaCJM i c = true := by
  simp [reincRelevaCP, reincRelevaCJM, yr]; omega

theorem reinc_window (i c : Nat) :
    (reincRelevaCJM i c = true ∧ reincRelevaCP i c = false) ↔ (yr 5 < i - c ∧ i - c ≤ yr 10) := by
  simp [reincRelevaCP, reincRelevaCJM, yr]; omega

theorem reinc_custody_mono (i c c' : Nat) (h : c ≤ c') :
    reincRelevaCJM i c = true → reincRelevaCJM i c' = true := by
  simp [reincRelevaCJM, yr]; omega

/-! ## Art. 9: which "livro II"? -/

/-- Last article of the CJM (Livro II, Capítulo VI ends at art. 137). -/
def lastArt : Nat := 137
def inLivroI (n : Nat) : Bool := 1 ≤ n && n ≤ 106
/-- Chapter of Livro II ("Do processo"): I = 107, II = 108–117, III = 118, IV = 119–121, V = 122–127,
VI = 128–137 ("Da justiça militar em tempo de guerra").
Source: Lei 100/2003 [anexo] Livro II, Capítulos I–VI (vigor 1900-01-01) -/
def livroIIchap (n : Nat) : Nat :=
  if n ≤ 107 then 1 else if n ≤ 117 then 2 else if n ≤ 118 then 3 else if n ≤ 121 then 4
  else if n ≤ 127 then 5 else 6
/-- Chapter of Livro I, Título II: I 25–37, II 38–56, III 57–65, IV 66–71, V 72–84, VI 85–100,
VII 101–104, VIII 105–106. Source: Lei 100/2003 [anexo] Livro I, Título II (vigor 1900-01-01) -/
def tituloIIchap (n : Nat) : Nat :=
  if n ≤ 37 then 1 else if n ≤ 56 then 2 else if n ≤ 65 then 3 else if n ≤ 71 then 4
  else if n ≤ 84 then 5 else if n ≤ 100 then 6 else if n ≤ 104 then 7 else 8

/-- Literal reading of art. 9: "o disposto no livro I e nos capítulos I a V do livro II".
Source: Lei 100/2003 [anexo] art. 9 (vigor 2004-09-14) -/
def scope9 (n : Nat) : Bool :=
  inLivroI n || (107 ≤ n && n ≤ lastArt && decide (livroIIchap n ≤ 5))
/-- Alternative reading: "capítulos I a V" taken as chapters of the special part (Título II of
Livro I). -/
def scope9alt (n : Nat) : Bool :=
  inLivroI n || (25 ≤ n && n ≤ 106 && decide (tituloIIchap n ≤ 5))

/-- The alternative reading makes the chapter clause of art. 9 redundant (it adds no article). -/
theorem art9_alt_redundant (n : Nat) : scope9alt n = inLivroI n := by
  unfold scope9alt inLivroI
  by_cases h : 25 ≤ n ∧ n ≤ 106
  · have : (1 ≤ n && n ≤ 106) = true := by simp; omega
    rw [this]; simp
  · have : (25 ≤ n && n ≤ 106 && decide (tituloIIchap n ≤ 5)) = false := by
      simp; intro h1 h2; exact absurd ⟨h1, h2⟩ h
    rw [this]; simp

/-- The literal reading is non-redundant: it extends the war-time equivalence exactly to the
procedural chapters I–V (arts. 107–127) and excludes chapter VI (wartime military courts,
arts. 128–137). -/
theorem art9_literal (n : Nat) :
    (107 ≤ n → n ≤ 127 → scope9 n = true) ∧ (128 ≤ n → n ≤ lastArt → scope9 n = false) := by
  unfold scope9 inLivroI livroIIchap lastArt
  constructor
  · intro h1 h2
    have : ¬ n ≤ 106 := by omega
    simp [this, h1, show n ≤ 137 by omega]
    repeat' split
    all_goals omega
  · intro h1 h2
    have : ¬ n ≤ 106 := by omega
    simp [this]
    intro _ _
    repeat' split
    all_goals omega

/-- Contexts of art. 8 and art. 9. -/
inductive Ctx | guerraDeclarada | sitio | genebra | missaoPaz | paz
  deriving DecidableEq, Repr

/-- "considerados crimes cometidos em tempo de guerra" (art. 8) or equivalent to them (art. 9) for
the provision in article `n`.
Source: Lei 100/2003 [anexo] art. 8 (vigor 1900-01-01); art. 9 (vigor 2004-09-14) -/
def tempoGuerra (n : Nat) (c : Ctx) : Bool :=
  c == .guerraDeclarada || (c != .paz && scope9 n)

/-- Every crime of Livro I is treated as a wartime crime in a state of siege, in a Geneva-Convention
situation or in a peace-support mission. -/
theorem art9_all_crimes (n : Nat) (c : Ctx) (hn : 1 ≤ n ∧ n ≤ 106) (hc : c ≠ .paz) :
    tempoGuerra n c = true := by
  unfold tempoGuerra scope9 inLivroI
  cases c <;> simp_all <;> omega

/-- Desertion in a peace-support mission: the halved 5-day deadline (art. 72 n.º 2) applies, i.e.
120 hours of absence (art. 73 n.º 1). -/
theorem desertion_peace_mission (h : Nat) :
    deserted (tempoGuerra 72 .missaoPaz) h = true ↔ 120 ≤ h := by
  simp [deserted, tempoGuerra, scope9, inLivroI, desertDays]

theorem deserted_war_earlier (h : Nat) : deserted false h = true → deserted true h = true := by
  simp [deserted, desertDays]; omega

/-! ## Wartime aggravation -/

/-- War/peace pairs: for every family indexed by "tempo de guerra / de paz", the war frame strictly
dominates the peace frame. -/
theorem war_dominates_peace :
    [c34_1, c34_2, c35, c67_2, c68_1, c69, c71_2, c81, c89_1, c89_2, c102, c106, civilFrame,
      c74 .oficial, c74 .sargPraca].all
      (fun f => dominates (f true) (f false) && f true != f false) = true := by decide

/-- Universal: frames graded by "acção de combate" ⊃ "área de operações" ⊃ "tempo de guerra" ⊃ "tempo
de paz" are monotone in the situation (arts. 59, 66, 67 n.º 1, 71 n.º 1, 80 n.º 1, 90 n.º 1), for every
value of the other circumstances. -/
theorem situation_monotone (s t : Sit) (b c a : Bool) (h : s.rank ≤ t.rank) :
    (dominates (c59 t) (c59 s) && dominates (c66 t b) (c66 s b) && dominates (c67_1 t) (c67_1 s) &&
      dominates (c71_1 t) (c71_1 s) && dominates (c80_1 t) (c80_1 s) &&
      dominates (c90 t c a) (c90 s c a)) = true := by
  revert h; cases s <;> cases t <;> cases b <;> cases c <;> cases a <;> decide

/-- Any wartime situation dominates any peacetime one in art. 66, aboard or not. -/
theorem art66_war_dominates_peace (s : Sit) (b b' : Bool) (h : s ≠ .paz) :
    dominates (c66 s b) (c66 .paz b') = true := by
  cases s <;> cases b <;> cases b' <;> simp_all <;> decide

theorem art61_monotone (g r g' r' : Bool) (hg : g = false ∨ g' = true) (hr : g ≠ g' ∨ r = false ∨ r' = true) :
    dominates (c61 g' r') (c61 g r) = true := by
  cases g <;> cases r <;> cases g' <;> cases r' <;> simp_all <;> decide

/-- Art. 90: leaders dominate followers, armed groups dominate unarmed ones. -/
theorem art90_roles (s : Sit) (c a : Bool) :
    dominates (c90 s true a) (c90 s false a) = true ∧ dominates (c90 s c true) (c90 s c false) = true := by
  cases s <;> cases c <;> cases a <;> decide

/-! ## Desertion -/

/-- Under the literal "ou" of art. 74 n.º 3, the bare peacetime frame of art. 74 n.ºs 1 b)/2 b) (1–4
years) is never the applicable frame: whenever art. 74 n.º 3 does not apply the qualifying elements are
present, so art. 75 n.º 1 always lifts its minimum. -/
theorem art74_ou_bare_frame_dead (p : Posto) (q negl sai : Bool) (d : Nat) :
    desertFrame .ou p false q negl sai d ≠ c74 p false := by
  cases p <;> cases q <;> cases negl <;> cases sai <;> by_cases h : d ≤ 20 <;>
    simp [desertFrame, n3Applies, h, c74, c74_3, c74_5, aggMin3, upTo, rng, minPrison, mo, yr]

/-- Under the conjunctive reading the bare 1–4 frame is live (unqualified desertion of 21 days). -/
theorem art74_e_bare_frame_live (p : Posto) :
    desertFrame .e p false false false false 21 = c74 p false := by cases p <;> decide

/-- Cliff (literal reading, peacetime, qualified desertion): at 20 days the frame is 40 days – 3 years;
one more day gives 1 year 4 months – 4 years (the minimum jumps ×12). -/
theorem art74_cliff (p : Posto) (d : Nat) :
    (d ≤ 20 → desertFrame .ou p false true false false d = rng (dias 40) (yr 3)) ∧
    (20 < d → desertFrame .ou p false true false false d = rng (yr 1 + mo 4) (yr 4)) := by
  constructor
  · intro h; cases p <;> simp [desertFrame, n3Applies, h] <;> decide
  · intro h
    have : ¬ d ≤ 20 := by omega
    cases p <;> simp [desertFrame, n3Applies, this] <;> decide

/-- Universal (both readings): qualification never lowers the frame. -/
theorem desert_qualif_dominates (r : R74) (p : Posto) (g negl sai : Bool) (d : Nat) :
    dominates (desertFrame r p g true negl sai d) (desertFrame r p g false negl sai d) = true := by
  cases r <;> cases p <;> cases g <;> cases negl <;> cases sai <;> by_cases h : d ≤ 20 <;>
    simp [desertFrame, n3Applies, h] <;> decide

/-- Universal (both readings): war never lowers the frame. -/
theorem desert_war_dominates (r : R74) (p : Posto) (q negl sai : Bool) (d : Nat) :
    dominates (desertFrame r p true q negl sai d) (desertFrame r p false q negl sai d) = true := by
  cases r <;> cases p <;> cases q <;> cases negl <;> cases sai <;> by_cases h : d ≤ 20 <;>
    simp [desertFrame, n3Applies, h] <;> decide

/-- Universal (both readings): a longer desertion is never punished more lightly. -/
theorem desert_days_mono (r : R74) (p : Posto) (g q negl sai : Bool) (d d' : Nat) (hd : d ≤ d') :
    dominates (desertFrame r p g q negl sai d') (desertFrame r p g q negl sai d) = true := by
  cases r <;> cases p <;> cases g <;> cases q <;> cases negl <;> cases sai <;>
    by_cases h : d ≤ 20 <;> by_cases h' : d' ≤ 20 <;> simp [desertFrame, n3Applies, h, h'] <;>
    first | decide | omega

/-- Universal: officers are never punished more lightly than sergeants/praças. -/
theorem desert_officer_dominates (r : R74) (g q negl sai : Bool) (d : Nat) :
    dominates (desertFrame r .oficial g q negl sai d) (desertFrame r .sargPraca g q negl sai d) = true := by
  cases r <;> cases g <;> cases q <;> cases negl <;> cases sai <;> by_cases h : d ≤ 20 <;>
    simp [desertFrame, n3Applies, h] <;> decide

/-- Art. 75 n.º 3 (leaving the area of operations) dominates every other wartime desertion frame. -/
theorem desert_75_3_top (r : R74) (p : Posto) (q sai : Bool) (d : Nat) :
    dominates c75_3 (desertFrame r p true q false sai d) = true := by
  cases r <;> cases p <;> cases q <;> cases sai <;> by_cases h : d ≤ 20 <;>
    simp [desertFrame, n3Applies, h] <;> decide

/-- Inversion: arts. 76/77 send mobilised civilians to "as penas do n.º 2 do artigo 74.º" only, not to
n.º 3; under the literal reading a mobilised civilian who deserts in peacetime (1–4 years) is always
punished more severely than an unqualified soldier for the same desertion (1 month – 3 years). -/
theorem civil_harsher_than_soldier (d : Nat) :
    dominates (civilFrame false) (desertFrame .ou .sargPraca false false false false d) = true ∧
    civilFrame false ≠ desertFrame .ou .sargPraca false false false false d := by
  simp [desertFrame, n3Applies] <;> decide

/-- Same under the conjunctive reading, for desertions of at most 20 days. -/
theorem civil_harsher_e (d : Nat) (h : d ≤ 20) :
    civilFrame false ≠ desertFrame .e .sargPraca false false false false d ∧
    dominates (civilFrame false) (desertFrame .e .sargPraca false false false false d) = true := by
  simp [desertFrame, n3Applies, h] <;> decide

/-! ## Theft and robbery of war material vs CP 203/204/210 -/

/-- Value classes, CP art. 202 a)–c) (imported by CJM art. 2 n.º 1; `u` = unidade de conta, a
parameter; `v` value, both in cents).
Source: DL 48/1995 [corpo] art. 202 a)–c) (vigor 1900-01-01) "exceder 50 unidades de conta",
"exceder 200 unidades de conta", "não exceder uma unidade de conta". -/
def cpFurto (u v : Nat) : Frame :=
  if v ≤ u then cp203 else if 200 * u < v then cp204_2 else if 50 * u < v then cp204_1 else cp203

/-- Literal art. 83 n.º 1: only "elevado" (a)) and "diminuto" (b)) are covered; n.º 2 a) covers
"consideravelmente elevado". Values strictly between diminuto and elevado have no CJM frame.
Source: Lei 100/2003 [anexo] art. 83 n.ºs 1–2 (vigor 1900-01-01) -/
def milFurtoGap (u v : Nat) : Option Frame :=
  if 200 * u < v then some c83_2 else if 50 * u < v then some c83_1a
  else if v ≤ u then some c83_1b else none

/-- Gap reading with the CP as fallback (CJM art. 2 n.º 1): uncovered values fall to CP 203/204. -/
def milFurtoGapEff (u v : Nat) : Frame := (milFurtoGap u v).getD (cpFurto u v)

/-- Alternative reading: n.º 1 b) as "não elevado". Source: Lei 100/2003 [anexo] art. 83 n.ºs 1–2
(vigor 1900-01-01) -/
def milFurto (u v : Nat) : Frame :=
  if 200 * u < v then c83_2 else if 50 * u < v then c83_1a else c83_1b

theorem art83_gap_iff (u v : Nat) : milFurtoGap u v = none ↔ (u < v ∧ v ≤ 50 * u) := by
  unfold milFurtoGap
  repeat' split
  all_goals simp
  all_goals omega

/-- Under the gap reading theft of war material is non-monotone in value: 1 UC → 1–4 years, 1 UC +
1 cent → CP 203 (up to 3 years or fine). -/
theorem art83_gap_nonmonotone (u : Nat) (hu : 1 ≤ u) :
    milFurtoGapEff u u = c83_1b ∧ milFurtoGapEff u (u + 1) = cp203 ∧
    dominates cp203 c83_1b = false := by
  refine ⟨?_, ?_, by decide⟩
  · unfold milFurtoGapEff milFurtoGap
    have h1 : ¬ 200 * u < u := by omega
    have h2 : ¬ 50 * u < u := by omega
    simp [h1, h2]
  · unfold milFurtoGapEff milFurtoGap cpFurto
    have h1 : ¬ 200 * u < u + 1 := by omega
    have h2 : ¬ 50 * u < u + 1 := by omega
    have h3 : ¬ u + 1 ≤ u := by omega
    simp [h1, h2, h3]

/-- Under the "não elevado" reading theft of war material is monotone in value (∀ UC). -/
theorem art83_mono (u v w : Nat) (h : v ≤ w) : dominates (milFurto u w) (milFurto u v) = true := by
  unfold milFurto
  by_cases a1 : 200 * u < w <;> by_cases a2 : 50 * u < w <;> by_cases b1 : 200 * u < v <;>
    by_cases b2 : 50 * u < v <;> simp [a1, a2, b1, b2] <;> first | decide | omega

/-- ∀ UC, value: military theft dominates common theft (CP 203/204 by value), under the
"não elevado" reading. -/
theorem art83_dominates_cp (u v : Nat) : dominates (milFurto u v) (cpFurto u v) = true := by
  unfold milFurto cpFurto
  by_cases a1 : 200 * u < v <;> by_cases a2 : 50 * u < v <;> by_cases a3 : v ≤ u <;>
    simp [a1, a2, a3] <;> first | decide | omega

/-- CP theft with a break-in flag (`arromb`: penetration of a closed space by arrombamento,
escalamento or chaves falsas, CP 204 n.º 2 e)), and the 204 n.º 4 exclusion for diminuto value.
Source: DL 48/1995 [corpo] art. 204 n.ºs 2 e), 4 (vigor 2017-05-01) "Não há lugar à qualificação se a
coisa ou o animal furtados forem de diminuto valor." -/
def cpFurtoQ (u v : Nat) (arromb : Bool) : Frame :=
  if v ≤ u then cp203 else if arromb then cp204_2 else cpFurto u v

/-- Theft of war material with a break-in flag: art. 83 n.º 2 b) ("subtraída penetrando o agente em
edifício ou outro local fechado, por meio de arrombamento, escalamento ou chaves falsas") applies
whatever the value; otherwise the "não elevado" reading `milFurto`.
Source: Lei 100/2003 [anexo] art. 83 n.ºs 1–2 (vigor 1900-01-01) -/
def milFurtoQ (u v : Nat) (arromb : Bool) : Frame :=
  if arromb then c83_2 else milFurto u v

/-- Break-in theft of war material of diminuto value: art. 83 n.º 2 b) has no CP 204 n.º 4-style
exclusion, so it is 4–10 years while the CP gives at most 3 years or a fine (∀ UC, value ≤ 1 UC). -/
theorem art83_breakin_diminuto (u v : Nat) (h : v ≤ u) :
    milFurtoQ u v true = rng (yr 4) (yr 10) ∧ cpFurtoQ u v true = cp203 ∧
    cp203.hi = yr 3 ∧ cp203.fine = true ∧ c83_2.lo = 48 * cp203.lo := by
  unfold milFurtoQ cpFurtoQ; simp [h]; decide

/-- ∀ UC, value, break-in flag: with the break-in qualification modelled on both sides, theft of war
material still dominates CP theft ("não elevado" reading of 83 n.º 1 b)). -/
theorem art83Q_dominates_cp (u v : Nat) (a : Bool) :
    dominates (milFurtoQ u v a) (cpFurtoQ u v a) = true := by
  cases a
  · unfold milFurtoQ cpFurtoQ
    by_cases h : v ≤ u
    · have := art83_dominates_cp u v
      simp [h]; unfold milFurto at *; unfold cpFurto at this; simp [h] at this ⊢
      by_cases a1 : 200 * u < v <;> by_cases a2 : 50 * u < v <;> simp [a1, a2] <;>
        first | decide | omega
    · simp [h]; exact art83_dominates_cp u v
  · unfold milFurtoQ cpFurtoQ milFurto cpFurto
    by_cases h : v ≤ u <;> simp [h] <;> decide

/-- Furto de uso (83 n.º 3) is dominated by every other theft frame of art. 83. -/
theorem art83_uso_privileged :
    [c83_1a, c83_1b, c83_2].all (fun f => dominates f c83_3) = true := by decide

/-- Robbery of war material: art. 84 n.º 1 and 53 n.ºs 2–4 (via 84 n.º 2).
Source: Lei 100/2003 [anexo] art. 84 (vigor 1900-01-01); art. 53 n.ºs 2–4 (vigor 2004-09-14) -/
def milRoubo (u v : Nat) (perigo morte : Bool) : Frame :=
  if morte then c53_4 else if perigo = true ∨ 200 * u < v then c53_3
  else if 50 * u < v then c53_2 else c84_1

/-- Common robbery: CP art. 210 (n.º 2 b) via 204 n.º 1 a) / n.º 2 a) value requisites).
Source: DL 48/1995 [corpo] art. 210 (vigor 2017-05-01) -/
def cpRoubo (u v : Nat) (perigo morte : Bool) : Frame :=
  if morte then cp210_3 else if perigo = true ∨ 50 * u < v then cp210_2 else cp210_1

/-- ∀ UC, value: military robbery dominates common robbery **except** exactly in the value window
(50 UC, 200 UC] without danger or death, where CP 210 n.º 2 (3–15) has a higher maximum than CJM
53 n.º 2 (4–10). -/
theorem roubo_dominates_iff (u v : Nat) (p m : Bool) :
    dominates (milRoubo u v p m) (cpRoubo u v p m) = true ↔
      ¬ (p = false ∧ m = false ∧ 50 * u < v ∧ v ≤ 200 * u) := by
  unfold milRoubo cpRoubo
  cases p <;> cases m <;> by_cases a1 : 200 * u < v <;> by_cases a2 : 50 * u < v <;>
    simp [a1, a2] <;> first | decide | omega

theorem roubo_window_ceiling (u v : Nat) (h1 : 50 * u < v) (h2 : v ≤ 200 * u) :
    (milRoubo u v false false).hi + yr 5 = (cpRoubo u v false false).hi := by
  have : ¬ 200 * u < v := by omega
  simp [milRoubo, cpRoubo, h1, this]; decide

/-! ## Art. 87: insubordination by disobedience -/

/-- Facts: war, refusal to enter combat, area of operations, aboard (affecting safety), presence of
assembled soldiers. -/
structure F87 where
  w : Bool
  c : Bool
  a : Bool
  b : Bool
  p : Bool
  deriving DecidableEq, Repr

/-- Literal applicability of each alínea, with each exclusion clause read literally ("fora do caso
referido na alínea anterior" excludes only the immediately preceding alínea).
Source: Lei 100/2003 [anexo] art. 87 n.º 1 a)–g) (vigor 1900-01-01) -/
def app87 (x : F87) : List Frame :=
  let fa := x.w && x.c
  let fb := x.w && x.a && !fa
  let fc := x.w && x.b
  let fd := x.w && !fc
  let fe := !x.w && x.b
  let ff := !x.w && x.p
  (if fa then [rng (yr 15) (yr 25)] else []) ++ (if fb then [rng (yr 8) (yr 16)] else []) ++
  (if fc then [rng (yr 5) (yr 12)] else []) ++ (if fd then [rng (yr 2) (yr 8)] else []) ++
  (if fe then [rng (yr 2) (yr 8)] else []) ++ (if ff then [rng (yr 1) (yr 4)] else []) ++
  (if !(fa || fb || fc || fd || fe || ff) then [upTo (yr 1)] else [])

/-- Sequential reading: the first alínea whose conditions hold.
Source: Lei 100/2003 [anexo] art. 87 n.º 1 a)–g) (vigor 1900-01-01) -/
def first87 (x : F87) : Frame :=
  if x.w && x.c then rng (yr 15) (yr 25) else if x.w && x.a then rng (yr 8) (yr 16)
  else if x.w && x.b then rng (yr 5) (yr 12) else if x.w then rng (yr 2) (yr 8)
  else if x.b then rng (yr 2) (yr 8) else if x.p then rng (yr 1) (yr 4) else upTo (yr 1)

/-- Literal overlaps: a wartime refusal to fight falls both under a) (15–25) and under d) (2–8,
which only excludes c)); in the area of operations aboard, b) (8–16) and c) (5–12) both apply. -/
theorem art87_overlaps (a p : Bool) :
    (rng (yr 15) (yr 25) ∈ app87 ⟨true, true, a, false, p⟩ ∧
      rng (yr 2) (yr 8) ∈ app87 ⟨true, true, a, false, p⟩) ∧
    (rng (yr 8) (yr 16) ∈ app87 ⟨true, false, true, true, p⟩ ∧
      rng (yr 5) (yr 12) ∈ app87 ⟨true, false, true, true, p⟩) := by
  cases a <;> cases p <;> decide

/-- Coherence: the sequential reading always selects a literally applicable alínea, and it is the
most severe one; so "first match" and "most severe applicable" coincide for all 32 fact patterns. -/
theorem art87_first_is_max (w c a b p : Bool) :
    first87 ⟨w, c, a, b, p⟩ ∈ app87 ⟨w, c, a, b, p⟩ ∧
    (app87 ⟨w, c, a, b, p⟩).all (fun f => dominates (first87 ⟨w, c, a, b, p⟩) f) = true := by
  cases w <;> cases c <;> cases a <;> cases b <;> cases p <;> decide

/-- War-monotone, and the presence of assembled soldiers matters only in peacetime. -/
theorem art87_war_mono (c a b p : Bool) :
    dominates (first87 ⟨true, c, a, b, p⟩) (first87 ⟨false, c, a, b, p⟩) = true ∧
    first87 ⟨true, c, a, b, p⟩ = first87 ⟨true, c, a, b, !p⟩ := by
  cases c <;> cases a <;> cases b <;> cases p <;> decide

theorem art87_presence_matters_in_peace :
    first87 ⟨false, false, false, false, true⟩ ≠ first87 ⟨false, false, false, false, false⟩ := by decide

/-- Peacetime disobedience aboard (e)) is punished exactly as ordinary wartime disobedience (d)). -/
theorem art87_e_eq_d (c a p : Bool) :
    first87 ⟨false, c, a, true, p⟩ = first87 ⟨true, false, false, false, p⟩ := by
  cases c <;> cases a <;> cases p <;> decide

/-- Universal: the collective +¼ of the maximum (87 n.º 2) breaches the absolute 25-year cap of art. 14
n.º 3 iff the base maximum exceeds 20 years; it does for alínea a) (31 y 3 m). -/
theorem aggMax4_breach_iff (f : Frame) : (aggMax4 f).hi > maxPrison ↔ f.hi > yr 20 := by
  simp [aggMax4, maxPrison, yr]; omega

theorem art87_collective_a : aggMax4 (rng (yr 15) (yr 25)) = rng (yr 15) (yr 31 + mo 3) := by decide

/-- Universal: halving (87 n.º 3, 90 n.º 2) goes below the art. 14 n.º 2 minimum iff the minimum is
below 2 months. It happens for 87 n.º 1 g) and for unarmed followers in 90 n.º 1 c): 15 days. -/
theorem half_below_min_iff (f : Frame) : (half f).lo < minPrison ↔ f.lo < mo 2 := by
  simp [half, minPrison, mo]; omega

theorem half_cases :
    half (upTo (yr 1)) = rng (dias 15) (mo 6) ∧ c90 .paz false false = rng (dias 15) (yr 1) ∧
    wf (half (upTo (yr 1))) = false := by decide

/-! ## Qualified / privileged pairs and inversions -/

/-- (qualified, base) pairs inside the CJM.
Source: Lei 100/2003 [anexo] arts. 26–105 (vigor per frame definition) -/
def qualPairs : List (String × Frame × Frame) := [
  ("26.2a/26.1", c26_2 0, c26_1), ("26.2b/26.1", c26_2 1, c26_1), ("27.2/27.1", c27_2, c27_1),
  ("28.1/28.2", c28_1, c28_2), ("29.1/29.2", c29_1, c29_2), ("30.1/30.2", c30_1, c30_2),
  ("33.3/33.1", c33_3, c33_1), ("33.1/33.4", c33_1, c33_4),
  ("34.2/34.1 paz", c34_2 false, c34_1 false), ("34.2/34.1 guerra", c34_2 true, c34_1 true),
  ("37.2/37.1", c37_2, c37_1), ("41.2/41.1", c41_2, c41_1), ("44.2/44.1", c44_2, c44_1),
  ("44.4/44.3", c44_4, c44_3), ("45a/45b", c45 true, c45 false), ("47.1/47.2", c41_1, c47_2),
  ("51.2/51.1", c51_2, c51_1), ("52.1a/51.1", c52_1a, c51_1), ("52.1b/51.2", c52_1b, c51_2),
  ("52.2/51.1", c52_2, c51_1), ("52.1b/52.2", c52_1b, c52_2), ("53.1r/53.1e", c53_1r, c53_1e),
  ("53.2/53.1r", c53_2, c53_1r), ("53.3/53.2", c53_3, c53_2), ("53.4/53.3", c53_4, c53_3),
  ("53.2/56.1", c53_2, c56), ("58.1ac/58.1de", c58_1 true, c58_1 false),
  ("58.1de/58.2", c58_1 false, c58_2), ("63.3/63.1", c63_3, c62), ("64a/64bc", c64 true, c64 false),
  ("65a/65b", c65 true, c65 false), ("66.1d/66.1e", c66 .paz true, c66 .paz false),
  ("70.1/70.2", c70_1, c70_2), ("70.4/70.3", c70_4, c70_3), ("71.3/71.2a", c71_3, c71_2 true),
  ("75.3/74.1a", c75_3, c74 .oficial true), ("80.1a/79.1", c80_1 .areaOps, c79_1),
  ("80.1b/79.1", c80_1 .guerraFora, c79_1), ("80.2/79.1", c80_2, c79_1),
  ("83.2/83.1a", c83_2, c83_1a), ("83.1a/83.1b", c83_1a, c83_1b), ("83.1b/83.3", c83_1b, c83_3),
  ("86.2/86.1", c86 2, c86 1), ("86.3a/86.1", c86 3, c86 1), ("86.4/86.1", c86 5, c86 1),
  ("86.2/86.4", c86 2, c86 5), ("89.1/89.2 guerra", c89_1 true, c89_2 true),
  ("89.1/89.2 paz", c89_1 false, c89_2 false), ("99a/99b", c99 true, c99 false),
  ("105.1/105.2", c105_1, c105_2), ("74.1b/74.3", c74 .oficial false, c74_3),
  ("74.3/74.5", c74_3, c74_5)]

theorem qualified_dominate :
    qualPairs.all (fun r => dominates r.2.1 r.2.2 && r.2.1 != r.2.2) = true := by decide

theorem qualified_count : qualPairs.length = 52 := by decide

/-- **Inversion**: peacetime "dano qualificado" (art. 80 n.º 1 c), damage causing grave injury or
considerably high loss: 2–8 years) is strictly milder than simple damage to military goods (art. 79
n.º 1: 3–10 years) — both its limits are lower. -/
theorem dano_qualificado_inversion :
    dominates c79_1 (c80_1 .paz) = true ∧ (c80_1 .paz).lo < c79_1.lo ∧ (c80_1 .paz).hi < c79_1.hi := by
  decide

/-- Art. 26 n.º 2 c) (a soldier who, in wartime, passes to the enemy to serve it: 5–12) does not
dominate art. 26 n.º 1 (any Portuguese bearing arms against Portugal: 5–15). -/
theorem art26_2c_not_dominating : dominates (c26_2 2) c26_1 = false := by decide

/-- The death-result aggravation is null for grave assault on a superior / subordinate (86 n.º 3 b)
= 86 n.º 2; same for 93), while it is effective for billeting (52 n.º 1 b) ≻ 51 n.º 2) and in the CP
(147 n.º 1 on 144). -/
theorem death_result_null :
    c86 4 = c86 2 ∧ c93 4 = c93 2 ∧
    (dominates c52_1b c51_2 && c52_1b != c51_2) = true ∧
    (dominates (cpAgg3 cp144) cp144 && cpAgg3 cp144 != cp144) = true := by decide

/-- Insubordination and abuse of authority by physical offence have identical frames in every number. -/
theorem insub_eq_abuse (n : Nat) : c86 n = c93 n := by
  unfold c86 c93; split <;> rfl

/-! ## Comparison with parallel CP crimes -/

/-- (CJM, CP) parallel pairs; every CJM frame dominates its CP counterpart.
Source: Lei 100/2003 [anexo] arts. 25, 33, 34, 50, 86, 87 (vigor 1900-01-01); DL 48/1995 [corpo]
arts. 131, 132, 143, 144, 147, 308, 316, 317, 348 (vigor as in the frame definitions) -/
def cpPairs : List (String × Frame × Frame) := [
  ("25/308", c25, cp308), ("33.1/316.1", c33_1, cp316_1), ("33.3/316.3", c33_3, cp316_3),
  ("33.4/316.5", c33_4, cp316_5), ("34.1 paz/317.1", c34_1 false, cp317_1),
  ("34.2 paz/317.2", c34_2 false, cp317_2), ("34.1 guerra/317.1", c34_1 true, cp317_1),
  ("34.2 guerra/317.2", c34_2 true, cp317_2), ("50/131", c50, cp131), ("50/132", c50, cp132),
  ("86.1/143", c86 1, cp143), ("86.2/144", c86 2, cp144), ("86.3a/147.1 on 143", c86 3, cpAgg3 cp143),
  ("86.3b/147.1 on 144", c86 4, cpAgg3 cp144), ("86.4/147.2 on 143", c86 5, cpAgg4 cp143),
  ("87.1g/348.1", upTo (yr 1), cp348), ("84.1/210.1", c84_1, cp210_1)]

theorem cp_parallels_dominate : cpPairs.all (fun r => dominates r.2.1 r.2.2) = true := by decide

/-- Which parallels are strictly harsher and which are verbatim the CP frame: the State-secret and
peacetime-espionage frames of the CJM are identical to CP 316/317. -/
theorem cp_parallels_identical :
    (cpPairs.filter (fun r => r.2.1 == r.2.2)).map (·.1) =
      ["33.1/316.1", "33.3/316.3", "33.4/316.5", "34.1 paz/317.1", "34.2 paz/317.2"] := by decide

end Law.Penal.JusticaMilitar
