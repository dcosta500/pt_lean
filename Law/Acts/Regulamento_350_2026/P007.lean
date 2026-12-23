import Law.Common
import Law.Prazos.Counting

/-!
# Regulamento n.º 350/2026 (INA, I. P., working-time and telework regulation) — batch 007

## Articles formalized (context `anexo`)
5 (working time, 35 h / 7 h), 7 (rest interval), 8 (schedule modalities, changes of schedule), 9 (flexible
schedule), 10 (monthly settlement of the flexible schedule), 11 (jornada contínua), 13 (isenção de horário),
14 (meia jornada), 16 (occasional interruptions), 17 (trabalho suplementar), 18 (its limits), 20 (telework),
21 (hybrid telework), 22 (rights and duties in telework), 23 (duration and cessation of the telework agreement),
24 (pausa digital).

## Modelling choices and readings
* Times of day and durations are `Nat` minutes (`hm 14 30` = 14h30). Instants for notice periods measured in
  hours (arts. 21, 22) are absolute minutes. Days are `Date.toDays` numbers; "dias úteis" are counted with
  `Law.Prazos.addC (Cal.biz C)` for a holiday calendar `C` (Monday–Friday, not a holiday).
* A working day is a list of work segments `(início, fim)`. Art. 7 n.º 1 ("um intervalo de descanso") is read
  as exactly two segments, with a gap of 60 to 120 minutes and no segment longer than 5 hours. Art. 7 n.º 2
  (workers with disability): several intervals whose total does not exceed the 120-minute ceiling.
* Art. 9 is checked together with art. 7 on two-segment days (`diaFlexivelValido`). Art. 9 is not read as a
  "norma especial" excepting art. 7.
* Art. 10 n.º 2 a): a negative balance of `k` full daily durations gives `k` days of absence (n.º 3 speaks of
  "último dia e/ou dias"). `fechoMensal` encodes art. 10 alone, which does not state the consequence
  of a remainder below one daily duration; LTFP art. 111 n.º 3 does (see Notes).
  N.º 2 b): positive balance not counted as overtime gives a credit capped at 7 h. The "duração média diária"
  is a parameter (7 h by art. 5 n.º 3 for full time). N.º 5: carry-over for workers with disability when the
  balance (positive or negative) is at most 10 h in absolute value; otherwise the general rule applies.
* Art. 11 n.º 2: jornada contínua = 7 h − 1 h = 6 h a day; n.º 5: 5 h when cumulated with breastfeeding.
  The single break (≤ 30 min) counts as working time (n.º 1); no work stretch exceeds 5 h (n.º 4).
* Art. 13: the cases of LTFP art. 117 n.º 1 and art. 123 n.º 2 (n.º 6) and the admission "por lei ou IRCT"
  (n.º 2) are `Bool` inputs (not read here). Art. 14 n.º 2 a): age computed at the date of the request.
  Art. 14 n.º 3: 60 % in milli-percent (`60000`), exact (`Law.scaled`, units of 10⁻⁵ cent).
* Art. 16 n.º 2: the interruptions of a day must total less than the normal daily period.
* Art. 17 n.º 5: "cinco dias úteis" counted back from the day of the overtime; n.º 6: the rest day is one of
  the three working days following the weekly rest day worked.
* Art. 18 c) and d): "período normal de trabalho diário" is a parameter (7 h, or 6 h in jornada contínua).
* Art. 23 n.º 2: duration in months by `addMonths`; non-renewal notice in time iff given at least 15 days
  before the end day. N.º 3: cessation effective 60 days after the communication. N.º 4: denúncia within the
  first 30 days of execution. N.º 5 c): effective on the 10th working day after knowledge.
* Judgments ("devidamente fundamentado", "motivos atendíveis", "força maior", "necessidade especial",
  "não afetem o funcionamento do serviço") are `Bool` inputs.

## Findings
None.

## Notes (not findings)
* `defice_abaixo_de_um_dia_sem_efeito` (art. 10 n.º 2 a)), withdrawn as a finding: art. 10 alone
  marks an absence only for a deficit «igual ou superior à duração média diária do trabalho», and
  lets only workers with disability carry a debit over (n.º 5). But art. 26 n.º 1 applies the law
  «Em tudo o que não se encontre expressamente previsto no presente Regulamento», and Lei 35/2014
  (LTFP), anexo, art. 111 n.º 3, marks one absence «por cada período igual ou inferior à duração
  média diária do trabalho». So a monthly deficit below one daily duration also gives one absence.
* `saida_maxima_flexivel`: combined with art. 7 n.º 1 (one interval, at most 5 h in a row), the art. 9 window
  "até às 20h00" is never reached: the latest exit on a valid flexible day is 19h30; and `art9_intervalo_max`:
  the art. 9 window for the break (12h00–14h30, 2 h 30) is narrowed to 2 h by art. 7.
* `art18_art9_coerentes`: 7 h + 2 h of overtime (art. 18 b)) equals the 9-hour daily cap of art. 9 n.º 3.
* `reuniao_janela_igual_plataformas`, `reuniao_pode_cair_no_intervalo`: the art. 22 n.º 6 window (10h00–16h30)
  spans the two art. 9 platforms but also includes the art. 9 mandatory break window; only a rule "em regra".
* `revogacao_hibrido_mais_rapida`: for a hybrid agreement of indefinite duration, revocation under art. 23
  n.º 5 c) (10 working days, at most 14 calendar days without holidays) takes effect before the 60-day cessation of n.º 3; read as lex specialis
  (it needs a reasoned despacho of the dirigente máximo), so not a finding.
* Art. 8 n.º 6 exempts short changes from the consultation of n.º 5 but still requires "menção da consulta";
  art. 22 n.º 2 says "regime de trabalho" for "regime de teletrabalho"; art. 21 n.º 4 a) and art. 22 n.º 5
  repeat the 24-hour rule (with different officers named). Drafting slips without effect on the rule.
* Art. 13 n.º 3: "observância dos períodos normais de trabalho acordados" with "não sujeição aos limites
  máximos": encoded as no daily maximum, weekly duration still due (n.º 4).

## Left out
* Art. 8 n.º 8 and 9 (consider household; post the maps), art. 20 n.º 1, 4–6 and art. 22 n.º 1, 3, 4 (definitions,
  equal rights, equipment) beyond the Booleans they feed.
-/

namespace Law.Acts.Regulamento_350_2026.P007
open Law Law.Prazos

/-- Minutes since midnight. -/
def hm (h m : Nat) : Nat := h * 60 + m

/-- A work segment `(início, fim)` in minutes since midnight. -/
abbrev Seg := Nat × Nat

def segDur (s : Seg) : Nat := s.2 - s.1

/-- Total minutes worked in a list of segments. -/
def trabalhado : List Seg → Nat
  | [] => 0
  | s :: r => segDur s + trabalhado r

/-- Segments are well formed and in order. -/
def ordenados : List Seg → Bool
  | [] => true
  | [s] => decide (s.1 ≤ s.2)
  | a :: b :: r => decide (a.1 ≤ a.2) && decide (a.2 ≤ b.1) && ordenados (b :: r)

/-- Gaps (rest intervals) between consecutive segments. -/
def intervalos : List Seg → List Nat
  | a :: b :: r => (b.1 - a.2) :: intervalos (b :: r)
  | _ => []

/-! ## Art. 5 — working time and normal period -/

/-- Source: Regulamento 350/2026 [anexo] art. 5 n.º 1 (vigor 1900-01-01). Working time: performing the
activity or remaining at the disposal of the employer. N.º 2: interruptions during mandatory presence
authorised by the INA officer, in exceptional and reasoned cases, also count. -/
def tempoDeTrabalho (aDesempenhar adstrito : Bool) : Bool := aDesempenhar || adstrito

/-- Source: Regulamento 350/2026 [anexo] art. 5 n.º 2 (vigor 1900-01-01). An interruption during the
mandatory-presence period counts as working time iff authorised, exceptional and reasoned. -/
def interrupcaoContaArt5 (autorizadaDirigente excecional fundamentada : Bool) : Bool :=
  autorizadaDirigente && excecional && fundamentada

/-- Source: Regulamento 350/2026 [anexo] art. 5 n.º 3 (vigor 1900-01-01). Normal weekly period: 35 hours. -/
def pntSemanal : Nat := hm 35 0

/-- Source: Regulamento 350/2026 [anexo] art. 5 n.º 3 (vigor 1900-01-01). Normal daily period: 7 hours. -/
def pntDiario : Nat := hm 7 0

/-- Source: Regulamento 350/2026 [anexo] art. 5 n.º 3 (vigor 1900-01-01). Normal working days are Monday to
Friday (`Date.weekday` 0 … 4); a shorter legal period, if any, prevails. -/
def diaNormalDeTrabalho (t : Date) : Bool := decide (t.weekday < 5)

/-- Source: Regulamento 350/2026 [anexo] art. 5 n.º 3 (vigor 1900-01-01). Applicable daily period: 7 h unless a
shorter period is legally established. -/
def pntDiarioAplicavel (inferiorLegal : Option Nat) : Nat :=
  match inferiorLegal with
  | some d => min d pntDiario
  | none => pntDiario

/-- Source: Regulamento 350/2026 [anexo] art. 5 n.º 4 (vigor 1900-01-01). The limits may be reduced or exceeded
only in the cases expressly provided by law or IRCT. -/
def limitesAlteraveis (previstoLei previstoIRCT : Bool) : Bool := previstoLei || previstoIRCT

theorem semana_cinco_dias : 5 * pntDiario = pntSemanal := by decide

/-! ## Art. 7 — rest interval -/

/-- Source: Regulamento 350/2026 [anexo] art. 7 n.º 1 (vigor 1900-01-01). The daily work is split by one
rest interval of 1 to 2 hours so that no more than 5 consecutive hours are worked; not applicable to the
jornada contínua or to a regime under a special norm. -/
def art7Ok (jornadaContinua normaEspecial : Bool) (dia : List Seg) : Bool :=
  jornadaContinua || normaEspecial ||
  (dia.length == 2 && ordenados dia &&
    (intervalos dia).all (fun g => decide (hm 1 0 ≤ g) && decide (g ≤ hm 2 0)) &&
    dia.all (fun s => decide (segDur s ≤ hm 5 0)))

/-- Source: Regulamento 350/2026 [anexo] art. 7 n.º 2 (vigor 1900-01-01). Worker with disability, on request
and by despacho of the dirigente máximo: more than one interval, of different length, the total not
exceeding the legal limit (2 h). -/
def art7DeficienciaOk (requerimento despacho : Bool) (dia : List Seg) : Bool :=
  requerimento && despacho && ordenados dia && decide (2 ≤ dia.length) &&
    decide ((intervalos dia).foldl (· + ·) 0 ≤ hm 2 0)

/-! ## Art. 8 — modalities and changes of schedule -/

/-- Source: Regulamento 350/2026 [anexo] art. 8 n.º 1 (vigor 1900-01-01). The schedule modalities. -/
inductive Modalidade | flexivel | jornadaContinua | desfasado | isencao | meiaJornada | especifico
  deriving DecidableEq, Repr

/-- Source: Regulamento 350/2026 [anexo] art. 8 n.º 2 and 3 (vigor 1900-01-01). The default modality is the
flexible schedule; specific schedules (art. 15) only in reasoned cases. -/
def modalidadeAplicavel (fixada : Option Modalidade) (fundamentadoEspecifico : Bool) : Modalidade :=
  match fixada with
  | some .especifico => if fundamentadoEspecifico then .especifico else .flexivel
  | some m => m
  | none => .flexivel

/-- A change of schedule. -/
structure Alteracao where
  individualmenteAcordado : Bool
  unilateral : Bool
  fundamentada : Bool
  consultaTrabalhadores : Bool
  sindicalizadoConhecido : Bool
  consultaSindicato : Bool
  forcaMaiorIndispensavel : Bool
  duracaoDias : Nat
  registadaComMencao : Bool
  alteracoesCurtasNoAno : Nat   -- short changes already made this year, before this one
  diasAntecedencia : Nat

/-- Source: Regulamento 350/2026 [anexo] art. 8 n.º 4 to 7 (vigor 1900-01-01). Lawfulness of a change:
individually agreed schedules cannot be changed unilaterally (4); a change is reasoned and preceded by
consultation of the workers and, if the worker is a known union member, of the union, save force majeure (5);
changes of at most one week are exempt from (5) but are registered (6), at most three a year, with at least 7
days' notice (7). -/
def alteracaoLicita (a : Alteracao) : Bool :=
  !(a.individualmenteAcordado && a.unilateral) &&
  (if a.duracaoDias ≤ 7 then
     a.registadaComMencao && decide (a.alteracoesCurtasNoAno < 3) && decide (7 ≤ a.diasAntecedencia)
   else
     a.forcaMaiorIndispensavel ||
     (a.fundamentada && a.consultaTrabalhadores && (!a.sindicalizadoConhecido || a.consultaSindicato)))

/-! ## Art. 9 — flexible schedule -/

/-- Source: Regulamento 350/2026 [anexo] art. 9 n.º 3 (vigor 1900-01-01). At most 9 hours of work a day. -/
def maxDiarioFlexivel : Nat := hm 9 0

/-- Source: Regulamento 350/2026 [anexo] art. 9 n.º 3 and 4 (vigor 1900-01-01). A flexible day of two segments
(morning, afternoon): work between 08h00 and 20h00, platforms 10h00–12h00 and 14h30–16h30 covered, a break of at
least 1 hour within 12h00–14h30, and at most 9 hours worked. -/
def art9Ok (m t : Seg) : Bool :=
  decide (hm 8 0 ≤ m.1) && decide (m.1 ≤ hm 10 0) && decide (hm 12 0 ≤ m.2) &&
  decide (m.2 + hm 1 0 ≤ t.1) && decide (t.1 ≤ hm 14 30) &&
  decide (hm 16 30 ≤ t.2) && decide (t.2 ≤ hm 20 0) &&
  decide (segDur m + segDur t ≤ maxDiarioFlexivel)

/-- Source: Regulamento 350/2026 [anexo] art. 9 n.º 3 and 4 (vigor 1900-01-01). A flexible day valid under both
art. 9 and art. 7 n.º 1. -/
def diaFlexivelValido (m t : Seg) : Bool := art9Ok m t && art7Ok false false [m, t]

/-- Source: Regulamento 350/2026 [anexo] art. 9 n.º 5 (vigor 1900-01-01). The worker must also do urgent tasks
and overtime ordered by the superior beyond the platforms; failure is a breach of the flexible regime. -/
def deveresFlexivelCumpridos (tarefasNoPrazo servicoAssegurado urgentesAsseguradas suplementarFeito : Bool) :
    Bool := tarefasNoPrazo && servicoAssegurado && urgentesAsseguradas && suplementarFeito

/-- 09h00–12h30, 13h30–17h00: seven hours. -/
example : diaFlexivelValido (hm 9 0, hm 12 30) (hm 13 30, hm 17 0) = true := by decide

/-- With art. 7 n.º 1, no valid flexible day ends after 19h30 although art. 9 allows work until 20h00. -/
theorem saida_maxima_flexivel (m t : Seg) (h : diaFlexivelValido m t = true) : t.2 ≤ hm 19 30 := by
  simp [diaFlexivelValido, art9Ok, art7Ok, ordenados, intervalos, segDur, maxDiarioFlexivel, hm] at h
  simp [hm]; omega

/-- 19h30 is attained. -/
example : diaFlexivelValido (hm 10 0, hm 12 30) (hm 14 30, hm 19 30) = true := by decide

/-- The break of a valid flexible day lasts at most 2 h, though art. 9 n.º 4 b) allows 12h00–14h30. -/
theorem art9_intervalo_max (m t : Seg) (h : diaFlexivelValido m t = true) : t.1 - m.2 ≤ hm 2 0 := by
  simp [diaFlexivelValido, art9Ok, art7Ok, ordenados, intervalos, segDur, maxDiarioFlexivel, hm] at h
  simp [hm]; omega

/-- Every valid flexible day has at least the 4 hours of the platforms. -/
theorem flexivel_minimo_plataformas (m t : Seg) (h : diaFlexivelValido m t = true) :
    hm 4 0 ≤ segDur m + segDur t := by
  simp [diaFlexivelValido, art9Ok, art7Ok, ordenados, intervalos, segDur, maxDiarioFlexivel, hm] at h
  simp [segDur, hm]; omega

/-! ## Art. 10 — monthly settlement -/

/-- Outcome of the monthly settlement. -/
structure Fecho where
  faltasDias : Nat
  creditoMin : Nat
  deriving DecidableEq, Repr

/-- Source: Regulamento 350/2026 [anexo] art. 10 n.º 4 (vigor 1900-01-01). A minute counts for credits or to
compensate debits only within the functioning period, unless the superior authorises otherwise for a special
service reason. -/
def contaParaSaldo (dentroFuncionamento autorizadoFora : Bool) : Bool := dentroFuncionamento || autorizadoFora

/-- Source: Regulamento 350/2026 [anexo] art. 10 n.º 1 and 2 (vigor 1900-01-01). Monthly settlement of the
balance `saldo` (minutes, net of overtime) with daily duration `dmd`: one day of absence for each full `dmd`
of deficit (a); credit of the surplus up to 7 hours, to be used in the following month (b). -/
def fechoMensal (dmd : Nat) (saldo : Int) : Fecho :=
  if saldo < 0 then
    { faltasDias := if dmd = 0 then 0 else (saldo.natAbs) / dmd, creditoMin := 0 }
  else
    { faltasDias := 0, creditoMin := min saldo.toNat (hm 7 0) }

/-- Source: Regulamento 350/2026 [anexo] art. 10 n.º 3 (vigor 1900-01-01). The absences are imputed to the last
day(s) of the settlement period: the `k` days ending on `ultimoDia` (as day numbers). -/
def diasDeImputacao (ultimoDia : Nat) (k : Nat) : List Nat := (List.range k).map (ultimoDia - ·)

/-- Source: Regulamento 350/2026 [anexo] art. 10 n.º 5 (vigor 1900-01-01). Worker with disability: the surplus
or deficit is carried to the following month when it does not exceed 10 hours; otherwise the general settlement
applies. -/
def fechoDeficiencia (dmd : Nat) (saldo : Int) : Fecho ⊕ Int :=
  if saldo.natAbs ≤ hm 10 0 then .inr saldo else .inl (fechoMensal dmd saldo)

/-- Art. 10 alone marks no absence for a deficit below one daily duration. Not a finding: LTFP art.
111 n.º 3, which art. 26 n.º 1 makes applicable, marks one (see the header notes). -/
theorem defice_abaixo_de_um_dia_sem_efeito (dmd : Nat) (saldo : Int)
    (h1 : -(dmd : Int) < saldo) (h2 : saldo ≤ 0) : fechoMensal dmd saldo = ⟨0, 0⟩ := by
  unfold fechoMensal
  by_cases hs : saldo < 0
  · simp only [hs, if_true]
    have : saldo.natAbs < dmd := by omega
    by_cases hd : dmd = 0
    · simp [hd]
    · simp [hd, Nat.div_eq_of_lt this]
  · have : saldo = 0 := by omega
    subst this; simp

/-- For full time, by art. 10 alone: 6 h 59 of monthly deficit give no absence, 7 h give one. -/
example : fechoMensal pntDiario (-419) = ⟨0, 0⟩ ∧ fechoMensal pntDiario (-420) = ⟨1, 0⟩ := by decide

/-- The credit never exceeds 7 hours. -/
theorem credito_max (dmd : Nat) (saldo : Int) : (fechoMensal dmd saldo).creditoMin ≤ hm 7 0 := by
  unfold fechoMensal; split <;> simp [Nat.min_le_right]

/-! ## Art. 11 — jornada contínua -/

/-- Source: Regulamento 350/2026 [anexo] art. 11 n.º 2 and 5 (vigor 1900-01-01). Daily period in jornada
contínua: the normal daily period reduced by one hour; 5 hours when cumulated with breastfeeding. -/
def pntJornadaContinua (pntDia : Nat) (amamentacao : Bool) : Nat :=
  if amamentacao then hm 5 0 else pntDia - hm 1 0

/-- Source: Regulamento 350/2026 [anexo] art. 11 n.º 1, 2 and 4 (vigor 1900-01-01). A jornada contínua day: at
most one break of at most 30 minutes, counted as working time; no stretch over 5 hours; mainly in one period of
the day (judgment); the span equals the daily period. -/
def jornadaContinuaOk (pntDia : Nat) (amamentacao predominanteUmPeriodo : Bool) (dia : List Seg) : Bool :=
  predominanteUmPeriodo && ordenados dia && decide (dia.length ≤ 2) &&
  (intervalos dia).all (fun g => decide (g ≤ 30)) &&
  dia.all (fun s => decide (segDur s ≤ hm 5 0)) &&
  decide (trabalhado dia + (intervalos dia).foldl (· + ·) 0 = pntJornadaContinua pntDia amamentacao)

/-- Grounds of art. 11 n.º 3. -/
structure FundamentoJC where
  progenitorFilhoMenor12OuDefDoenca : Bool  -- a)
  adotanteMesmasCondicoes : Bool            -- b)
  netoMenor12SubstituiProgenitores : Bool   -- c)
  tutorConfiancaOuConjugeComunhao : Bool    -- d)
  trabalhadorEstudante : Bool               -- e)
  interesseTrabalhadorFundamentado : Bool   -- f)
  interesseServicoFundamentado : Bool       -- g)

/-- Source: Regulamento 350/2026 [anexo] art. 11 n.º 3 (vigor 1900-01-01). The jornada contínua may be
authorised (discretionary decision `autorizada`) in one of the cases a) to g). -/
def jornadaContinuaAutorizavel (f : FundamentoJC) : Bool :=
  f.progenitorFilhoMenor12OuDefDoenca || f.adotanteMesmasCondicoes || f.netoMenor12SubstituiProgenitores ||
  f.tutorConfiancaOuConjugeComunhao || f.trabalhadorEstudante || f.interesseTrabalhadorFundamentado ||
  f.interesseServicoFundamentado

def jornadaContinuaConcedida (f : FundamentoJC) (autorizada : Bool) : Bool :=
  jornadaContinuaAutorizavel f && autorizada

/-- 6 hours in jornada contínua require the break: a single stretch would exceed 5 hours. -/
theorem jc_seis_horas_exige_pausa (s : Seg) (p : Bool) :
    jornadaContinuaOk pntDiario false p [s] = false := by
  simp only [jornadaContinuaOk, ordenados, intervalos, List.all, trabalhado, pntJornadaContinua,
    pntDiario, hm]
  cases p <;> simp <;> omega

/-! ## Art. 13 — isenção de horário -/

/-- Source: Regulamento 350/2026 [anexo] art. 13 n.º 1 and 2 (vigor 1900-01-01). Directors are exempt by their
statute; others only by written agreement when the exemption is admitted by law or IRCT. -/
def isento (dirigente acordoEscrito admitidaLeiOuIRCT : Bool) : Bool :=
  dirigente || (acordoEscrito && admitidaLeiOuIRCT)

/-- Source: Regulamento 350/2026 [anexo] art. 13 n.º 3 and 4 (vigor 1900-01-01). An exempt worker is not
subject to the daily maximum but must still work the weekly legal duration. -/
def isentoCumpre (horasSemana : Nat) : Bool := decide (pntSemanal ≤ horasSemana)

/-- Source: Regulamento 350/2026 [anexo] art. 13 n.º 3 (vigor 1900-01-01). Whether the daily maximum (e.g.
art. 9 n.º 3) binds. -/
def maximoDiarioAplica (isentoHorario : Bool) : Bool := !isentoHorario

/-- Source: Regulamento 350/2026 [anexo] art. 13 n.º 6 (vigor 1900-01-01). Daily rest of 11 consecutive hours
between two working periods (instants in absolute minutes), save the cases of LTFP art. 117 n.º 1 and
art. 123 n.º 2 (input). -/
def descansoDiarioOk (fimPeriodo inicioSeguinte : Nat) (excecaoLTFP : Bool) : Bool :=
  excecaoLTFP || decide (fimPeriodo + hm 11 0 ≤ inicioSeguinte)

/-- Source: Regulamento 350/2026 [anexo] art. 13 n.º 5 and 7 (vigor 1900-01-01). Start/end hours and breaks
cannot be imposed on an exempt worker; either party may end the regime under the agreement. -/
def podeImporHoras (isentoHorario : Bool) : Bool := !isentoHorario

/-! ## Art. 14 — meia jornada -/

/-- Source: Regulamento 350/2026 [anexo] art. 14 n.º 2 (vigor 1900-01-01). Eligibility: 55 or more at the date of
the request and grandchildren under 12, or children under 12 or with disability or chronic disease. -/
def meiaJornadaElegivel (idadeNoRequerimento : Nat) (netoMenor12 filhoMenor12 filhoDefOuDoenca : Bool) : Bool :=
  (decide (55 ≤ idadeNoRequerimento) && netoMenor12) || filhoMenor12 || filhoDefOuDoenca

/-- Source: Regulamento 350/2026 [anexo] art. 14 n.º 1 (vigor 1900-01-01). Half of the full-time normal period. -/
def pntMeiaJornada (pntTempoCompleto : Nat) : Nat := pntTempoCompleto / 2

/-- Source: Regulamento 350/2026 [anexo] art. 14 n.º 3 (vigor 1900-01-01). Pay: 60 % of the full-time amount
(exact, units of 10⁻⁵ cent). -/
def remuneracaoMeiaJornada (total : Cents) : Int := scaled total 60000

/-- Source: Regulamento 350/2026 [anexo] art. 14 n.º 4 (vigor 1900-01-01). A refusal is valid only if reasoned
in writing. -/
def indeferimentoValido (fundamentadoPorEscrito : Bool) : Bool := fundamentadoPorEscrito

/-- Half the time, 60 % of the pay: the hourly pay rises by 20 %. -/
theorem meia_jornada_hora_mais_cara (x : Cents) (hx : 0 < x) :
    2 * remuneracaoMeiaJornada x = scaled x 120000 ∧ scaled x 100000 < 2 * remuneracaoMeiaJornada x := by
  unfold remuneracaoMeiaJornada scaled; unfold Cents at *; omega

/-! ## Art. 16 — occasional interruptions -/

/-- Grounds of art. 16 n.º 1. -/
inductive MotivoInterrupcao | necessidadePessoal | consentimento | motivoTecnico | saudeSeguranca
  deriving DecidableEq, Repr

/-- Source: Regulamento 350/2026 [anexo] art. 16 n.º 1 and 2 (vigor 1900-01-01). Occasional interruptions on one
of the grounds a) to d) count as working time if, in total, they stay below a full day of absence and do not
affect the service. -/
def interrupcoesContam (motivos : List MotivoInterrupcao) (totalMin pntDia : Nat) (afetaServico : Bool) : Bool :=
  !motivos.isEmpty && decide (totalMin < pntDia) && !afetaServico

/-! ## Arts. 17 and 18 — overtime -/

/-- Source: Regulamento 350/2026 [anexo] art. 17 n.º 1 and 2 (vigor 1900-01-01). Overtime (work outside the
schedule) is admissible for an occasional, transitory increase not justifying a hire, force majeure, or to
prevent or repair serious damage. -/
def suplementarAdmissivel (acrescimoTransitorio naoJustificaAdmissao forcaMaior prejuizosGraves : Bool) : Bool :=
  (acrescimoTransitorio && naoJustificaAdmissao) || forcaMaior || prejuizosGraves

/-- Source: Regulamento 350/2026 [anexo] art. 17 n.º 3 (vigor 1900-01-01). Prior written authorisation of the
dirigente máximo, save force majeure, then communicated and put in writing as soon as possible. -/
def autorizacaoSuplementarOk (previaEscrita forcaMaior comunicadaReduzidaEscrito : Bool) : Bool :=
  previaEscrita || (forcaMaior && comunicadaReduzidaEscrito)

/-- Source: Regulamento 350/2026 [anexo] art. 17 n.º 4 (vigor 1900-01-01). In the force-majeure case payment is
always due (otherwise it follows the general rules, input `devidoGeral`). -/
def pagamentoDevido (forcaMaior devidoGeral : Bool) : Bool := forcaMaior || devidoGeral

/-- The worker is informed at least five working days before the overtime (day numbers), save
exceptional conditions: five from the day of the information, which counts, to the eve («com uma
antecedência mínima de cinco dias, úteis»).

Source: Regulamento 350/2026 [anexo] art. 17 n.º 5 (vigor 1900-01-01); DL 47344/1966 [anexo] art.
279 b) (vigor 1900-01-01), counted back. -/
def avisoSuplementarOk (C : Cal) (aviso dia : Nat) (excecional : Bool) : Bool :=
  excecional || decide (addC C.biz (aviso - 1) 5 < dia)

/-- For overtime on Friday 20 March 2026, Sunday the 15th is too late and Friday the 13th is in
time. -/
example :
    let dia := Date.toDays ⟨2026, 3, 20⟩
    avisoSuplementarOk pt (Date.toDays ⟨2026, 3, 15⟩) dia false = false ∧
    avisoSuplementarOk pt (Date.toDays ⟨2026, 3, 13⟩) dia false = true := by decide +kernel

/-- Source: Regulamento 350/2026 [anexo] art. 17 n.º 6 (vigor 1900-01-01). Overtime on the mandatory weekly rest
day gives a paid compensatory rest day within the three following working days. -/
def descansoCompensatorioOk (C : Cal) (diaDescanso diaGozo : Nat) : Bool :=
  decide (diaDescanso < diaGozo) && C.biz diaGozo && decide (diaGozo ≤ addC C.biz diaDescanso 3)

/-- Exemptions of art. 17 n.º 8. -/
structure IsencaoSuplementar where
  deficiencia : Bool               -- a)
  gravidaPuerperaLactante : Bool   -- b)
  filhosMenor12OuDef : Bool        -- b)
  doencaCronica : Bool             -- c)
  estudante : Bool                 -- d)

/-- Source: Regulamento 350/2026 [anexo] art. 17 n.º 7 and 8 (vigor 1900-01-01). The worker must do the overtime
unless he asks to be excused for a valid reason, or falls under n.º 8 (the student only outside force majeure). -/
def obrigadoSuplementar (i : IsencaoSuplementar) (motivoAtendivel pedeDispensa forcaMaior : Bool) : Bool :=
  !(motivoAtendivel && pedeDispensa) &&
  !(i.deficiencia || i.gravidaPuerperaLactante || i.filhosMenor12OuDef || i.doencaCronica ||
    (i.estudante && !forcaMaior))

/-- Kind of day for the overtime limits. -/
inductive TipoDia | normal | descanso | feriado | meioDiaComplementar
  deriving DecidableEq, Repr

/-- Source: Regulamento 350/2026 [anexo] art. 18 n.º 1 a) (vigor 1900-01-01). 150 hours a year. -/
def limiteAnualSuplementar : Nat := hm 150 0

/-- Source: Regulamento 350/2026 [anexo] art. 18 n.º 1 b) to d) (vigor 1900-01-01). Daily overtime limit:
2 h on a normal day; the normal daily period on rest days and holidays; half of it on a complementary half-day. -/
def limiteDiarioSuplementar (pntDia : Nat) : TipoDia → Nat
  | .normal => hm 2 0
  | .descanso | .feriado => pntDia
  | .meioDiaComplementar => pntDia / 2

/-- Source: Regulamento 350/2026 [anexo] art. 18 n.º 1 (vigor 1900-01-01). Overtime of `hoje` minutes on a day of
kind `d`, after `anoAntes` minutes this year, is within the limits. -/
def suplementarDentroLimites (pntDia anoAntes hoje : Nat) (d : TipoDia) : Bool :=
  decide (hoje ≤ limiteDiarioSuplementar pntDia d) && decide (anoAntes + hoje ≤ limiteAnualSuplementar)

/-- 7 h + 2 h of overtime is exactly the art. 9 n.º 3 cap of 9 hours. -/
theorem art18_art9_coerentes : pntDiario + limiteDiarioSuplementar pntDiario .normal = maxDiarioFlexivel := by
  decide

/-! ## Arts. 20 to 24 — telework -/

/-- Source: Regulamento 350/2026 [anexo] art. 20 n.º 2 and 3 (vigor 1900-01-01). Telework beyond the CT art.
166.º-A cases needs prior agreement, tasks with technical autonomy, and a written agreement. -/
def teletrabalhoAdmissivel (casoCT166A acordoPrevio autonomiaTecnica acordoEscrito : Bool) : Bool :=
  acordoEscrito && (casoCT166A || (acordoPrevio && autonomiaTecnica))

/-- Source: Regulamento 350/2026 [anexo] art. 20 n.º 7 (vigor 1900-01-01). A maintenance visit (when the worker
cannot bring the equipment) needs at least 3 days' notice, save exceptional conditions, and takes place between
09h00 and 16h00 (start and end in minutes). -/
def visitaManutencaoOk (diaAviso diaVisita : Nat) (excecional : Bool) (inicio fim : Nat) : Bool :=
  (excecional || decide (diaAviso + 3 ≤ diaVisita)) &&
  decide (hm 9 0 ≤ inicio) && decide (inicio ≤ fim) && decide (fim ≤ hm 16 0)

/-- Source: Regulamento 350/2026 [anexo] art. 21 n.º 1 and 2 (vigor 1900-01-01). Hybrid telework applies when the
worker signed the contract (written) and the functions can be done remotely. -/
def hibridoAplica (contratoAssinado funcoesRemotas : Bool) : Bool := contratoAssinado && funcoesRemotas

/-- Source: Regulamento 350/2026 [anexo] art. 21 n.º 4 a) (vigor 1900-01-01). A call to on-site work binds if
notified at least 24 hours before (absolute minutes). -/
def convocacaoPresencialOk (notificacao comparencia : Nat) : Bool := decide (notificacao + hm 24 0 ≤ comparencia)

/-- Source: Regulamento 350/2026 [anexo] art. 22 n.º 5 (vigor 1900-01-01). Same 24-hour rule for the call by
the dirigente ou equiparado. -/
def convocacaoArt22Ok (notificacao comparencia : Nat) : Bool := convocacaoPresencialOk notificacao comparencia

/-- Source: Regulamento 350/2026 [anexo] art. 22 n.º 6 (vigor 1900-01-01). Meetings, as a rule, between 10h00 and
16h30, scheduled where possible at least 24 hours ahead. -/
def reuniaoRegular (inicio fim agendamento instanteInicio : Nat) (possivelAgendar : Bool) : Bool :=
  decide (hm 10 0 ≤ inicio) && decide (inicio ≤ fim) && decide (fim ≤ hm 16 30) &&
  (!possivelAgendar || decide (agendamento + hm 24 0 ≤ instanteInicio))

/-- Source: Regulamento 350/2026 [anexo] art. 22 n.º 7 (vigor 1900-01-01). Unjustified non-appearance after a
valid call is an absence (and may ground revocation of the telework). -/
def faltaPorNaoComparencia (convocadoValidamente compareceu justificado : Bool) : Bool :=
  convocadoValidamente && !compareceu && !justificado

/-- The art. 22 n.º 6 window has the same ends as the art. 9 platforms. -/
theorem reuniao_janela_igual_plataformas :
    reuniaoRegular (hm 10 0) (hm 16 30) 0 (hm 24 0) true = true ∧
    reuniaoRegular (hm 9 59) (hm 12 0) 0 (hm 24 0) true = false ∧
    reuniaoRegular (hm 14 30) (hm 16 31) 0 (hm 24 0) true = false := by decide

/-- A regular meeting can fall in the mandatory break window of art. 9 n.º 4 b). -/
theorem reuniao_pode_cair_no_intervalo :
    reuniaoRegular (hm 12 30) (hm 13 30) 0 (hm 24 0) true = true ∧
    hm 12 0 ≤ hm 12 30 ∧ hm 13 30 ≤ hm 14 30 := by decide

/-- Source: Regulamento 350/2026 [anexo] art. 23 n.º 1 and 2 (vigor 1900-01-01). A fixed-term agreement lasts
at most 6 months. -/
def duracaoDeterminadaOk (meses : Nat) : Bool := decide (meses ≤ 6)

/-- Source: Regulamento 350/2026 [anexo] art. 23 n.º 2 (vigor 1900-01-01). It renews for an equal period unless a
party declares in writing, at least 15 days before its end, that it does not want renewal. -/
def renova (termo : Date) (declaracaoNaoRenovacao : Option Date) : Bool :=
  match declaracaoNaoRenovacao with
  | some d => !decide (d.toDays + 15 ≤ termo.toDays)
  | none => true

/-- Source: Regulamento 350/2026 [anexo] art. 23 n.º 2 (vigor 1900-01-01). End day of a period of `meses` months
from `inicio`. -/
def termoAcordo (inicio : Date) (meses : Nat) : Date := addMonths inicio meses

/-- Source: Regulamento 350/2026 [anexo] art. 23 n.º 3 (vigor 1900-01-01). Indefinite term: cessation by written
communication, effective 60 days later (day numbers). -/
def efeitoCessacaoIndeterminado (comunicacao : Nat) : Nat := comunicacao + 60

/-- Source: Regulamento 350/2026 [anexo] art. 23 n.º 4 (vigor 1900-01-01). Either party may denounce during the
first 30 days of execution (day numbers; the first day is `inicioExecucao`). -/
def denunciaNoPeriodoInicial (inicioExecucao dia : Nat) : Bool :=
  decide (inicioExecucao ≤ dia) && decide (dia < inicioExecucao + 30)

/-- Source: Regulamento 350/2026 [anexo] art. 23 n.º 5 c) (vigor 1900-01-01). Revocation of the hybrid contract
by reasoned despacho: effective on the 10th working day after the worker learns of it. -/
def efeitoRevogacaoHibrido (C : Cal) (conhecimento : Nat) : Nat := addC C.biz conhecimento 10

/-- Source: Regulamento 350/2026 [anexo] art. 23 n.º 5 a) and b) (vigor 1900-01-01). The hybrid contract lapses
at the end of its term if not renewed. -/
def hibridoCaduca (termo : Date) (declaracaoNaoRenovacao : Option Date) : Bool := !renova termo declaracaoNaoRenovacao

/-- Revocation under n.º 5 c) takes effect before the 60-day cessation of n.º 3: with weekends only, 10 working
days end at most 14 days later (holidays would add at most a few days more). -/
theorem revogacao_hibrido_mais_rapida (d : Nat) :
    addC bizW d 10 ≤ d + 14 ∧ addC bizW d 10 < efeitoCessacaoIndeterminado d := by
  have h := (bizW_bounds d 10 (by decide)).2
  unfold efeitoCessacaoIndeterminado
  omega

/-- Source: Regulamento 350/2026 [anexo] art. 24 (vigor 1900-01-01). Between the end of one working day and the
start of the next, no professional e-mails or calls, save special and identified need. -/
def contactoPermitido (dentroDoHorario necessidadeEspecialIdentificada : Bool) : Bool :=
  dentroDoHorario || necessidadeEspecialIdentificada

end Law.Acts.Regulamento_350_2026.P007
