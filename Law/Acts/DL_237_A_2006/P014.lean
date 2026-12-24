import Law.Common
import Law.Prazos.Counting
import Law.Prazos.Auxiliares

/-!
# DL n.º 237-A/2006 (Regulamento da Nacionalidade Portuguesa), batch 014

Unqualified article numbers are those of the Regulamento (ctx `anexo`).

## Formalized
* art. 41 (processing and decision: 30-day analysis, 30-day invitation to correct, 60-day decision, prior hearing
  before refusal, presumed date of a registered-letter notification, returned letters, CPA counting),
* art. 42 (sustação, suspensions of n.ºs 3 and 4, nullity of acts, suspension of the opposition period, exceptions),
* art. 43-A n.ºs 2, 3, 4, 6 (mandatory electronic filing for represented parties, probative force of digitised
  documents, 10-year retention, presumed date of an electronic notification),
* art. 56 (opposition: 1-year period, grounds, the n.º 3 exception, the presumptions of ligação efetiva of n.ºs 4–5),
* art. 57 (duty to pronounce, dispensation of foreign criminal records, 30-day reply, participation to the MP),
* art. 61 (standing and 1-year period; indeferimento liminar goes to the CPTA),
* art. 69 (provisional registration of loss, 30-day opposition, conversion, remittance to the courts),
* art. 70 n.ºs 1–3 and 6 (eligibility to have the parents' foreign nationality removed or the circumstance noted).

## Modelling choices and readings
* Days are day numbers (`Date.toDays`). By art. 41 n.º 9 the counting of periods in these procedures follows the CPA,
  so "N dias" is `Law.Prazos.cpaEnd C false s N` (business days, start day excluded, end moved to an open day) for a
  calendar `C`; periods in years use `addMonths` (CC 279 c)), CPA 87 d) excluding them from the suspension.
* Arts. 56 n.º 1 and 61 n.º 1: the action is an act in court, outside these procedures, so the end
  of the year passes from a Sunday, a holiday or the judicial holidays (Código Civil, arts. 279 e)
  and 296). The other reading: the application may be filed during the judicial holidays, so they
  are not equated to Sundays.
* "dia útil" in art. 41 n.º 7 and 43-A n.º 6 is a business day of the calendar (`Cal.biz`). Reading A
  (`presuncaoCarta`): count 3 (5) business days, then apply the "primeiro dia útil seguinte" clause. Reading B
  (`presuncaoCartaB`): count 3 calendar days and move to a business day (the classic CPC formula).
* Art. 41 n.º 8: a letter sent to the chosen domicile is effective on the presumed day even if returned or not
  delivered; a returned/undelivered letter sent elsewhere has no presumed date (`none`).
* Art. 42 n.º 4: sentences are in months; "isolada ou cumulativamente, ultrapassem um ano" is `sum > 12`. The five
  years run from the trânsito em julgado and end on the corresponding day five years later (inclusive).
* Art. 42 n.º 5 is modelled as extending the 1-year opposition period of art. 56 n.º 1 by the days of suspension.
* Art. 56 n.º 2 b) is a single sentence of at least 36 months (no cumulus, unlike art. 42 n.º 4).
* Art. 56 n.º 5: the list is "designadamente", so other grounds are an input `outroFundamento` (adults only).
* Art. 57 n.º 7: a reply within 30 days that dispels the facts (a judgment input) avoids the participation; no reply
  in time always leads to it (n.º 8), and the MP then deduces opposition (n.º 9).
* Art. 61: the start of the year is not stated in the article; it is an input.
* Art. 70: the dates of entry into force of Lei 37/81, LO 2/2006 and LO 2/2020 are not in the text: parameters.
  "após a data da entrada em vigor" is strict; "já lavrado na data" is `≤`. In n.º 6, "há pelo menos um ano" is read
  (A) as qualifying both legal and factual residence; reading B attaches it to factual residence only.

## What the theorems show
* `presuncaoCarta_clausula_morta`, `presuncaoEletronica_clausula_morta`: under reading A the "primeiro dia útil
  seguinte … quando esse dia não seja útil" clause of art. 41 n.º 7 / 43-A n.º 6 never changes the result (for any
  calendar with business days); `leituras_carta_divergem`: readings A and B differ (Thu 17 Dec 2026: 22 vs 21 Dec).
* `eletronica_depois_da_carta`: an electronic notification not accessed is presumed strictly later than a registered
  letter registered on the same day.
* `sem_indeferimento_sem_audiencia`: art. 41 never yields a refusal before the 30-day hearing period has run.
* `oposicao_implica_suspensao`, `suspensao_sem_fundamento_oposicao`: every sentence that grounds opposition (56 n.º 2
  b)) also suspends the procedure (42 n.º 4), but sentences of 13–35 months, or a cumulus of shorter ones, suspend for
  five years without being a ground of opposition.
* `menor_nunca_melhor`, `menor_pior_tres_anos`: the presumption for minors (56 n.º 4) implies the adults' one (n.º 5
  d)), and a minor in school with 3 years of legal residence lacks the presumption an adult with the same facts has
  under n.º 5 c).
* `falta_resposta_participa`: under art. 57 no reply within 30 days always triggers participation and opposition.
* `conversao_sem_notificacao`: under art. 69 n.º 4 a provisional loss registration becomes definitive without any
  notification, which is the case n.º 6 reopens.
* `leituras_residencia_divergem`: the two readings of art. 70 n.º 6 differ for a parent legally resident < 1 year.

## Findings
* Arts. 41 n.º 7 and 43-A n.º 6: depends on the reading. The notification is presumed made «no
  terceiro dia útil posterior ao do registo ou no primeiro dia útil seguinte a esse, quando esse dia
  não seja útil» (the electronic one, «no 5.º dia útil»).
  - Reading A: only business days are counted. The day found is always one, so the second clause
    never changes the date (`presuncaoCarta_clausula_morta`, `presuncaoEletronica_clausula_morta`).
    It is redundant and harmless: the date is the same without it.
  - Reading B: calendar days are counted, and the end moves to a business day. The clause has an
    effect, and there is no redundancy (`presuncaoCartaB`, for the letter only; no theorem encodes
    it for the electronic notification).
  CPA art. 113 n.ºs 1 and 6 has the same clause and does not settle it.

## Left out
Art. 41 n.º 6 (free informative copy) and n.º 9 (subsidiary application of the CRC/CPA, used only for the counting);
art. 42 n.ºs 1, 7, 8; art. 43-A n.ºs 1, 5, 7–15 (electronic processing, portarias, databases); art. 57 n.ºs 4 and 6;
art. 69 n.ºs 1 and 7; art. 61 n.º 2 beyond routing to the CPTA. These state competences or procedure with no
decidable condition.
-/

namespace Law.Acts.DL_237_A_2006.P014

open Law Law.Prazos

/-! ## Art. 41 — processing and decision -/

/-- Source: DL 237-A/2006 [anexo] art. 41 n.º 1 (vigor 2022-04-15). End of the 30 days the CRC has, from receipt of
the declarations, for the summary analysis (CPA counting by n.º 9). -/
def fimAnalise (C : Cal) (rececao : Nat) : Nat := cpaEnd C false rececao 30

/-- Outcome of the summary analysis. -/
inductive Analise | indeferimentoLiminar | convidaSuprir | prossegue
  deriving DecidableEq, Repr

/-- Source: DL 237-A/2006 [anexo] art. 41 n.º 1 a), b) (vigor 2022-04-15). Declarations filed under art. 32 n.º 2
may be refused liminarly; otherwise a deficient or ill-documented auto leads to an invitation to correct. -/
def analise (apresentadaArt32n2 casoIndeferimentoLiminar deficienteOuMalInstruido : Bool) : Analise :=
  if apresentadaArt32n2 && casoIndeferimentoLiminar then .indeferimentoLiminar
  else if deficienteOuMalInstruido then .convidaSuprir else .prossegue

/-- Source: DL 237-A/2006 [anexo] art. 41 n.º 1 a) (vigor 2022-04-15). End of the 30 days the interested party has
to correct the deficiencies, from the notification. -/
def fimSuprimento (C : Cal) (notificacao : Nat) : Nat := cpaEnd C false notificacao 30

/-- Source: DL 237-A/2006 [anexo] art. 41 n.º 2 (vigor 2022-04-15). End of the 60 days for the decision, from the
conclusion of the instruction. -/
def fimDecisao (C : Cal) (fimInstrucao : Nat) : Nat := cpaEnd C false fimInstrucao 60

inductive Decisao | autoriza | indefere | notificarAudiencia | aguardaAudiencia
  deriving DecidableEq, Repr

/-- Source: DL 237-A/2006 [anexo] art. 41 n.ºs 2, 3, 4 (vigor 2022-04-15). If no refusal is foreseen the registration
is authorised; otherwise the party is notified of the grounds and has 30 days to reply, and only after that period
the conservador decides (authorising if the reply dispels the grounds). -/
def decisao (C : Cal) (vaiIndeferir : Bool) (notifAudiencia : Option Nat) (respostaAfasta : Bool) (t : Nat) :
    Decisao :=
  if !vaiIndeferir then .autoriza
  else match notifAudiencia with
    | none => .notificarAudiencia
    | some n => if cpaEnd C false n 30 < t then (if respostaAfasta then .autoriza else .indefere)
                else .aguardaAudiencia

theorem sem_indeferimento_sem_audiencia (C : Cal) (v : Bool) (na : Option Nat) (r : Bool) (t : Nat)
    (h : decisao C v na r t = .indefere) : ∃ n, na = some n ∧ cpaEnd C false n 30 < t := by
  unfold decisao at h
  cases v <;> simp at h
  cases na with
  | none => simp at h
  | some n =>
    simp at h
    by_cases hc : cpaEnd C false n 30 < t
    · exact ⟨n, rfl, hc⟩
    · simp [hc] at h

/-- Source: DL 237-A/2006 [anexo] art. 41 n.º 7 (vigor 2022-04-15). Registered letter: presumed served on the third
business day after registration, or the next business day if that day is not one (reading A). -/
def presuncaoCarta (C : Cal) (registo : Nat) : Nat := roll C.biz (addC C.biz registo 3)

/-- Reading B of art. 41 n.º 7: third calendar day, moved to the next business day. -/
def presuncaoCartaB (C : Cal) (registo : Nat) : Nat := roll C.biz (registo + 3)

/-- Source: DL 237-A/2006 [anexo] art. 41 n.ºs 7, 8 (vigor 2022-04-15). Date a registered-letter notification takes
effect: a letter sent to the chosen domicile counts even if returned or undelivered for absence. -/
def notificacaoCarta (C : Cal) (registo : Nat) (domicilioEscolhido devolvidaOuNaoEntregue : Bool) : Option Nat :=
  if domicilioEscolhido || !devolvidaOuNaoEntregue then some (presuncaoCarta C registo) else none

theorem carta_devolvida_produz_efeito (C : Cal) (r : Nat) (d : Bool) :
    notificacaoCarta C r true d = some (presuncaoCarta C r) := by
  simp [notificacaoCarta]

/-- Finding that depends on the reading: under reading A the second clause of art. 41 n.º 7 never
changes the date. Under reading B (`presuncaoCartaB`) it does. -/
theorem presuncaoCarta_clausula_morta (C : Cal) (hA : Adequate C.biz) (r : Nat) :
    presuncaoCarta C r = addC C.biz r 3 :=
  roll_self _ _ (addC_hit C.biz hA r 2)

/-- Readings A and B differ: registration on Thursday 17 Dec 2026 gives Tue 22 Dec (A) vs Mon 21 Dec (B). -/
theorem leituras_carta_divergem :
    presuncaoCarta pt (Date.toDays ⟨2026, 12, 17⟩) = Date.toDays ⟨2026, 12, 22⟩ ∧
    presuncaoCartaB pt (Date.toDays ⟨2026, 12, 17⟩) = Date.toDays ⟨2026, 12, 21⟩ := by
  decide

/-! ## Art. 42 — diligências, sustação and suspensions -/

inductive Via | atribuicao | vontade | naturalizacao | perda
  deriving DecidableEq, Repr

/-- Source: DL 237-A/2006 [anexo] art. 42 n.º 2 (vigor 2022-04-15). The registration is stayed while an action on
which the validity of the founding fact depends is pending, until a final judgment certificate is produced. -/
def sustado (acaoPendente certidaoTransitoApresentada : Bool) : Bool :=
  acaoPendente && !certidaoTransitoApresentada

/-- Source: DL 237-A/2006 [anexo] art. 42 n.º 3 (vigor 2022-04-15). Attribution or acquisition is suspended on
founded doubts about foreign documents or while diligences of the conservador/oficial are pending. -/
def suspensoN3 (via : Via) (duvidasFundadasDocEstrangeiro diligenciasPendentes : Bool) : Bool :=
  (via != .perda) && (duvidasFundadasDocEstrangeiro || diligenciasPendentes)

/-- A conviction: date of trânsito em julgado and the prison sentences (months). -/
structure Condenacao where
  transito : Date
  penasMeses : List Nat

/-- Source: DL 237-A/2006 [anexo] art. 42 n.º 4 (vigor 2022-04-15). Sentences that "isolada ou cumulativamente,
ultrapassem um ano de prisão". -/
def ultrapassaUmAno (ps : List Nat) : Bool := decide (ps.foldl (· + ·) 0 > 12)

/-- Source: DL 237-A/2006 [anexo] art. 42 n.ºs 4, 6 (vigor 2022-04-15). Acquisition by will or naturalisation is
suspended for five years from the trânsito of such a conviction, except for those adopted before Lei 37/81 or who
lost the nationality under the former law by marriage or voluntary acquisition. -/
def suspensoN4 (via : Via) (excecaoN6 : Bool) (cs : List Condenacao) (t : Date) : Bool :=
  (via == .vontade || via == .naturalizacao) && !excecaoN6 &&
    cs.any (fun c => ultrapassaUmAno c.penasMeses && decide (c.transito ≤ t) &&
      decide (t ≤ addMonths c.transito 60))

/-- Source: DL 237-A/2006 [anexo] art. 42 n.º 4 (vigor 2022-04-15). Acts performed during the suspension are null. -/
def atoNulo (via : Via) (excecaoN6 : Bool) (cs : List Condenacao) (dataAto : Date) : Bool :=
  suspensoN4 via excecaoN6 cs dataAto

/-- Source: DL 237-A/2006 [anexo] art. 56 n.º 1 (vigor 2022-04-15) and art. 42 n.º 5 (vigor 2022-04-15). Last day for
the MP's opposition action: one year from the registration of the acquisition, extended by the days during which the
count was suspended under art. 42 n.ºs 3 and 4. An end in the judicial holidays passes. -/
def fimOposicao (registo : Date) (diasSuspensos : Nat) : Nat :=
  ccEndJuizo calendario ((addMonths registo 12).toDays + diasSuspensos) 0

/-- The year ends on 5 August 2025, in the judicial holidays: the last day is 1 September. -/
example : Date.ofDays (fimOposicao ⟨2024, 8, 5⟩ 0) = ⟨2025, 9, 1⟩ := by decide +kernel

/-! ## Art. 43-A — electronic processing -/

/-- Source: DL 237-A/2006 [anexo] art. 43-A n.ºs 1, 2 (vigor 2022-04-15). Electronic practice of acts is optional
only for parties not represented by advogado or solicitador. -/
def eletronicaObrigatoria (representadoAdvSol : Bool) : Bool := representadoAdvSol

/-- Source: DL 237-A/2006 [anexo] art. 43-A n.º 3 (vigor 2022-04-15). Documents filed electronically by advogados or
solicitadores, correctly digitised and fully legible, have the force of the originals and dispense sending them,
except foreign-issued documents for an attribution request. -/
def dispensaOriginais (porAdvSol corretamenteDigitalizado integralmenteApreensivel atribuicaoDocEstrangeiro : Bool) :
    Bool :=
  porAdvSol && corretamenteDigitalizado && integralmenteApreensivel && !atribuicaoDocEstrangeiro

/-- Source: DL 237-A/2006 [anexo] art. 43-A n.º 4 (vigor 2022-04-15). The paper originals of electronically sent
documents must be kept for 10 years unless joined to the file; true when still under that duty on `t`. -/
def deveConservarOriginal (envio : Date) (juntoAoProcesso : Bool) (t : Date) : Bool :=
  !juntoAoProcesso && decide (t ≤ addMonths envio 120)

/-- Source: DL 237-A/2006 [anexo] art. 43-A n.º 6 (vigor 2022-04-15). Electronic notification: presumed on the 5th
business day after sending (or the next business day), unless accessed earlier, then on the access date. -/
def presuncaoEletronica (C : Cal) (envio : Nat) (acesso : Option Nat) : Nat :=
  let p := roll C.biz (addC C.biz envio 5)
  match acesso with
  | some a => if a < p then a else p
  | none => p

/-- The same finding, under reading A, for the electronic notification of art. 43-A n.º 6. -/
theorem presuncaoEletronica_clausula_morta (C : Cal) (hA : Adequate C.biz) (s : Nat) :
    presuncaoEletronica C s none = addC C.biz s 5 :=
  roll_self _ _ (addC_hit C.biz hA s 4)

theorem eletronica_depois_da_carta (C : Cal) (hA : Adequate C.biz) (s : Nat) :
    presuncaoCarta C s < presuncaoEletronica C s none := by
  rw [presuncaoCarta_clausula_morta C hA, presuncaoEletronica_clausula_morta C hA]
  exact addC_strict C.biz s (by decide)

theorem eletronica_nunca_depois_do_quinto (C : Cal) (s : Nat) (a : Option Nat) :
    presuncaoEletronica C s a ≤ presuncaoEletronica C s none := by
  unfold presuncaoEletronica
  cases a with
  | none => exact Nat.le_refl _
  | some a => simp only; split <;> omega

/-! ## Art. 56 — opposition -/

/-- Grounds of opposition (art. 56 n.º 2). -/
structure Fundamentos where
  semLigacaoEfetiva : Bool
  penasPrisaoMeses : List Nat
  funcoesPublicasNaoTecnicasOuMilitarVoluntario : Bool
  terrorismo : Bool

/-- Source: DL 237-A/2006 [anexo] art. 56 n.º 2 b) (vigor 2022-04-15). A final sentence of at least three years. -/
def condenacaoTresAnos (ps : List Nat) : Bool := ps.any (fun p => decide (36 ≤ p))

/-- Source: DL 237-A/2006 [anexo] art. 56 n.ºs 2, 3 (vigor 2022-04-15). A ground of opposition exists; ground a)
does not apply to acquisition by marriage or união de facto lasting at least six years, or with common children of
Portuguese nationality. -/
def haFundamento (f : Fundamentos) (aquisicaoPorCasamentoOuUniao : Bool) (mesesUniao : Nat)
    (filhosComunsPortugueses : Bool) : Bool :=
  (f.semLigacaoEfetiva && !(aquisicaoPorCasamentoOuUniao && (decide (72 ≤ mesesUniao) || filhosComunsPortugueses)))
  || condenacaoTresAnos f.penasPrisaoMeses || f.funcoesPublicasNaoTecnicasOuMilitarVoluntario || f.terrorismo

/-- Source: DL 237-A/2006 [anexo] art. 56 n.º 1 (vigor 2022-04-15). The MP's action is in time on day `t`. -/
def oposicaoTempestiva (registo : Date) (diasSuspensos t : Nat) : Bool := decide (t ≤ fimOposicao registo diasSuspensos)

theorem oposicao_implica_suspensao (p : Nat) (h : condenacaoTresAnos [p] = true) : ultrapassaUmAno [p] = true := by
  simp [condenacaoTresAnos, ultrapassaUmAno] at *; omega

theorem suspensao_sem_fundamento_oposicao :
    (ultrapassaUmAno [13] = true ∧ condenacaoTresAnos [13] = false) ∧
    (ultrapassaUmAno [35] = true ∧ condenacaoTresAnos [35] = false) ∧
    (ultrapassaUmAno [24, 24] = true ∧ condenacaoTresAnos [24, 24] = false) := by decide

/-- Facts relevant to the presumption of ligação efetiva (art. 56 n.ºs 4–5). -/
structure Requerente where
  menorOuAcompanhadoRepresentado : Bool
  idadeEscolar : Bool
  frequenciaEscolarPT : Bool
  /-- years of legal residence immediately before the request -/
  anosResidenciaLegal : Nat
  naturalENacionalPLOP : Bool
  /-- years married or in união de facto with a português originário -/
  anosUniaoComOriginario : Nat
  conheceLingua : Bool
  outroFundamento : Bool

/-- Source: DL 237-A/2006 [anexo] art. 56 n.ºs 4, 5 (vigor 2022-04-15). The CRC presumes ligação efetiva: minors and
represented adults after 5 years of legal residence (plus school attendance if of school age); others under any of
n.º 5 a)–d) or another ground ("designadamente"). -/
def presumeLigacao (r : Requerente) : Bool :=
  if r.menorOuAcompanhadoRepresentado then
    decide (5 ≤ r.anosResidenciaLegal) && (!r.idadeEscolar || r.frequenciaEscolarPT)
  else
    (r.naturalENacionalPLOP && decide (5 ≤ r.anosUniaoComOriginario)) ||
    (r.conheceLingua && decide (5 ≤ r.anosUniaoComOriginario)) ||
    (decide (3 ≤ r.anosResidenciaLegal) && (r.frequenciaEscolarPT || r.conheceLingua)) ||
    decide (5 ≤ r.anosResidenciaLegal) || r.outroFundamento

theorem menor_nunca_melhor (r : Requerente) (h : r.menorOuAcompanhadoRepresentado = true)
    (hp : presumeLigacao r = true) :
    presumeLigacao { r with menorOuAcompanhadoRepresentado := false } = true := by
  simp [presumeLigacao, h] at hp ⊢
  omega

theorem menor_pior_tres_anos :
    let r : Requerente := ⟨true, true, true, 3, false, 0, false, false⟩
    presumeLigacao r = false ∧ presumeLigacao { r with menorOuAcompanhadoRepresentado := false } = true := by
  decide

theorem presumeLigacao_mono_residencia (r : Requerente) (k : Nat) (h : presumeLigacao r = true) :
    presumeLigacao { r with anosResidenciaLegal := r.anosResidenciaLegal + k } = true := by
  obtain ⟨m, e, f, a, p, u, l, o⟩ := r
  cases m <;> cases e <;> cases f <;> cases p <;> cases l <;> cases o <;>
    simp_all [presumeLigacao] <;> omega

/-! ## Art. 57 — declarations and participation -/

/-- Source: DL 237-A/2006 [anexo] art. 57 n.ºs 1, 2 (vigor 2022-04-15). Duty to pronounce on ligação efetiva (not in
the situations of art. 56 n.º 3) and on art. 56 n.º 2 b)–d), except for the persons of n.º 2. -/
def devePronunciar (aquisicaoVontade situacao56n3 excecaoN2 : Bool) : Bool × Bool :=
  (aquisicaoVontade && !situacao56n3 && !excecaoN2, aquisicaoVontade && !excecaoN2)

/-- Source: DL 237-A/2006 [anexo] art. 57 n.º 5 (vigor 2022-04-15). Dispensation of the foreign criminal records of
n.º 3 a): on request based on practical impossibility, absent indications of the ground they would prove. -/
def dispensaRegistoCriminal (requerimento impossibilidadePratica indiciosFundamento : Bool) : Bool :=
  requerimento && impossibilidadePratica && !indiciosFundamento

/-- Source: DL 237-A/2006 [anexo] art. 57 n.ºs 7, 8, 9 (vigor 2022-04-15). When facts may ground opposition the
requerente has 30 days to reply; no reply in time (or a reply that does not dispel the facts) leads to participation
to the MP, which then deduces opposition. -/
def participaMP (C : Cal) (factosSuscetiveis : Bool) (notificacao : Nat) (resposta : Option Nat)
    (respostaAfasta : Bool) : Bool :=
  factosSuscetiveis &&
    match resposta with
    | some d => !(decide (d ≤ cpaEnd C false notificacao 30) && respostaAfasta)
    | none => true

theorem falta_resposta_participa (C : Cal) (n : Nat) (a : Bool) : participaMP C true n none a = true := rfl

theorem resposta_tardia_participa (C : Cal) (n d : Nat) (a : Bool) (h : cpaEnd C false n 30 < d) :
    participaMP C true n (some d) a = true := by
  simp [participaMP, h]

/-! ## Art. 61 — contentious reaction -/

inductive Via61 | art61UmAno | cpta
  deriving DecidableEq, Repr

/-- Source: DL 237-A/2006 [anexo] art. 61 n.ºs 1, 2 (vigor 2022-04-15). Who may react, and under which regime: a
liminar refusal is challenged under the CPTA; other acts and omissions within one year (start given as input). -/
def legitimidade61 (interesseDiretoPessoal ministerioPublico : Bool) : Bool :=
  interesseDiretoPessoal || ministerioPublico

/-- Source: DL 237-A/2006 [anexo] art. 61 n.ºs 1, 2 (vigor 2022-04-15). Applicable regime of the challenge. -/
def regime61 (indeferimentoLiminar : Bool) : Via61 := if indeferimentoLiminar then .cpta else .art61UmAno

/-- Source: DL 237-A/2006 [anexo] art. 61 n.º 1 (vigor 2022-04-15). Admissible reaction (art. 61 regime) on `t`. -/
def reacaoAdmissivel61 (interesse mp : Bool) (inicio t : Date) : Bool :=
  legitimidade61 interesse mp && ateFimEmJuizo (addMonths inicio 12) t

/-- The year ends on 5 August 2025, in the judicial holidays: the last day is 1 September. -/
example : [⟨2025, 9, 1⟩, ⟨2025, 9, 2⟩].map (reacaoAdmissivel61 true false ⟨2024, 8, 5⟩) =
    [true, false] := by
  decide +kernel

/-! ## Art. 69 — change of nationality under the former law -/

inductive Estado69 | provisorio | definitivo | remetidoTribunal
  deriving DecidableEq, Repr

/-- Source: DL 237-A/2006 [anexo] art. 69 n.º 2 (vigor 2022-04-15). An ex officio loss registration is lavrado
provisionally. -/
def averbamentoProvisorio (perda oficioso : Bool) : Bool := perda && oficioso

/-- Source: DL 237-A/2006 [anexo] art. 69 n.ºs 3, 4 (vigor 2022-04-15). Start of the 30-day opposition period: the
notification, or, if it was impossible, the last diligence. -/
def inicioOposicao69 (notificacao : Option Nat) (ultimaDiligencia : Nat) : Nat :=
  notificacao.getD ultimaDiligencia

/-- Source: DL 237-A/2006 [anexo] art. 69 n.ºs 3, 4, 5, 6 (vigor 2022-04-15). State of the provisional registration on
day `t`: an opposition in time sends the file to the courts; with none, it becomes definitive when the period ends;
a conversion without notification followed by a cancellation request is also remitted. -/
def estado69 (C : Cal) (notificacao : Option Nat) (ultimaDiligencia : Nat) (oposicao : Option Nat)
    (cancelamentoRequerido : Bool) (t : Nat) : Estado69 :=
  let fim := cpaEnd C false (inicioOposicao69 notificacao ultimaDiligencia) 30
  match oposicao with
  | some d => if d ≤ fim ∧ d ≤ t then .remetidoTribunal
              else if fim < t then
                (if notificacao.isNone && cancelamentoRequerido then .remetidoTribunal else .definitivo)
              else .provisorio
  | none => if fim < t then
              (if notificacao.isNone && cancelamentoRequerido then .remetidoTribunal else .definitivo)
            else .provisorio

theorem conversao_sem_notificacao (C : Cal) (u t : Nat) (h : cpaEnd C false u 30 < t) :
    estado69 C none u none false t = .definitivo := by
  simp [estado69, inicioOposicao69, h]

/-! ## Art. 70 — removal / noting of the parents' foreign nationality -/

/-- Facts of a birth registered in Portugal (art. 70). -/
structure Caso70 where
  nascimento : Date
  nascidoEmPT : Bool
  filhoDeEstrangeiros : Bool
  assentoLavrado : Date
  /-- one parent born in Portugal and residing there at the birth (any title) -/
  progenitorNascidoEResidentePT : Bool
  /-- certidão of the parent's birth registration (n.º 2) -/
  certidaoNascimentoProgenitor : Bool
  documentoResidencia : Bool
  /-- facts justifying the impossibility of producing the residence document (n.º 3) -/
  impossibilidadeJustificada : Bool

/-- Source: DL 237-A/2006 [anexo] art. 70 n.ºs 1, 2, 3 (vigor 2022-04-15). Removal of the mention of the parents'
foreign nationality: born in Portugal after Lei 37/81 entered into force, registered by the entry into force of LO
2/2006, one parent born and residing in Portugal at the birth, proved by certidão plus residence document (or its
justified dispensation). -/
def podeRequererN1 (vigorLei37_81 vigorLO2_2006 : Date) (c : Caso70) : Bool :=
  c.nascidoEmPT && c.filhoDeEstrangeiros && decide (vigorLei37_81 < c.nascimento) &&
  decide (c.assentoLavrado ≤ vigorLO2_2006) && c.progenitorNascidoEResidentePT &&
  c.certidaoNascimentoProgenitor && (c.documentoResidencia || c.impossibilidadeJustificada)

/-- Source: DL 237-A/2006 [anexo] art. 70 n.º 6 (vigor 2022-04-15). Noting that the foreign parents were not serving
their State: born in Portugal after Lei 37/81, registered by the entry into force of LO 2/2020, one parent with legal
residence or residing (any title) for at least one year at the birth (reading A: the year qualifies both), proved by
a document under art. 10 n.ºs 3–4. -/
def podeRequererN6 (vigorLei37_81 vigorLO2_2020 : Date) (c : Caso70) (naoAoServicoDoEstado : Bool)
    (mesesResidenciaLegal mesesResidenciaFactual : Nat) (documentoArt10 : Bool) : Bool :=
  c.nascidoEmPT && c.filhoDeEstrangeiros && naoAoServicoDoEstado && decide (vigorLei37_81 < c.nascimento) &&
  decide (c.assentoLavrado ≤ vigorLO2_2020) &&
  (decide (12 ≤ mesesResidenciaLegal) || decide (12 ≤ mesesResidenciaFactual)) && documentoArt10

/-- Reading B of art. 70 n.º 6: any legal residence, or factual residence of at least one year. -/
def residenciaN6B (mesesResidenciaLegal mesesResidenciaFactual : Nat) : Bool :=
  decide (0 < mesesResidenciaLegal) || decide (12 ≤ mesesResidenciaFactual)

theorem leituras_residencia_divergem (v1 v2 : Date) (c : Caso70) (n d : Bool) :
    podeRequererN6 v1 v2 c n 3 3 d = false ∧ residenciaN6B 3 3 = true := by
  simp [podeRequererN6, residenciaN6B]

end Law.Acts.DL_237_A_2006.P014
