import Law.Common

/-!
# Estatuto dos Magistrados Judiciais (EMJ) and Estatuto do Ministério Público (EMP) — leave,
# evaluation, disciplinary infractions and sanctions, prescription, registry, jubilação

## What is formalized (text read from `data/dre.sqlite3`, ctx `decreto`, consolidated text)
Two **separate** encodings, one per statute, so that parallels and divergences are theorems:
* `Lei 21/1985` (EMJ): arts. 9.º, 10.º, 10.º-A, 12.º–14.º, 34.º, 36.º, 64.º, 68.º, 70.º, 75.º,
  83.º-B, 83.º-C, 83.º-D, 83.º-G f), 83.º-H d) e) m), 83.º-I a) c), 85.º, 86.º, 87.º, 87.º-A, 88.º,
  91.º, 93.º, 95.º, 98.º–102.º, 104.º, 113.º, 115.º, 117.º, 118.º, 120.º, 123.º-D, 125.º,
  132.º, 133.º, 135.º, anexo II (ctx `anexo3`).
* `Lei 68/2019` (EMP): arts. 117.º, 120.º, 121.º, 122.º, 124.º–126.º, 139.º n.º 4, 141.º, 143.º,
  189.º, 190.º, 193.º, 198.º, 209.º–211.º, 214.º f), 215.º d) e) n), 216.º a) c), 220.º, 222.º,
  223.º, 224.º, 225.º, 227.º, 229.º, 231.º, 234.º–238.º, 240.º, 251.º, 253.º, 255.º, 256.º, 258.º,
  267.º, 269.º, 275.º, 276.º, 278.º, anexo V (ctx `anexo5`).

Units: short procedural deadlines in **days** (ℕ, as written: the statutes say "dias"; whether
they are working days is left to the CPA, art. 83.º-E / 212.º), long periods in **months** (ℕ);
ages and service time in months; money in cents (ℕ here, all quantities are non-negative).
«Mais de cinco anos» and «superior a um ano» (EMJ 12.º e), 13.º n.º 1, 14.º n.º 6; EMP 124.º e),
125.º n.º 1, 126.º n.º 7) take the whole months and the days beyond them, one day being already more
(`maisDeMeses`); «inferior a 15 anos» is fewer than 180 whole months.
Parameters not in the DB (remuneração base diária, mensal, constant C of anexo III / IV, which is
"(ver documento original)" in the DB) are universally quantified.

## FINDINGS
* **Equivalence of the disciplinary core** (`*_emj_eq_emp`): sanction scale, applicability of each
  sanction by severity, prescription of sanctions, suspension of execution bounds, rehabilitation
  periods, registry cancellation periods, multa and suspensão frames, absence bands, caducidade /
  prescription of the procedure, preventive suspension, instruction / defence / report deadlines,
  holiday entitlement and the jubilação table are **identical** in both statutes.
* `crossref_reincidencia_ok`, `crossref_reabilitacao_ok`: EMJ 86.º n.º 2 and 132.º n.º 2 refer to
  sanctions by *alíneas* of 91.º n.º 1 (b) and d); a) to d)); resolved against the scale they are
  exactly the sanctions EMP 222.º n.º 2 names in words and exactly the domain of the rehabilitation
  table of 133.º / 276.º (only these four have a period).
* `presc_mono`, `reab_strict_mono`, `cancel_strict_mono`, `presc_le_reab`, `reab_lt_cancel`:
  ordering of the time tables. Prescription of the sanction (88.º/225.º) is monotone (not strictly:
  advertência = multa = 6 months) in the scale; rehabilitation and cancellation periods are strictly
  increasing; for every registrable sanction prescription ≤ rehabilitation < cancellation.
* `aplicavel_interval`, `aplicavel_overlap`: the sanctions applicable to each severity (98.º–102.º /
  234.º–238.º) form contiguous intervals of the scale — leve [0,0], grave [1,3], muito grave [2,5] —
  that move upwards with severity and overlap exactly in {transferência, suspensão}.
* `atenuar_fora_iff`, `agravar_fora_iff`: the special mitigation of 85.º / 220.º ("sanção de escalão
  inferior") leaves the severity's frame **exactly** when the base sanction is the lowest of that
  frame (leve→nothing below advertência; grave multa→advertência, reserved to leves by 98.º;
  muito grave transferência→multa, reserved to graves by 99.º). Symmetrically, the reincidence step of
  86.º n.º 3 / 222.º n.º 3 leaves the frame exactly for leve/advertência (→ multa) and muito
  grave/demissão (nothing above). So the escalão rules must override 98.º–102.º, or are inoperative
  at the frame edges.
* `reinc_min_raises`, `reinc_multa`, `reinc_susp`: the reincidence minimum (⅓ / ¼ of the maximum)
  stays inside the ordinary frame and strictly raises the minimum (multa 1→2 daily remunerations,
  suspensão 20→60 days).
* `ausencia_overlap_six`, `ausencia_cover`, `ausencia_gap_le3`: the absence bands of 83.º-I a)
  (>3,<7 days), 83.º-H d) (>5,<11) and 83.º-G f) (>10) — identical in EMP 216.º/215.º/214.º —
  overlap at **exactly 6 days** (both leve and grave), cover every absence of ≥ 4 days, and leave
  1–3 days of *illegitimate* absence unclassified (precisely the monthly allowance of art. 10.º).
* `atraso_divergence`: delays. EMJ marks a 3-month delay as *leve* (83.º-I c)) and a 6-month delay
  as *grave* (83.º-H e)); EMP marks a 3-month delay already as *grave* (215.º e)) and has no leve
  delay item. A delay of 3–5 months is "designadamente" leve for a judge and grave for a prosecutor.
* `abandono_divergence`, `abandono_emp_imp_emj`: EMJ (83.º-G f) + 102.º n.º 2) treats any failure
  to appear with express intent to abandon as abandono ⇒ mandatory demissão; EMP 122.º n.º 1 requires
  10 days of non-appearance with that intent, so e.g. 5 days with express intent is abandono (demissão
  compulsory) for a judge but not for a prosecutor (although still muito grave under 214.º f)).
  `abandono_presumido_mg`: the 30-working-day presumption always lies in the muito grave band.
* `residual_divergence`: EMP has a two-step residual downgrade (214.º→215.º n) →216.º c)); EMJ only
  one (83.º-G→83.º-H m)); a "grave" conduct missing its proémio has no residual home in EMJ.
* `caducidade60_emp_imp_emj`, `caducidade60_strict`: 60-day caducidade after knowledge: EMP 209.º
  n.º 2 is stopped by opening *procedimento disciplinar ou inquérito*, EMJ 83.º-B n.º 2 only by the
  procedimento disciplinar; EMP caducidade ⇒ EMJ caducidade, not conversely.
* `prorrog_total_incoherent`, `prorrog_additive_coherent`: "pode ser prorrogado até 30 dias"
  (115.º n.º 3 / 253.º n.º 3) read as a *total* cap would "extend" the 60-day instruction to ≤ 30 days
  and 123.º-D n.º 3 / 267.º n.º 3 ("até ao limite previsto no n.º 1") would extend 3 months to ≤ 3
  months — both vacuous; only the additive reading is coherent for all four extension clauses
  (115.º, 118.º n.º 4, 123.º-D, 125.º).
* `procedure_fits_prescription`: under the additive reading, the instructor's deadlines plus the
  arguido's defence deadline (5 + 60+30 + 10 + 20+30 + 15 = 170 days; read as working days, ×7/5
  + 30 days margin ≈ 268 calendar days) fit well inside the 18-month prescription of 83.º-C /
  210.º (the CSM's own deliberation time is unbounded in the text and not counted); `total_window_36`: infraction → final decision is bounded by 36 months (1 year caducidade
  + 18 months + at most 6 months of 83.º-D suspension) outside the criminal-law and jurisdictional
  suspension cases.
* `prev_susp_eq_max_susp`, `prev_susp_not_for_leve`: preventive suspension (113.º / 251.º:
  180 + 60 days, outside the criminal-process extension of 113.º n.º 4 / 251.º n.º 4) equals exactly
  the maximum suspensão de exercício (240 days), and is never available
  for an infraction that can only be leve (it requires one to which at least transferência applies).
* `presc_during_suspension_multa`, `presc_during_suspension_susp`: if the sanction's prescription
  (6 months for advertência/multa) runs during the suspension of its execution (87.º-A: 6–12
  months), revocation after month 6 can never lead to enforcement; for suspensão de exercício
  (3 years vs ≤ 2 years) it always can. The minimum suspension for advertência/multa equals their
  prescription period.
* `reinc_window_vs_reab`, `reinc_window_vs_cancel`: every registered sanction above advertência
  stays on the register beyond the 3-year reincidence window, but rehabilitation (which "faz cessar os
  efeitos ainda subsistentes") can be requested inside that window for multa (1 y) and transferência
  (2 y).
* `multa_installments_months`, `cumulo_multa_outlives_prescription`: deducting a multa of k daily
  remunerations at ≤ 1/6 of the monthly pay (99.º n.º 4 / 235.º n.º 4), with daily = monthly/30,
  takes ≥ k/5 months; the 90-day cúmulo takes ≥ 18 months, three times the 6-month prescription of
  the multa. `cumulo_needs_15`: the 90-day cúmulo can only be reached by ≥ 15 separate multas.
* `ausencias_need_four_months`, `dispensa_needs_three_periods`: 10 annual absences at ≤ 3 per month
  need ≥ 4 distinct months; 6 days of dispensa at ≤ 2 consecutive need ≥ 3 periods.
* `ferias_mono`, `ferias_ge_seguidos`: holiday entitlement is monotone in service and always ≥ the
  20 consecutive days of 9.º n.º 2 / 117.º n.º 2.
* `ordinaria_gap`, `ordinaria_closed`: after the first classification (year 3) ordinary
  inspections fall at years 7, 12, 17, … (5k+2); consecutive gaps ≤ 5 years.
  `extraordinaria_emp_imp_emj`, `extraordinaria_strict`: the 3-year trigger for a requested
  extraordinary inspection runs from the last *ordinary* inspection in EMJ (36.º n.º 3) but from the
  last inspection *of any kind* in EMP (143.º n.º 5).
* `presuncao_divergence`: missing classification is presumed Bom in EMJ (34.º n.º 4) regardless of
  history; in EMP (139.º n.º 4) the previous classification prevails — they differ exactly when a
  previous classification other than Bom exists.
* `vaga_divergence`: which unpaid leaves open a vacancy — EMJ 14.º n.º 4 states that formação (≤ 1
  year) does not, and is silent on licença até um ano; EMP 126.º n.º 5 states that licença até um ano
  does not, and is silent on formação ≤ 1 year.
* `continua_emp_imp_emj`, `continua_strict`: completing a trial after cessation — EMJ 70.º n.º 2
  covers 70.º a)–d) and licenses 12.º a)–c) without consent; EMP 193.º n.º 2 only a)–c) and requires
  the prosecutor's consent.
* `tiebreak_gap`: EMP 198.º has no residual tie-break (EMJ 75.º c)).
* `table_closed_form`, `paren_consistent`, `jub_age_mono`, `jub_serv_mono`: anexo II (EMJ) = anexo V
  (EMP); rows are age = 60 y 6 m + 6 m per year (capped at 65 in 2020) and service = 36 y 6 m +
  6 m per year (capped at 40 in 2018); the parenthesised figures equal the service requirement in
  every row. `exemption_threshold_iff`, `pre2020_gap`: the exemption from the 25-year magistracy
  requirement for CEJ entrants older than 40 (64.º n.º 4 / 190.º n.º 11) is calibrated exactly to the
  2020 age of 65 (40 + 25 = 65) and only for years ≥ 2020; in 2011–2019 a non-exempt entrant aged 40
  could not have 25 years of magistracy at the anexo age.
* `seventieth_feb29_invalid`: for anyone born on 29 February, "o dia em que completem 70 anos"
  (70.º n.º 1 a) / 193.º n.º 1 a)) never exists — y+70 is never a leap year when y is.
* `pensao_le_R`, `pensao_mono`, `pensao_full`: R × T1/C (68.º / 189.º) with T1 capped at C is
  monotone, ≤ R and = R from C on.

## Left out
Organisation of the councils, elections, movements and competitions, remuneration tables (anexo I /
II remuneration maps are "(ver documento original)" in the DB), procedure beyond deadlines,
incompatibilities and duties (qualitative), the criminal-law prescription regime referred to by
83.º-B n.º 3 / 209.º n.º 3, subsidiary law.
-/

namespace Law.Justica.Magistrados

/-! ## Shared vocabulary -/

/-- The six sanctions, in the order of the scale. -/
inductive Sancao
  | advertencia | multa | transferencia | suspensao | aposentacao | demissao
  deriving DecidableEq, Repr

/-- Escalão (position in the scale, 0-based). -/
def Sancao.esc : Sancao → Nat
  | .advertencia => 0 | .multa => 1 | .transferencia => 2
  | .suspensao => 3 | .aposentacao => 4 | .demissao => 5

def Sancao.ofEsc : Nat → Option Sancao
  | 0 => some .advertencia | 1 => some .multa | 2 => some .transferencia
  | 3 => some .suspensao | 4 => some .aposentacao | 5 => some .demissao | _ => none

theorem ofEsc_esc (s : Sancao) : Sancao.ofEsc s.esc = some s := by cases s <;> rfl

inductive Gravidade | leve | grave | muitoGrave
  deriving DecidableEq, Repr

inductive Classif | muitoBom | bomDistincao | bom | suficiente | mediocre
  deriving DecidableEq, Repr

/-- Modalities of unpaid leave (EMJ 12.º / EMP 124.º, identical alíneas). -/
inductive Licenca | ateUmAno | formacao | orgInternacional | conjuge | longaDuracao
  deriving DecidableEq, Repr

/-- More than `limite` months: `dias` are the days beyond the whole `meses`. -/
def maisDeMeses (limite meses dias : Nat) : Bool :=
  decide (limite < meses) || (meses == limite && decide (0 < dias))

/-! ## Encoding 1: Estatuto dos Magistrados Judiciais (Lei 21/1985) -/
namespace EMJ

/-- Source: Lei 21/1985 [decreto] art. 91 n.º 1 (vigor 1900-01-01). Scale a) … f) by alínea. -/
def escala : List Sancao :=
  [.advertencia, .multa, .transferencia, .suspensao, .aposentacao, .demissao]

/-- Alínea letter → sanction of 91.º n.º 1 (a=0, b=1, …). -/
def alinea91 (i : Nat) : Option Sancao := escala[i]?

/-- Source: Lei 21/1985 [decreto] arts. 98, 99 n.º 1, 100 n.º 1, 101 n.º 1, 102 n.º 1
(vigor 1900-01-01). "A advertência é aplicável a infrações leves"; multa to graves; transferência and
suspensão to graves or muito graves; aposentação compulsiva and demissão to muito graves. -/
def aplicavel : Gravidade → Sancao → Bool
  | .leve, .advertencia => true
  | .grave, .multa => true
  | .grave, .transferencia => true
  | .grave, .suspensao => true
  | .muitoGrave, .transferencia => true
  | .muitoGrave, .suspensao => true
  | .muitoGrave, .aposentacao => true
  | .muitoGrave, .demissao => true
  | _, _ => false

/-- Source: Lei 21/1985 [decreto] art. 88 n.º 1 (vigor 1900-01-01). Prescription of sanctions,
months: a) seis meses advertência e multa; b) um ano transferência; c) três anos suspensão;
d) cinco anos aposentação compulsiva e demissão. -/
def prescSancao : Sancao → Nat
  | .advertencia => 6 | .multa => 6 | .transferencia => 12
  | .suspensao => 36 | .aposentacao => 60 | .demissao => 60

/-- Source: Lei 21/1985 [decreto] art. 133 n.º 1 (vigor 1900-01-01). Rehabilitation may be
requested after (months): a) seis meses advertência; b) um ano multa; c) dois anos transferência;
d) três anos suspensão. -/
def reab : Sancao → Option Nat
  | .advertencia => some 6 | .multa => some 12 | .transferencia => some 24
  | .suspensao => some 36 | _ => none

/-- Source: Lei 21/1985 [decreto] art. 132 n.º 2 (vigor 1900-01-01). Rehabilitation without
revision for "sanções disciplinares previstas nas alíneas a) a d) do n.º 1 do artigo 91.º". -/
def reabSemRevisao (s : Sancao) : Bool :=
  [0, 1, 2, 3].any (fun i => alinea91 i == some s)

/-- Source: Lei 21/1985 [decreto] art. 135 (vigor 1900-01-01). Cancellation of the registry
(months): a) dois anos advertência registada; b) cinco anos multa; c) oito anos transferência;
d) dez anos suspensão. -/
def cancel : Sancao → Option Nat
  | .advertencia => some 24 | .multa => some 60 | .transferencia => some 96
  | .suspensao => some 120 | _ => none

/-- Source: Lei 21/1985 [decreto] art. 87-A n.ºs 1–2 (vigor 1900-01-01). Suspension of execution
(months): advertência and multa 6..12, suspensão de exercício 12..24; others not suspendable. -/
def suspExec : Sancao → Option (Nat × Nat)
  | .advertencia => some (6, 12) | .multa => some (6, 12)
  | .suspensao => some (12, 24) | _ => none

/-- Source: Lei 21/1985 [decreto] art. 93 n.ºs 1–2 (vigor 1900-01-01). Multa: 1 to 6
remunerações base diárias; cúmulo ≤ 90. -/
def multaMin : Nat := 1
def multaMax : Nat := 6
def multaCumuloMax : Nat := 90

/-- Source: Lei 21/1985 [decreto] art. 95 n.º 2 (vigor 1900-01-01). "A suspensão pode ser de 20 a
240 dias." -/
def suspMin : Nat := 20
def suspMax : Nat := 240

/-- Source: Lei 21/1985 [decreto] art. 86 n.º 2 (vigor 1900-01-01). Reincidence: for the sanctions
of "alíneas b) e d) do n.º 1 do artigo 91.º" the minimum is ⅓ resp. ¼ of the maximum. -/
def reincMinFrac (s : Sancao) : Option Nat :=
  if alinea91 1 == some s then some 3 else if alinea91 3 == some s then some 4 else none

/-- Source: Lei 21/1985 [decreto] art. 86 n.º 3 (vigor 1900-01-01). Other sanctions: "escalão
imediatamente superior". -/
def agravar (s : Sancao) : Option Sancao :=
  if (reincMinFrac s).isSome then some s else Sancao.ofEsc (s.esc + 1)

/-- Source: Lei 21/1985 [decreto] art. 85 (vigor 1900-01-01). "aplicando-se a sanção de escalão
inferior". -/
def atenuar (s : Sancao) : Option Sancao :=
  if s.esc = 0 then none else Sancao.ofEsc (s.esc - 1)

/-- Source: Lei 21/1985 [decreto] art. 86 n.º 1 (vigor 1900-01-01). Reincidence window: 3 years
(months). -/
def reincJanela : Nat := 36

/-- Source: Lei 21/1985 [decreto] art. 83-I a), 83-H n.º 1 d), 83-G f) (vigor 1900-01-01).
Illegitimate consecutive absences (working days): leve "> 3 e < 7"; grave "> 5 e < 11"; muito grave
"> 10 seguidos ou 20 interpolados em cada ano" (modelling choice: "mais de" is read as governing
both figures, so interpolated absences need > 20). -/
def ausLeve (d : Nat) : Bool := 3 < d && d < 7
def ausGrave (d : Nat) : Bool := 5 < d && d < 11
def ausMG (seguidos interpolados : Nat) : Bool := 10 < seguidos || 20 < interpolados

/-- Source: Lei 21/1985 [decreto] art. 83-G f) (vigor 1900-01-01). Abandono: "deixe de comparecer ao
serviço com expressa manifestação da intenção de abandonar o lugar, presumindo-se o abandono na
ausência injustificada durante 30 dias úteis seguidos". `d` = days of non-appearance. -/
def abandono (d : Nat) (expressa : Bool) : Bool := (0 < d && expressa) || 30 ≤ d

/-- Source: Lei 21/1985 [decreto] art. 102 n.º 2 (vigor 1900-01-01). "Ao abandono de lugar
corresponde sempre a sanção de demissão." -/
def demissaoObrigatoria (d : Nat) (expressa : Bool) : Bool := abandono d expressa

/-- Source: Lei 21/1985 [decreto] art. 83-H n.º 1 e), 83-I c) (vigor 1900-01-01). Delay indicators
(months after the end of the deadline): grave "seis meses", leve "três meses". -/
def atrasoIndicado (m : Nat) : Option Gravidade :=
  if 6 ≤ m then some .grave else if 3 ≤ m then some .leve else none

/-- Source: Lei 21/1985 [decreto] art. 83-H n.º 1 m) (vigor 1900-01-01). Residual downgrade of a
listed conduct missing the proémio requisites: only muito grave → grave. -/
def residual : Gravidade → Option Gravidade
  | .muitoGrave => some .grave
  | _ => none

/-- Source: Lei 21/1985 [decreto] art. 83-B n.ºs 1–2 (vigor 1900-01-01). Caducidade: one year
(12 months) from the infraction; 60 days from knowledge by the council without "procedimento
disciplinar". Days elapsed since knowledge until PD / inquérito instauração (none = never). -/
def caducaAno : Nat := 12
def caduca60 (pd _inq : Option Nat) : Bool :=
  match pd with
  | some t => 60 < t
  | none => true

/-- Source: Lei 21/1985 [decreto] art. 83-C n.º 1, 83-D n.º 1 (vigor 1900-01-01). Procedure
prescribes 18 months after instauração (+ suspension, ≤ 6 months under 83.º-D). -/
def prescProc : Nat := 18
def suspPrescMax : Nat := 6

/-- Source: Lei 21/1985 [decreto] art. 113 n.º 3 (vigor 1900-01-01). Preventive suspension ≤ 180
days, extendable by 60 (the n.º 4 extension when a criminal process coexists is not modelled). Art. 113 n.º 1: requires an infraction to which at least transferência
applies. -/
def prevSuspMax : Nat := 180 + 60
def prevSuspAdmissivel (g : Gravidade) : Bool :=
  [Sancao.transferencia, .suspensao, .aposentacao, .demissao].any (aplicavel g)

/-- Procedural deadlines in days, EMJ: art. 115 n.ºs 1–3 (5 notice, 60 instrução, +30), art. 117
n.ºs 1, 3 (10), art. 118 n.ºs 3–4 (20 defesa, "prorrogado até 30"), art. 120 (15 relatório),
art. 123-D n.ºs 1, 3 (3 months inquérito, "até ao limite previsto no n.º 1"), art. 125 n.ºs 1, 3
(6 months sindicância, "até ao limite máximo da respetiva duração").
Source: Lei 21/1985 [decreto] arts. 115, 117, 118, 120, 123-D, 125 (vigor 1900-01-01). -/
structure Prazos where
  aviso : Nat
  instrucao : Nat
  instrucaoProrrog : Nat
  acusacao : Nat
  defesa : Nat
  defesaProrrog : Nat
  relatorio : Nat
  inqueritoMeses : Nat
  inqueritoProrrog : Nat
  sindicanciaMeses : Nat
  sindicanciaProrrog : Nat
  deriving DecidableEq, Repr

def prazos : Prazos := ⟨5, 60, 30, 10, 20, 30, 15, 3, 3, 6, 6⟩

/-- Source: Lei 21/1985 [decreto] art. 9 n.ºs 1–2 (vigor 1900-01-01). 22 working days + 1 per
10 years of service; 20 consecutive. -/
def ferias (anos : Nat) : Nat := 22 + anos / 10
def feriasSeguidos : Nat := 20

/-- Source: Lei 21/1985 [decreto] art. 10 n.º 1 (vigor 1900-01-01). ≤ 3 per month, ≤ 10 per year. -/
def ausMes : Nat := 3
def ausAno : Nat := 10

/-- Source: Lei 21/1985 [decreto] art. 10-A n.º 2 (vigor 1900-01-01). ≤ 6 per year, periods ≤ 2. -/
def dispAno : Nat := 6
def dispConsec : Nat := 2

/-- Source: Lei 21/1985 [decreto] art. 34 n.º 3, 36 n.º 1 (vigor 2020-01-01). First notação at 3
years; ordinary inspections 4 years later, then every 5 years. Year of the k-th ordinary
classification (k = 0 is the first notação). -/
def ordinaria : Nat → Nat
  | 0 => 3
  | k + 1 => ordinaria k + (if k = 0 then 4 else 5)

/-- Source: Lei 21/1985 [decreto] art. 36 n.º 3 (vigor 2020-01-01). Extraordinary inspection at the
request of the judge "desde que a última inspeção ordinária tenha ocorrido há mais de três anos".
Times in years: `ultOrd` last ordinary, `ultQualquer` last inspection of any kind. -/
def extraordinariaReq (agora ultOrd _ultQualquer : Nat) : Bool := ultOrd + 3 < agora

/-- Source: Lei 21/1985 [decreto] art. 34 n.º 4 (vigor 2020-01-01). "No caso de falta de
classificação não imputável ao juiz de direito, presume-se a de Bom." -/
def presumida (_anterior : Option Classif) : Classif := .bom

/-- Source: Lei 21/1985 [decreto] art. 14 n.ºs 4, 6 (vigor 1900-01-01). Opening of a vacancy:
`some b` = the text says so, `none` = silent. Licences b) and c) do not open a vacancy, save
n.º 6 (formação > 1 year does). -/
def abreVaga : Licenca → Nat → Nat → Option Bool
  | .formacao, meses, dias => some (maisDeMeses 12 meses dias)
  | .orgInternacional, _, _ => some false
  | _, _, _ => none

/-- A year and ten days of training leave are more than a year. -/
example : abreVaga .formacao 12 10 = some true ∧ abreVaga .formacao 12 0 = some false := by
  decide

/-- Source: Lei 21/1985 [decreto] art. 14 n.º 7 (vigor 1900-01-01). Licences a), d), e) imply
discount in seniority. -/
def descontaAntiguidade : Licenca → Bool
  | .ateUmAno | .conjuge | .longaDuracao => true
  | _ => false

/-- Source: Lei 21/1985 [decreto] art. 13 n.º 1, 12 e) (vigor 1900-01-01). Unpaid leave requires
more than five years of service; long leave > 1 year and < 15 years (whole months and days). -/
def licencaElegivel (mesesServico dias : Nat) : Bool := maisDeMeses 60 mesesServico dias
def longaDuracaoOk (meses dias : Nat) : Bool := maisDeMeses 12 meses dias && decide (meses < 180)

/-- Five years and ten days are more than five; a year and ten days, more than one. -/
example : licencaElegivel 60 10 = true ∧ licencaElegivel 60 0 = false ∧
    longaDuracaoOk 12 10 = true ∧ longaDuracaoOk 12 0 = false := by decide

/-- Grounds of cessation of 70.º n.º 1 a)–d) plus the licences of 12.º a)–c). -/
inductive Causa | idade70 | desligamento | novaSituacao | longaDuracao15
  | licAteUmAno | licFormacao | licOrgInt
  deriving DecidableEq, Repr

/-- Source: Lei 21/1985 [decreto] art. 70 n.º 2 (vigor 2020-01-01). "Nos casos previstos no número
anterior e nas alíneas a) a c) do artigo 12.º, os magistrados judiciais que tenham iniciado qualquer
julgamento prosseguem os seus termos até final, salvo … se a mudança de situação resultar de ação
disciplinar." -/
def continuaJulgamento (_c : Causa) (_anui disciplinar : Bool) : Bool := !disciplinar

/-- Source: Lei 21/1985 [decreto] art. 75 (vigor 1900-01-01). Tie-break of seniority for same-date
appointments: a) graduation list, b) order of access, c) otherwise the previous post. -/
inductive Caso | cursoComLista | concurso | outro deriving DecidableEq, Repr
def desempate : Caso → Option String
  | .cursoComLista => some "lista de graduação"
  | .concurso => some "ordem de acesso"
  | .outro => some "antiguidade relativa ao lugar anterior"

/-- Source: Lei 21/1985 [anexo3] anexo II (vigor 2020-01-01). Rows as written: (year, age years,
age months, service years, service months, parenthesised figure in tenths). The last row is
"2020 e seguintes". -/
def anexoII : List (Nat × Nat × Nat × Nat × Nat × Nat) :=
  [ (2011, 60, 6, 36, 6, 365), (2012, 61, 0, 37, 0, 370), (2013, 61, 6, 37, 6, 375),
    (2014, 62, 0, 38, 0, 380), (2015, 62, 6, 38, 6, 385), (2016, 63, 0, 39, 0, 390),
    (2017, 63, 6, 39, 6, 395), (2018, 64, 0, 40, 0, 400), (2019, 64, 6, 40, 0, 400),
    (2020, 65, 0, 40, 0, 400) ]

/-- Source: Lei 21/1985 [decreto] art. 64 n.ºs 1, 4 (vigor 1900-01-01). 25 years of magistracy,
not required for entrants into the CEJ aged more than 40. -/
def magistraturaMin : Nat := 25 * 12
def isencaoIdade : Nat := 40

end EMJ

/-! ## Encoding 2: Estatuto do Ministério Público (Lei 68/2019) -/
namespace EMP

/-- Source: Lei 68/2019 [decreto] art. 227 n.º 1 (vigor 1900-01-01). -/
def escala : List Sancao :=
  [.advertencia, .multa, .transferencia, .suspensao, .aposentacao, .demissao]

def alinea227 (i : Nat) : Option Sancao := escala[i]?

/-- Source: Lei 68/2019 [decreto] arts. 234, 235 n.º 1, 236 n.º 1, 237 n.º 1, 238 n.º 1
(vigor 1900-01-01). -/
def aplicavel : Gravidade → Sancao → Bool
  | .leve, .advertencia => true
  | .grave, .multa => true
  | .grave, .transferencia => true
  | .grave, .suspensao => true
  | .muitoGrave, .transferencia => true
  | .muitoGrave, .suspensao => true
  | .muitoGrave, .aposentacao => true
  | .muitoGrave, .demissao => true
  | _, _ => false

/-- Source: Lei 68/2019 [decreto] art. 225 n.º 1 (vigor 1900-01-01). Months. -/
def prescSancao : Sancao → Nat
  | .advertencia => 6 | .multa => 6 | .transferencia => 12
  | .suspensao => 36 | .aposentacao => 60 | .demissao => 60

/-- Source: Lei 68/2019 [decreto] art. 276 n.º 1 (vigor 1900-01-01). Months. -/
def reab : Sancao → Option Nat
  | .advertencia => some 6 | .multa => some 12 | .transferencia => some 24
  | .suspensao => some 36 | _ => none

/-- Source: Lei 68/2019 [decreto] art. 275 n.º 3 (vigor 1900-01-01). "alíneas a) a d) do n.º 1 do
artigo 227.º". -/
def reabSemRevisao (s : Sancao) : Bool :=
  [0, 1, 2, 3].any (fun i => alinea227 i == some s)

/-- Source: Lei 68/2019 [decreto] art. 278 (vigor 1900-01-01). Months. -/
def cancel : Sancao → Option Nat
  | .advertencia => some 24 | .multa => some 60 | .transferencia => some 96
  | .suspensao => some 120 | _ => none

/-- Source: Lei 68/2019 [decreto] art. 224 n.ºs 1–2 (vigor 1900-01-01). Months. -/
def suspExec : Sancao → Option (Nat × Nat)
  | .advertencia => some (6, 12) | .multa => some (6, 12)
  | .suspensao => some (12, 24) | _ => none

/-- Source: Lei 68/2019 [decreto] art. 229 n.ºs 1–2 (vigor 1900-01-01). -/
def multaMin : Nat := 1
def multaMax : Nat := 6
def multaCumuloMax : Nat := 90

/-- Source: Lei 68/2019 [decreto] art. 231 n.º 2 (vigor 1900-01-01). -/
def suspMin : Nat := 20
def suspMax : Nat := 240

/-- Source: Lei 68/2019 [decreto] art. 222 n.º 2 (vigor 1900-01-01). "Se a sanção disciplinar
aplicável for a de multa ou suspensão de exercício … um terço ou um quarto do limite máximo". -/
def reincMinFrac : Sancao → Option Nat
  | .multa => some 3
  | .suspensao => some 4
  | _ => none

/-- Source: Lei 68/2019 [decreto] art. 222 n.º 3 (vigor 1900-01-01). -/
def agravar (s : Sancao) : Option Sancao :=
  if (reincMinFrac s).isSome then some s else Sancao.ofEsc (s.esc + 1)

/-- Source: Lei 68/2019 [decreto] art. 220 (vigor 1900-01-01). -/
def atenuar (s : Sancao) : Option Sancao :=
  if s.esc = 0 then none else Sancao.ofEsc (s.esc - 1)

/-- Source: Lei 68/2019 [decreto] art. 222 n.º 1 (vigor 1900-01-01). -/
def reincJanela : Nat := 36

/-- Source: Lei 68/2019 [decreto] art. 216 a), 215 n.º 1 d), 214 f) (vigor 1900-01-01). -/
def ausLeve (d : Nat) : Bool := 3 < d && d < 7
def ausGrave (d : Nat) : Bool := 5 < d && d < 11
def ausMG (seguidos interpolados : Nat) : Bool := 10 < seguidos || 20 < interpolados

/-- Source: Lei 68/2019 [decreto] art. 122 n.ºs 1–2 (vigor 1900-01-01). "deixe de comparecer ao
serviço durante 10 dias, manifestando expressamente a intenção de abandonar o lugar, ou faltar
injustificadamente durante 30 dias úteis seguidos". Modelling choice: a single day count `d` is
used for both limbs although the text says "10 dias" (not "úteis") in the first and "30 dias úteis"
in the second, and `30 ≤ d` presumes the absence is unjustified. -/
def abandono (d : Nat) (expressa : Bool) : Bool := (10 ≤ d && expressa) || 30 ≤ d

/-- Source: Lei 68/2019 [decreto] art. 238 n.º 2 (vigor 1900-01-01). -/
def demissaoObrigatoria (d : Nat) (expressa : Bool) : Bool := abandono d expressa

/-- Source: Lei 68/2019 [decreto] art. 214 f) (vigor 1900-01-01): the muito grave item, worded as
in EMJ (express intent, no day count). -/
def mgAbandono (d : Nat) (expressa : Bool) : Bool := (0 < d && expressa) || 30 ≤ d

/-- Source: Lei 68/2019 [decreto] art. 215 n.º 1 e) (vigor 1900-01-01). "designadamente quando
decorrerem três meses desde o fim do prazo" (grave); 216.º has no delay item. -/
def atrasoIndicado (m : Nat) : Option Gravidade :=
  if 3 ≤ m then some .grave else none

/-- Source: Lei 68/2019 [decreto] art. 215 n.º 1 n), 216 c) (vigor 1900-01-01). -/
def residual : Gravidade → Option Gravidade
  | .muitoGrave => some .grave
  | .grave => some .leve
  | .leve => none

/-- Source: Lei 68/2019 [decreto] art. 209 n.ºs 1–2 (vigor 1900-01-01). "não seja instaurado o
competente procedimento disciplinar ou inquérito no prazo de 60 dias". -/
def caducaAno : Nat := 12
def caduca60 (pd inq : Option Nat) : Bool :=
  let ok : Option Nat → Bool := fun o => match o with | some t => t ≤ 60 | none => false
  !(ok pd || ok inq)

/-- Source: Lei 68/2019 [decreto] art. 210 n.º 1, 211 n.º 1 (vigor 1900-01-01). -/
def prescProc : Nat := 18
def suspPrescMax : Nat := 6

/-- Source: Lei 68/2019 [decreto] art. 251 n.ºs 1, 3 (vigor 1900-01-01). -/
def prevSuspMax : Nat := 180 + 60
def prevSuspAdmissivel (g : Gravidade) : Bool :=
  [Sancao.transferencia, .suspensao, .aposentacao, .demissao].any (aplicavel g)

/-- Source: Lei 68/2019 [decreto] arts. 253, 255, 256, 258, 267, 269 (vigor 1900-01-01). -/
def prazos : EMJ.Prazos := ⟨5, 60, 30, 10, 20, 30, 15, 3, 3, 6, 6⟩

/-- Source: Lei 68/2019 [decreto] art. 117 n.ºs 1–2 (vigor 1900-01-01). -/
def ferias (anos : Nat) : Nat := 22 + anos / 10
def feriasSeguidos : Nat := 20

/-- Source: Lei 68/2019 [decreto] art. 120 n.º 1 (vigor 1900-01-01). -/
def ausMes : Nat := 3
def ausAno : Nat := 10

/-- Source: Lei 68/2019 [decreto] art. 121 n.º 2 (vigor 1900-01-01). -/
def dispAno : Nat := 6
def dispConsec : Nat := 2

/-- Source: Lei 68/2019 [decreto] art. 141 n.º 3, 143 n.º 1 (vigor 1900-01-01). -/
def ordinaria : Nat → Nat
  | 0 => 3
  | k + 1 => ordinaria k + (if k = 0 then 4 else 5)

/-- Source: Lei 68/2019 [decreto] art. 143 n.º 5 (vigor 1900-01-01). "desde que a última inspeção
tenha ocorrido há mais de três anos". -/
def extraordinariaReq (agora _ultOrd ultQualquer : Nat) : Bool := ultQualquer + 3 < agora

/-- Source: Lei 68/2019 [decreto] art. 139 n.º 4 (vigor 1900-01-01). "presume-se a de Bom, salvo se
tiver havido classificação anterior, caso em que esta prevalece". -/
def presumida (anterior : Option Classif) : Classif := anterior.getD .bom

/-- Source: Lei 68/2019 [decreto] art. 126 n.ºs 5, 7 (vigor 1900-01-01). Licences a) and c) do not
open a vacancy; formação > 1 year does. -/
def abreVaga : Licenca → Nat → Nat → Option Bool
  | .ateUmAno, _, _ => some false
  | .orgInternacional, _, _ => some false
  | .formacao, meses, dias => if maisDeMeses 12 meses dias then some true else none
  | _, _, _ => none

/-- A year and ten days of training leave open a vacancy. -/
example : abreVaga .formacao 12 10 = some true ∧ abreVaga .formacao 12 0 = none := by decide

/-- Source: Lei 68/2019 [decreto] art. 126 n.º 8 (vigor 1900-01-01). -/
def descontaAntiguidade : Licenca → Bool
  | .ateUmAno | .conjuge | .longaDuracao => true
  | _ => false

/-- Source: Lei 68/2019 [decreto] art. 125 n.º 1, 124 e) (vigor 1900-01-01). -/
def licencaElegivel (mesesServico dias : Nat) : Bool := maisDeMeses 60 mesesServico dias
def longaDuracaoOk (meses dias : Nat) : Bool := maisDeMeses 12 meses dias && decide (meses < 180)

/-- Five years and ten days are more than five; a year and ten days, more than one. -/
example : licencaElegivel 60 10 = true ∧ licencaElegivel 60 0 = false ∧
    longaDuracaoOk 12 10 = true ∧ longaDuracaoOk 12 0 = false := by decide

/-- Source: Lei 68/2019 [decreto] art. 193 n.º 2 (vigor 1900-01-01). "Nos casos previstos nas
alíneas a) a c) do número anterior, o magistrado que tenha iniciado qualquer julgamento prossegue,
se anuir, os seus termos até final, salvo se a mudança de situação resultar de ação disciplinar." -/
def continuaJulgamento (c : EMJ.Causa) (anui disciplinar : Bool) : Bool :=
  (c == .idade70 || c == .desligamento || c == .novaSituacao) && anui && !disciplinar

/-- Source: Lei 68/2019 [decreto] art. 198 (vigor 1900-01-01). Only a) and b). -/
def desempate : EMJ.Caso → Option String
  | .cursoComLista => some "lista de graduação"
  | .concurso => some "ordem de acesso"
  | .outro => none

/-- Source: Lei 68/2019 [anexo5] anexo V (vigor 1900-01-01). -/
def anexoV : List (Nat × Nat × Nat × Nat × Nat × Nat) :=
  [ (2011, 60, 6, 36, 6, 365), (2012, 61, 0, 37, 0, 370), (2013, 61, 6, 37, 6, 375),
    (2014, 62, 0, 38, 0, 380), (2015, 62, 6, 38, 6, 385), (2016, 63, 0, 39, 0, 390),
    (2017, 63, 6, 39, 6, 395), (2018, 64, 0, 40, 0, 400), (2019, 64, 6, 40, 0, 400),
    (2020, 65, 0, 40, 0, 400) ]

/-- Source: Lei 68/2019 [decreto] art. 190 n.ºs 1, 11 (vigor 1900-01-01). -/
def magistraturaMin : Nat := 25 * 12
def isencaoIdade : Nat := 40

end EMP

/-! ## Equivalences between the two statutes -/

theorem escala_emj_eq_emp : EMJ.escala = EMP.escala := rfl

theorem aplicavel_emj_eq_emp (g : Gravidade) (s : Sancao) : EMJ.aplicavel g s = EMP.aplicavel g s := by
  cases g <;> cases s <;> rfl

theorem presc_emj_eq_emp (s : Sancao) : EMJ.prescSancao s = EMP.prescSancao s := by cases s <;> rfl
theorem reab_emj_eq_emp (s : Sancao) : EMJ.reab s = EMP.reab s := by cases s <;> rfl
theorem cancel_emj_eq_emp (s : Sancao) : EMJ.cancel s = EMP.cancel s := by cases s <;> rfl
theorem suspExec_emj_eq_emp (s : Sancao) : EMJ.suspExec s = EMP.suspExec s := by cases s <;> rfl
theorem reincMinFrac_emj_eq_emp (s : Sancao) : EMJ.reincMinFrac s = EMP.reincMinFrac s := by
  cases s <;> decide
theorem agravar_emj_eq_emp (s : Sancao) : EMJ.agravar s = EMP.agravar s := by cases s <;> decide
theorem atenuar_emj_eq_emp (s : Sancao) : EMJ.atenuar s = EMP.atenuar s := by cases s <;> rfl
theorem reabSemRevisao_emj_eq_emp (s : Sancao) : EMJ.reabSemRevisao s = EMP.reabSemRevisao s := by
  cases s <;> decide

theorem frames_emj_eq_emp :
    (EMJ.multaMin, EMJ.multaMax, EMJ.multaCumuloMax, EMJ.suspMin, EMJ.suspMax, EMJ.prevSuspMax,
      EMJ.reincJanela, EMJ.caducaAno, EMJ.prescProc, EMJ.suspPrescMax) =
    (EMP.multaMin, EMP.multaMax, EMP.multaCumuloMax, EMP.suspMin, EMP.suspMax, EMP.prevSuspMax,
      EMP.reincJanela, EMP.caducaAno, EMP.prescProc, EMP.suspPrescMax) := rfl

theorem prazos_emj_eq_emp : EMJ.prazos = EMP.prazos := rfl

theorem ausencia_emj_eq_emp (d i : Nat) :
    EMJ.ausLeve d = EMP.ausLeve d ∧ EMJ.ausGrave d = EMP.ausGrave d ∧ EMJ.ausMG d i = EMP.ausMG d i :=
  ⟨rfl, rfl, rfl⟩

theorem ferias_emj_eq_emp (n : Nat) : EMJ.ferias n = EMP.ferias n := rfl

theorem limites_emj_eq_emp :
    (EMJ.ausMes, EMJ.ausAno, EMJ.dispAno, EMJ.dispConsec, EMJ.feriasSeguidos) =
    (EMP.ausMes, EMP.ausAno, EMP.dispAno, EMP.dispConsec, EMP.feriasSeguidos) := rfl

theorem ordinaria_emj_eq_emp (k : Nat) : EMJ.ordinaria k = EMP.ordinaria k := by
  induction k with
  | zero => rfl
  | succ k ih => simp [EMJ.ordinaria, EMP.ordinaria, ih]

theorem licenca_emj_eq_emp (m d : Nat) (l : Licenca) :
    EMJ.licencaElegivel m d = EMP.licencaElegivel m d ∧
    EMJ.longaDuracaoOk m d = EMP.longaDuracaoOk m d ∧
    EMJ.descontaAntiguidade l = EMP.descontaAntiguidade l := by
  cases l <;> exact ⟨rfl, rfl, rfl⟩

theorem anexo_emj_eq_emp : EMJ.anexoII = EMP.anexoV := rfl

/-! ## Cross-reference consistency (EMJ refers by alínea, EMP by name) -/

/-- EMJ 86.º n.º 2 "alíneas b) e d) do n.º 1 do artigo 91.º" = multa and suspensão (EMP 222.º n.º 2). -/
theorem crossref_reincidencia_ok :
    EMJ.alinea91 1 = some .multa ∧ EMJ.alinea91 3 = some .suspensao := ⟨rfl, rfl⟩

/-- EMJ 132.º n.º 2 / EMP 275.º n.º 3 (alíneas a) a d)) match the domain of the rehabilitation table. -/
theorem crossref_reabilitacao_ok (s : Sancao) :
    EMJ.reabSemRevisao s = (EMJ.reab s).isSome ∧ EMP.reabSemRevisao s = (EMP.reab s).isSome := by
  cases s <;> decide

/-- The registrable-cancellation table has the same domain as the rehabilitation table. -/
theorem cancel_domain_eq_reab (s : Sancao) : (EMJ.cancel s).isSome = (EMJ.reab s).isSome := by
  cases s <;> rfl

/-! ## Ordering of the time tables -/

theorem presc_mono (s t : Sancao) (h : s.esc ≤ t.esc) : EMJ.prescSancao s ≤ EMJ.prescSancao t := by
  cases s <;> cases t <;> simp [Sancao.esc, EMJ.prescSancao] at h ⊢

theorem presc_not_strict : EMJ.prescSancao .advertencia = EMJ.prescSancao .multa := rfl

theorem reab_strict_mono (s t : Sancao) (a b : Nat) (hs : EMJ.reab s = some a)
    (ht : EMJ.reab t = some b) (h : s.esc < t.esc) : a < b := by
  cases s <;> cases t <;> simp [Sancao.esc, EMJ.reab] at hs ht h ⊢ <;> omega

theorem cancel_strict_mono (s t : Sancao) (a b : Nat) (hs : EMJ.cancel s = some a)
    (ht : EMJ.cancel t = some b) (h : s.esc < t.esc) : a < b := by
  cases s <;> cases t <;> simp [Sancao.esc, EMJ.cancel] at hs ht h ⊢ <;> omega

theorem presc_le_reab (s : Sancao) (a : Nat) (h : EMJ.reab s = some a) : EMJ.prescSancao s ≤ a := by
  cases s <;> simp [EMJ.reab, EMJ.prescSancao] at h ⊢ <;> omega

theorem reab_lt_cancel (s : Sancao) (a b : Nat) (ha : EMJ.reab s = some a)
    (hb : EMJ.cancel s = some b) : a < b := by
  cases s <;> simp [EMJ.reab, EMJ.cancel] at ha hb ⊢ <;> omega

/-! ## Sanction frames by severity; mitigation and aggravation steps -/

/-- Lowest / highest escalão applicable to each severity. -/
def lo : Gravidade → Nat | .leve => 0 | .grave => 1 | .muitoGrave => 2
def hi : Gravidade → Nat | .leve => 0 | .grave => 3 | .muitoGrave => 5
def Gravidade.rk : Gravidade → Nat | .leve => 0 | .grave => 1 | .muitoGrave => 2

theorem aplicavel_interval (g : Gravidade) (s : Sancao) :
    EMJ.aplicavel g s = true ↔ (lo g ≤ s.esc ∧ s.esc ≤ hi g) := by
  cases g <;> cases s <;> simp [EMJ.aplicavel, lo, hi, Sancao.esc]

theorem frames_move_up (g h : Gravidade) (hgh : g.rk ≤ h.rk) : lo g ≤ lo h ∧ hi g ≤ hi h := by
  cases g <;> cases h <;> simp [Gravidade.rk, lo, hi] at hgh ⊢

theorem aplicavel_overlap (s : Sancao) :
    (EMJ.aplicavel .grave s && EMJ.aplicavel .muitoGrave s) = true ↔
      (s = .transferencia ∨ s = .suspensao) := by
  cases s <;> simp [EMJ.aplicavel]

theorem leve_grave_disjoint (s : Sancao) :
    ¬ (EMJ.aplicavel .leve s = true ∧ EMJ.aplicavel .grave s = true) := by
  cases s <;> simp [EMJ.aplicavel]

/-- Mitigation leaves the frame (or is undefined) iff the base sanction is the frame's minimum. -/
def atenuarFora (g : Gravidade) (s : Sancao) : Bool :=
  match EMJ.atenuar s with
  | none => true
  | some t => !EMJ.aplicavel g t

theorem atenuar_fora_iff (g : Gravidade) (s : Sancao) (h : EMJ.aplicavel g s = true) :
    atenuarFora g s = true ↔ s.esc = lo g := by
  cases g <;> cases s <;> simp_all [EMJ.aplicavel, atenuarFora, EMJ.atenuar, Sancao.esc,
    Sancao.ofEsc, lo]

/-- Reincidence step leaves the frame (or is undefined). -/
def agravarFora (g : Gravidade) (s : Sancao) : Bool :=
  match EMJ.agravar s with
  | none => true
  | some t => !EMJ.aplicavel g t

theorem agravar_fora_iff (g : Gravidade) (s : Sancao) (h : EMJ.aplicavel g s = true) :
    agravarFora g s = true ↔ ((g = .leve ∧ s = .advertencia) ∨ (g = .muitoGrave ∧ s = .demissao)) := by
  cases g <;> cases s <;> simp_all [EMJ.aplicavel, agravarFora, EMJ.agravar, EMJ.reincMinFrac,
    EMJ.alinea91, EMJ.escala, Sancao.esc, Sancao.ofEsc] <;> decide

/-- Reincidence minimum ⌈max/q⌉ (we use the exact quotient condition `q·min ≥ max`). For any frame
[lo, hi] with q·lo < hi, the reincident minimum hi/q is strictly above lo and ≤ hi. -/
theorem reinc_min_raises (lo hi q : Nat) (h : q * lo < hi) (hdiv : hi % q = 0) :
    lo < hi / q ∧ hi / q ≤ hi := by
  refine ⟨?_, Nat.div_le_self _ _⟩
  have := Nat.div_add_mod hi q
  rw [hdiv] at this
  rcases Nat.lt_or_ge lo (hi / q) with h1 | h1
  · exact h1
  · have : q * (hi / q) ≤ q * lo := Nat.mul_le_mul_left q h1
    omega

theorem reinc_multa : EMJ.multaMax / 3 = 2 ∧ EMJ.multaMin < EMJ.multaMax / 3 := by decide
theorem reinc_susp : EMJ.suspMax / 4 = 60 ∧ EMJ.suspMin < EMJ.suspMax / 4 := by decide

/-! ## Concurso de infrações (87.º / 223.º): single sanction of the greatest gravity
(the further "agravada em função do concurso, se a sua moldura for variável" is not modelled). -/

def concurso : List Sancao → Option Sancao
  | [] => none
  | s :: rest =>
    match concurso rest with
    | none => some s
    | some t => if t.esc ≤ s.esc then some s else some t

theorem concurso_cons (a : Sancao) (rest : List Sancao) :
    concurso (a :: rest) =
      some (match concurso rest with
        | none => a
        | some t => if t.esc ≤ a.esc then a else t) := by
  simp only [concurso]
  cases concurso rest with
  | none => rfl
  | some t => by_cases h : t.esc ≤ a.esc <;> simp [h]

theorem concurso_none_iff (l : List Sancao) : concurso l = none ↔ l = [] := by
  cases l with
  | nil => simp [concurso]
  | cons a rest => simp [concurso_cons]

theorem concurso_ge (l : List Sancao) (r : Sancao) (h : concurso l = some r) :
    ∀ s ∈ l, s.esc ≤ r.esc := by
  induction l generalizing r with
  | nil => simp
  | cons a rest ih =>
    intro s hs
    rw [concurso_cons] at h
    simp only [Option.some.injEq] at h
    cases hc : concurso rest with
    | none =>
      rw [hc] at h
      have := (concurso_none_iff rest).1 hc
      subst this; simp at hs; subst hs; subst h; exact Nat.le_refl _
    | some t =>
      rw [hc] at h
      have iht := ih t hc
      simp only [List.mem_cons] at hs
      by_cases hle : t.esc ≤ a.esc
      · simp only [hle, if_true] at h; subst h
        rcases hs with hs | hs
        · subst hs; exact Nat.le_refl _
        · have := iht s hs; omega
      · simp only [hle, if_false] at h; subst h
        rcases hs with hs | hs
        · subst hs; omega
        · exact iht s hs

theorem concurso_mem (l : List Sancao) (r : Sancao) (h : concurso l = some r) : r ∈ l := by
  induction l generalizing r with
  | nil => simp [concurso] at h
  | cons a rest ih =>
    rw [concurso_cons] at h
    simp only [Option.some.injEq] at h
    cases hc : concurso rest with
    | none => rw [hc] at h; subst h; simp
    | some t =>
      rw [hc] at h
      by_cases hle : t.esc ≤ a.esc
      · simp only [hle, if_true] at h; subst h; simp
      · simp only [hle, if_false] at h; subst h; exact List.mem_cons_of_mem _ (ih t hc)

/-! ## Absence bands (83.º-I a) / 83.º-H d) / 83.º-G f); 216.º a) / 215.º d) / 214.º f)) -/

theorem ausencia_overlap_six (d : Nat) :
    (EMJ.ausLeve d && EMJ.ausGrave d) = true ↔ d = 6 := by
  simp [EMJ.ausLeve, EMJ.ausGrave]; omega

theorem ausencia_cover (d : Nat) (h : 4 ≤ d) :
    (EMJ.ausLeve d || EMJ.ausGrave d || EMJ.ausMG d 0) = true := by
  simp [EMJ.ausLeve, EMJ.ausGrave, EMJ.ausMG]; omega

theorem ausencia_gap_le3 (d : Nat) (h : d ≤ EMJ.ausMes) :
    (EMJ.ausLeve d || EMJ.ausGrave d || EMJ.ausMG d 0) = false := by
  simp [EMJ.ausLeve, EMJ.ausGrave, EMJ.ausMG, EMJ.ausMes] at h ⊢; omega

theorem ausencia_mg_disjoint (d : Nat) :
    EMJ.ausMG d 0 = true → EMJ.ausLeve d = false ∧ EMJ.ausGrave d = false := by
  simp [EMJ.ausLeve, EMJ.ausGrave, EMJ.ausMG]; omega

theorem abandono_presumido_mg (d : Nat) (h : 30 ≤ d) : EMJ.ausMG d 0 = true ∧ EMP.ausMG d 0 = true := by
  simp [EMJ.ausMG, EMP.ausMG]; omega

/-! ## Divergences -/

theorem atraso_divergence (m : Nat) :
    (EMJ.atrasoIndicado m ≠ EMP.atrasoIndicado m) ↔ (3 ≤ m ∧ m < 6) := by
  simp only [EMJ.atrasoIndicado, EMP.atrasoIndicado]
  by_cases h6 : 6 ≤ m
  · have h3 : 3 ≤ m := by omega
    simp [h6, h3]
  · by_cases h3 : 3 ≤ m
    · simp [h6, h3]; omega
    · simp [h6, h3]

theorem atraso_emp_stricter (m : Nat) (g : Gravidade) :
    EMJ.atrasoIndicado m = some g → EMP.atrasoIndicado m = some .grave := by
  simp only [EMJ.atrasoIndicado, EMP.atrasoIndicado]
  intro h
  split at h
  · simp; omega
  · split at h
    · simp; omega
    · simp at h

theorem abandono_emp_imp_emj (d : Nat) (e : Bool) :
    EMP.abandono d e = true → EMJ.abandono d e = true := by
  cases e <;> simp [EMP.abandono, EMJ.abandono] <;> omega

theorem abandono_divergence :
    EMJ.demissaoObrigatoria 5 true = true ∧ EMP.demissaoObrigatoria 5 true = false ∧
    EMP.mgAbandono 5 true = true := by decide

/-- Exact divergence set of the abandono definitions. -/
theorem abandono_diff_iff (d : Nat) (e : Bool) :
    (EMJ.abandono d e = true ∧ EMP.abandono d e = false) ↔ (e = true ∧ 0 < d ∧ d < 10) := by
  cases e <;> simp [EMP.abandono, EMJ.abandono] <;> omega

/-- In EMP, 214.º f) (muito grave) and 122.º (abandono ⇒ demissão) disagree on the same facts. -/
theorem emp_internal_abandono (d : Nat) :
    (EMP.mgAbandono d true = true ∧ EMP.abandono d true = false) ↔ (0 < d ∧ d < 10) := by
  simp [EMP.mgAbandono, EMP.abandono]; omega

theorem residual_divergence :
    EMJ.residual .grave = none ∧ EMP.residual .grave = some .leve ∧
    EMJ.residual .muitoGrave = EMP.residual .muitoGrave := ⟨rfl, rfl, rfl⟩

theorem caducidade60_emp_imp_emj (pd inq : Option Nat) :
    EMP.caduca60 pd inq = true → EMJ.caduca60 pd inq = true := by
  cases pd <;> cases inq <;> simp [EMP.caduca60, EMJ.caduca60] <;> omega

theorem caducidade60_strict :
    EMJ.caduca60 none (some 30) = true ∧ EMP.caduca60 none (some 30) = false := by decide

theorem extraordinaria_emp_imp_emj (agora o q : Nat) (hq : o ≤ q) :
    EMP.extraordinariaReq agora o q = true → EMJ.extraordinariaReq agora o q = true := by
  simp [EMP.extraordinariaReq, EMJ.extraordinariaReq]; omega

theorem extraordinaria_strict :
    EMJ.extraordinariaReq 10 5 9 = true ∧ EMP.extraordinariaReq 10 5 9 = false := by decide

theorem presuncao_divergence (a : Option Classif) :
    EMJ.presumida a ≠ EMP.presumida a ↔ (∃ c, a = some c ∧ c ≠ .bom) := by
  cases a with
  | none => simp [EMJ.presumida, EMP.presumida]
  | some c => cases c <;> simp [EMJ.presumida, EMP.presumida]

theorem vaga_divergence :
    EMJ.abreVaga .formacao 6 0 = some false ∧ EMP.abreVaga .formacao 6 0 = none ∧
    EMJ.abreVaga .ateUmAno 6 0 = none ∧ EMP.abreVaga .ateUmAno 6 0 = some false := by decide

/-- Where both statutes speak about the vacancy, they agree. -/
theorem vaga_agree_when_both (l : Licenca) (m d : Nat) (a b : Bool)
    (ha : EMJ.abreVaga l m d = some a) (hb : EMP.abreVaga l m d = some b) : a = b := by
  cases l
  all_goals cases hm : maisDeMeses 12 m d
  all_goals simp_all [EMJ.abreVaga, EMP.abreVaga]

theorem continua_emp_imp_emj (c : EMJ.Causa) (a d : Bool) :
    EMP.continuaJulgamento c a d = true → EMJ.continuaJulgamento c a d = true := by
  cases a <;> cases d <;> simp [EMP.continuaJulgamento, EMJ.continuaJulgamento]

theorem continua_strict :
    EMJ.continuaJulgamento .idade70 false false = true ∧
    EMP.continuaJulgamento .idade70 false false = false ∧
    EMJ.continuaJulgamento .longaDuracao15 true false = true ∧
    EMP.continuaJulgamento .longaDuracao15 true false = false := by decide

theorem tiebreak_gap (c : EMJ.Caso) :
    (EMJ.desempate c).isSome = true ∧ ((EMP.desempate c).isSome = false ↔ c = .outro) := by
  cases c <;> simp [EMJ.desempate, EMP.desempate]

/-! ## Readings of the extension clauses -/

/-- Reading "total": the extended deadline is at most `cap`. Reading "additive": original + cap. -/
def extTotal (_orig cap : Nat) : Nat := cap
def extAdd (orig cap : Nat) : Nat := orig + cap

/-- A reading is coherent for a clause when the extension actually extends. -/
def coherent (reading : Nat → Nat → Nat) (orig cap : Nat) : Bool := orig < reading orig cap

/-- The four extension clauses as (original, cap): 115.º (60, 30 days), 118.º n.º 4 (20, 30 days),
123.º-D (3, 3 months), 125.º (6, 6 months). -/
def clauses (p : EMJ.Prazos) : List (Nat × Nat) :=
  [(p.instrucao, p.instrucaoProrrog), (p.defesa, p.defesaProrrog),
   (p.inqueritoMeses, p.inqueritoProrrog), (p.sindicanciaMeses, p.sindicanciaProrrog)]

theorem prorrog_total_incoherent :
    (clauses EMJ.prazos).map (fun c => coherent extTotal c.1 c.2) = [false, true, false, false] := by
  decide

theorem prorrog_additive_coherent (orig cap : Nat) (h : 0 < cap) : coherent extAdd orig cap = true := by
  simp [coherent, extAdd]; omega

theorem prorrog_additive_all :
    (clauses EMJ.prazos).all (fun c => coherent extAdd c.1 c.2) = true := by decide

/-- Sum (days) of the instructor's deadlines (notice, instrução, acusação, relatório) and the
arguido's defence deadline, under the additive reading. -/
def instrutorDias (p : EMJ.Prazos) : Nat :=
  p.aviso + extAdd p.instrucao p.instrucaoProrrog + p.acusacao + extAdd p.defesa p.defesaProrrog
    + p.relatorio

/-- Modelling choice: the procedural "dias" are treated as working days and converted conservatively
to calendar days (×7/5) with a 30-day margin for notifications; even so they fit in 18 months
(= 540 days at 30 days/month). The CSM deliberation time is not bounded by the text and is not
counted. -/
theorem procedure_fits_prescription :
    instrutorDias EMJ.prazos = 170 ∧ instrutorDias EMJ.prazos * 7 / 5 + 30 < EMJ.prescProc * 30 := by
  decide

/-- Infraction (month 0) → instauração within caducidade → decision before prescription
(with ≤ 6 months 83.º-D suspension): at most 36 months. -/
theorem total_window_36 (inst susp dec : Nat) (h1 : inst ≤ EMJ.caducaAno)
    (h2 : susp ≤ EMJ.suspPrescMax) (h3 : dec ≤ inst + EMJ.prescProc + susp) : dec ≤ 36 := by
  simp [EMJ.caducaAno, EMJ.suspPrescMax, EMJ.prescProc] at *; omega

/-! ## Preventive suspension -/

theorem prev_susp_eq_max_susp : EMJ.prevSuspMax = EMJ.suspMax ∧ EMP.prevSuspMax = EMP.suspMax :=
  ⟨rfl, rfl⟩

theorem prev_susp_not_for_leve (g : Gravidade) :
    EMJ.prevSuspAdmissivel g = false ↔ g = .leve := by
  cases g <;> decide

/-! ## Suspension of execution vs prescription of the sanction -/

def suspOk (s : Sancao) (T : Nat) : Bool :=
  match EMJ.suspExec s with
  | some (a, b) => a ≤ T && T ≤ b
  | none => false

/-- Reading "prescription runs during suspension": for advertência/multa the minimum suspension
of execution equals the prescription period, and every admissible suspension T satisfies
presc ≤ T ≤ 2·presc — so the whole second part [presc, T] of the window (up to half of it) is time
in which a revocation (87.º-A n.º 4–5) finds the sanction already prescribed. Modelling note: the
suspension runs from notification (87.º-A n.º 3), prescription from the decision becoming
inimpugnável (88.º n.º 2); the two start points are identified here. -/
theorem presc_during_suspension_multa (s : Sancao) (hs : s = .advertencia ∨ s = .multa) (T : Nat)
    (hT : suspOk s T = true) :
    (EMJ.suspExec s).map Prod.fst = some (EMJ.prescSancao s) ∧
      EMJ.prescSancao s ≤ T ∧ T ≤ 2 * EMJ.prescSancao s := by
  rcases hs with rfl | rfl <;> simp [suspOk, EMJ.suspExec, EMJ.prescSancao] at hT ⊢ <;> omega

theorem presc_window_nonempty (s : Sancao) (hs : s = .advertencia ∨ s = .multa) (T : Nat)
    (hT : suspOk s T = true) : EMJ.prescSancao s ≤ T := by
  rcases hs with rfl | rfl <;> simp [suspOk, EMJ.suspExec, EMJ.prescSancao] at hT ⊢ <;> omega

theorem presc_during_suspension_susp (T t : Nat) (hT : suspOk .suspensao T = true) (ht : t ≤ T) :
    t < EMJ.prescSancao .suspensao := by
  simp [suspOk, EMJ.suspExec, EMJ.prescSancao] at hT ⊢; omega

theorem transf_not_suspendable : suspOk .transferencia 12 = false := rfl

/-! ## Reincidence window vs rehabilitation and registry -/

/-- Modelling note: the reincidence window runs from the condenação (86.º n.º 1), rehabilitation
from the aplicação (advertência, transferência) or the cumprimento (multa, suspensão) (133.º n.º 1),
cancellation from the execução (135.º); the comparison below takes these start points as equal,
so for multa / suspensão the rehabilitation date can only be later than stated. -/
theorem reinc_window_vs_cancel (s : Sancao) (b : Nat) (h : EMJ.cancel s = some b) (hs : 0 < s.esc) :
    EMJ.reincJanela < b := by
  cases s <;> simp [EMJ.cancel, Sancao.esc, EMJ.reincJanela] at h hs ⊢ <;> omega

theorem reinc_window_vs_reab (s : Sancao) (a : Nat) (h : EMJ.reab s = some a) (hs : 0 < s.esc) :
    a ≤ EMJ.reincJanela ∧ (a < EMJ.reincJanela ↔ (s = .multa ∨ s = .transferencia)) := by
  cases s <;> simp [EMJ.reab, Sancao.esc, EMJ.reincJanela] at h hs ⊢ <;> omega

/-! ## Multa: installments and cúmulo -/

/-- Deducting a multa of `k` daily remunerations `d` with monthly pay `R = 30·d`, in `m` monthly
installments each ≤ R/6 (so total ≤ m·R/6): then k ≤ 5·m. -/
theorem multa_installments_months (k d m R : Nat) (hR : R = 30 * d) (hd : 0 < d)
    (h : 6 * (k * d) ≤ m * R) : k ≤ 5 * m := by
  subst hR
  have : (6 * k) * d ≤ (30 * m) * d := by
    calc (6 * k) * d = 6 * (k * d) := by rw [Nat.mul_assoc]
      _ ≤ m * (30 * d) := h
      _ = (30 * m) * d := by rw [Nat.mul_comm 30 m, Nat.mul_assoc]
  have := Nat.le_of_mul_le_mul_right this hd
  omega

theorem cumulo_multa_outlives_prescription (d m R : Nat) (hR : R = 30 * d) (hd : 0 < d)
    (h : 6 * (EMJ.multaCumuloMax * d) ≤ m * R) : 3 * EMJ.prescSancao .multa ≤ m := by
  have := multa_installments_months EMJ.multaCumuloMax d m R hR hd h
  simp [EMJ.multaCumuloMax, EMJ.prescSancao] at *; omega

theorem sum_le_of_each (l : List Nat) (c : Nat) (h : ∀ x ∈ l, x ≤ c) : l.sum ≤ c * l.length := by
  induction l with
  | nil => simp
  | cons a t ih =>
    simp only [List.sum_cons, List.length_cons]
    have ha := h a (by simp)
    have ht := ih (fun x hx => h x (by simp [hx]))
    rw [Nat.mul_succ]; omega

theorem cumulo_needs_15 (l : List Nat) (h : ∀ x ∈ l, x ≤ EMJ.multaMax)
    (hs : EMJ.multaCumuloMax ≤ l.sum) : 15 ≤ l.length := by
  have := sum_le_of_each l _ h
  simp [EMJ.multaMax, EMJ.multaCumuloMax] at *; omega

/-! ## Absences and dispensas -/

theorem ausencias_need_four_months (l : List Nat) (h : ∀ x ∈ l, x ≤ EMJ.ausMes)
    (hs : l.sum = EMJ.ausAno) : 4 ≤ l.length := by
  have := sum_le_of_each l _ h
  simp [EMJ.ausMes, EMJ.ausAno] at *; omega

theorem dispensa_needs_three_periods (l : List Nat) (h : ∀ x ∈ l, x ≤ EMJ.dispConsec)
    (hs : l.sum = EMJ.dispAno) : 3 ≤ l.length := by
  have := sum_le_of_each l _ h
  simp [EMJ.dispConsec, EMJ.dispAno] at *; omega

/-! ## Holidays -/

theorem ferias_mono (a b : Nat) (h : a ≤ b) : EMJ.ferias a ≤ EMJ.ferias b := by
  simp [EMJ.ferias]; exact Nat.div_le_div_right h

theorem ferias_ge_seguidos (a : Nat) : EMJ.feriasSeguidos + 2 ≤ EMJ.ferias a := by
  simp [EMJ.ferias, EMJ.feriasSeguidos]

theorem ferias_step (a : Nat) : EMJ.ferias (a + 10) = EMJ.ferias a + 1 := by
  simp [EMJ.ferias]; omega

/-! ## Inspection periodicity -/

theorem ordinaria_closed (k : Nat) : EMJ.ordinaria (k + 1) = 5 * k + 7 := by
  induction k with
  | zero => rfl
  | succ k ih => simp [EMJ.ordinaria] at ih ⊢; omega

theorem ordinaria_gap (k : Nat) :
    EMJ.ordinaria k < EMJ.ordinaria (k + 1) ∧ EMJ.ordinaria (k + 1) ≤ EMJ.ordinaria k + 5 := by
  cases k with
  | zero => decide
  | succ k => rw [ordinaria_closed, ordinaria_closed]; omega

/-- With a requested extraordinary inspection allowed after > 3 years since the last ordinary one,
inside every ordinary gap after the first there is a year where the judge may request one. -/
theorem extraordinaria_window (k : Nat) :
    EMJ.extraordinariaReq (EMJ.ordinaria (k + 1) + 4) (EMJ.ordinaria (k + 1)) 0 = true ∧
    EMJ.ordinaria (k + 1) + 4 < EMJ.ordinaria (k + 2) := by
  rw [ordinaria_closed, ordinaria_closed]; simp [EMJ.extraordinariaReq]; omega

/-! ## Jubilação table (anexo II / anexo V) -/

/-- Closed forms (months), `k = year − 2011`. -/
def ageReq (y : Nat) : Nat := 726 + 6 * min (y - 2011) 9
def servReq (y : Nat) : Nat := 438 + 6 * min (y - 2011) 7

def rowAge (r : Nat × Nat × Nat × Nat × Nat × Nat) : Nat := r.2.1 * 12 + r.2.2.1
def rowServ (r : Nat × Nat × Nat × Nat × Nat × Nat) : Nat := r.2.2.2.1 * 12 + r.2.2.2.2.1

theorem table_closed_form :
    EMJ.anexoII.all (fun r => rowAge r == ageReq r.1 && rowServ r == servReq r.1) = true := by
  decide

/-- The parenthesised figure (36,5 … 40) equals the service requirement in every row. -/
theorem paren_consistent :
    EMJ.anexoII.all (fun r => r.2.2.2.2.2 * 12 == rowServ r * 10) = true := by decide

theorem table_years : EMJ.anexoII.map Prod.fst = (List.range 10).map (· + 2011) := by decide

theorem jub_age_mono (y₁ y₂ : Nat) (h : y₁ ≤ y₂) : ageReq y₁ ≤ ageReq y₂ := by
  simp [ageReq]; omega

theorem jub_serv_mono (y₁ y₂ : Nat) (h : y₁ ≤ y₂) : servReq y₁ ≤ servReq y₂ := by
  simp [servReq]; omega

theorem jub_age_const (y : Nat) (h : 2020 ≤ y) : ageReq y = 65 * 12 := by
  simp [ageReq]; omega

theorem jub_serv_const (y : Nat) (h : 2018 ≤ y) : servReq y = 40 * 12 := by
  simp [servReq]; omega

/-- An entrant aged `a` months who serves continuously has 25 years of magistracy at the anexo age
iff `a + 300 ≤ ageReq y`. The largest such entry age is exactly the 40-year exemption threshold iff
y ≥ 2020. -/
theorem exemption_threshold_iff (y : Nat) (hy : 2011 ≤ y) :
    ageReq y - EMJ.magistraturaMin = EMJ.isencaoIdade * 12 ↔ 2020 ≤ y := by
  simp [ageReq, EMJ.magistraturaMin, EMJ.isencaoIdade]; omega

theorem exemption_calibrated (y a : Nat) (hy : 2020 ≤ y) :
    a + EMJ.magistraturaMin ≤ ageReq y ↔ a ≤ EMJ.isencaoIdade * 12 := by
  simp [ageReq, EMJ.magistraturaMin, EMJ.isencaoIdade]; omega

theorem pre2020_gap (y : Nat) (hy0 : 2011 ≤ y) (hy : y < 2020) :
    ¬ (EMJ.isencaoIdade * 12 + EMJ.magistraturaMin ≤ ageReq y) := by
  simp [ageReq, EMJ.magistraturaMin, EMJ.isencaoIdade]; omega

/-! ## 70th birthday (70.º n.º 1 a) / 193.º n.º 1 a)) -/

def completa70 (b : Date) : Date := ⟨b.y + 70, b.m, b.d⟩

theorem seventieth_feb29_invalid (y : Nat) (h : Date.isLeap y = true) :
    (completa70 ⟨y, 2, 29⟩).valid = false := by
  have h4 : y % 4 = 0 := by
    unfold Date.isLeap at h
    simp at h
    omega
  have hl : Date.isLeap (y + 70) = false := by
    unfold Date.isLeap; simp; omega
  simp [completa70, Date.valid, Date.daysInMonth, hl]

/-! ## Pension formula R × T1 / C (68.º / 189.º) -/

def pensao (R T C : Nat) : Nat := R * min T C / C

theorem pensao_le_R (R T C : Nat) : pensao R T C ≤ R := by
  unfold pensao
  apply Nat.div_le_of_le_mul
  have : min T C ≤ C := Nat.min_le_right _ _
  calc R * min T C ≤ R * C := Nat.mul_le_mul_left _ this
    _ = C * R := Nat.mul_comm _ _

theorem pensao_mono (R T₁ T₂ C : Nat) (h : T₁ ≤ T₂) : pensao R T₁ C ≤ pensao R T₂ C := by
  unfold pensao
  apply Nat.div_le_div_right
  apply Nat.mul_le_mul_left
  omega

theorem pensao_full (R T C : Nat) (hC : 0 < C) (h : C ≤ T) : pensao R T C = R := by
  unfold pensao
  rw [Nat.min_eq_right h, Nat.mul_div_cancel _ hC]

/-! ## Effects of suspensão de exercício (104.º / 240.º) -/

/-- Source: Lei 21/1985 [decreto] art. 104 n.ºs 2–3 (vigor 1900-01-01); Lei 68/2019 [decreto]
art. 240 n.ºs 2–3 (vigor 1900-01-01). Possible additional effects of a suspension of `d` days:
(no promotion for 2 years, transfer). ≤ 120 days: only transfer (when prestige requires);
> 120 days: both. -/
def efeitosPossiveis (d : Nat) : Bool × Bool := (120 < d, true)

theorem efeitos_mono (d e : Nat) (h : d ≤ e) :
    ((efeitosPossiveis d).1 → (efeitosPossiveis e).1) := by
  simp [efeitosPossiveis]; omega

/-- Every admissible suspension (20–240 days) sits on one side of the 120-day cliff; the cliff is
strictly inside the frame and equals half of the maximum. -/
theorem efeitos_cliff_inside : EMJ.suspMin < 120 ∧ 120 < EMJ.suspMax ∧ 2 * 120 = EMJ.suspMax := by
  decide

/-! ## Long leave and cessation -/

/-- 12.º e) leave lasts < 15 years, so 70.º n.º 1 d) (15 uninterrupted years) can only be met by
the leave reaching its own maximum (14.º n.º 10 exoneration). -/
theorem longa_never_reaches_cessacao (m d : Nat) (h : EMJ.longaDuracaoOk m d = true) :
    m < 15 * 12 := by
  simp [EMJ.longaDuracaoOk] at h; omega

theorem formacao_vacancy_threshold (m d : Nat) :
    EMJ.abreVaga .formacao m d = some true ↔ 12 < m ∨ (m = 12 ∧ 0 < d) := by
  simp [EMJ.abreVaga, maisDeMeses]

end Law.Justica.Magistrados
