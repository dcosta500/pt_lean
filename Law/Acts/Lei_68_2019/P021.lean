import Law.Common
import Law.Prazos.Counting
import Law.Justica.Magistrados

/-!
# Lei 68/2019 (Estatuto do Ministério Público): arts. 186, 194, 196, 200, 211, 236, 237, 239, 248,
# 257, 262, 263, 265, 268, 273, 282, 284, 285

## Articles formalized (text read from `data/dre.sqlite3`, ctx `decreto`)
* art. 186: incapacity; the 30-day notice with its two options, the CSMP's promotion of the junta
  médica when no request was filed, the provisional suspension and its neutrality for pay.
* art. 194: the four causes of suspension of functions and the day it starts; n.º 2 dolous crimes
  outside a) depend on a CSMP deliberation.
* art. 196: which periods count for seniority (alíneas a)–h)), with their conditions.
* art. 200: reclamation against the seniority list (15 / 15 / 30 days).
* art. 211: suspension of the prescription (cumulative conditions, cap of six months, resumption).
* arts. 236, 237, 239: transferência (applicability, three-year bar on return, loss of 60 days of
  seniority reducible by the CSMP), suspensão de exercício (applicability, deduction of prison time).
* art. 248: confidentiality, access of the arguido and its exceptions, 5-day decision on copies.
* art. 257: up to 20 witnesses, the first five can never be refused, 10-day impugnação.
* art. 262: start of the sanction's effects (day after notification, or 15 days after the edital).
* art. 263: insuprível nullities and the sanation of the others.
* arts. 265, 268, 273: averiguação (30 days, three proposals), sindicância (48 hours), revisão
  (30 days).
* art. 282: deadline for the social-security regulation (six months from 2020-01-01, art. 287).
* art. 284: remuneration ceiling (90 % of the President's salary + representation allowance).
* art. 285: transitional rules (three-year window for non-magistrate substitutes, no reduction of
  pay, reformulation of the seniority list, exemption from 190.º n.º 4).

## Modelling choices and readings
* Short periods are day numbers (ℕ); the counting rule (CPA, art. 212.º) is not applied, as in
  `Law.Justica.Magistrados`. A period "no prazo de n dias" starting on day `s` ends on `s + n`.
  48 hours (268.º n.º 4) are kept in hours.
* Judgments ("grave transtorno", "manifestamente dilatórias", "casos excecionais", "pode obstar à
  descoberta da verdade", "incapacidade especialmente a justifique") are Boolean inputs.
* The sanction scale and the severity frames (234.º–238.º) are imported from
  `Law.Justica.Magistrados.EMP`; 236.º n.º 1 and 237.º n.º 1 are checked against them.
* Art. 237 n.º 2: "O tempo de prisão cumprido é descontado na sanção" is a truncated subtraction on
  days of suspension.
* Art. 285 n.º 3 is read as concatenation: the reformulated list is the procuradores da República
  followed by the former procuradores-adjuntos, each block in its previous order.

## Findings
* `art211_literal_inoperative`, `art211_caducidade_reading_effective` (depends on the reading):
  art. 211.º n.º 1 suspends «O prazo de prescrição» with the opening of a sindicância, an inquiry
  or a common disciplinary procedure, and n.º 3 lets it run again when the cause ceases. It does
  not say which period that is. First reading: the 18 months of art. 210.º n.º 1, the only period
  of the procedure that the Estatuto calls prescription («O procedimento disciplinar prescreve
  decorridos 18 meses»). Art. 211.º n.º 2 b) requires the disciplinary procedure to be opened after
  the «receção daqueles processos, para decisão», so the suspension window (from the opening of the
  sindicância or inquiry to its end, at most six months) closes before the art. 210.º clock starts,
  and it suspends nothing. Second reading: the one-year period of art. 209.º n.º 1, which that
  article calls *caducidade*. Then the article has effect: it extends that period by min(duration,
  6 months), and the defect disappears. Art. 211.º n.º 2 c) supports this reading («não se encontre
  já caducado o direito de instaurar procedimento disciplinar»), and so does the subsidiary law
  (art. 212.º): Lei 35/2014, anexo, art. 178.º n.º 3 suspends «os prazos prescricionais referidos
  nos números anteriores», which are those of the infraction and of the right to open the
  procedure. No provision was found that chooses between the two. Both theorems take the "causa da
  suspensão" (n.º 3) as the pendency of the sindicância, inquiry or other procedure, ending no
  later than the reception of its processes for decision. When an inquiry is converted, art. 270.º
  n.º 2 agrees with that order: the notification of the deliberation «fixa o início do procedimento
  disciplinar».

## Notes (not findings)
* Art. 196 b) counts preventive disciplinary suspension only if the process ends in arquivamento or
  absolvição, while c) counts the 186.º n.º 6 suspension unconditionally and h) counts the 194.º
  n.º 1 d) suspension only if the deliberation is not confirmed (`antiguidade_conditions`).
* Art. 186 n.º 4 "No mesmo prazo" has no clear antecedent (n.º 3 sets no period of its own); the
  questions to the junta are modelled as allowed without a deadline.
* `Law.Justica.Magistrados` (`total_window_36`, on the identical EMJ 83.º-D) adds the six months to
  the 18-month prescription, i.e. it takes the first reading of the finding above.
* Art. 284: the 102/88 limit and the President's pay are parameters (not in this batch).

## Left out
Qualitative content of arts. 248 n.º 1 (archiving), 268 n.ºs 1–3 (contents of the announcement),
273 n.º 2 (new instructor), 282 (content of the regulation), the "prazo indicado" of 268.º n.º 2
(not fixed in the text).
-/

namespace Law.Acts.Lei_68_2019.P021

open Law.Justica.Magistrados

/-! ## Art. 186 — incapacity -/

/-- What the magistrate did within the 30-day notice of 186.º n.º 2. -/
inductive Resposta | requerAposentacao | observacoes | nada
  deriving DecidableEq, Repr

/-- Source: Lei 68/2019 [decreto] art. 186 n.º 1 (vigor 1900-01-01). Retirement for incapacity:
debility of faculties relevant to the function, and the function cannot be kept "sem grave
transtorno da justiça ou dos respetivos serviços" (judgment inputs). -/
def incapaz (debilidadeRelevante graveTranstorno : Bool) : Bool :=
  debilidadeRelevante && graveTranstorno

/-- Source: Lei 68/2019 [decreto] art. 186 n.º 2 (vigor 1900-01-01). Notice period: 30 days from
the notification. -/
def prazoNotificacao : Nat := 30

/-- Source: Lei 68/2019 [decreto] art. 186 n.ºs 2–3 (vigor 1900-01-01). The CSMP must promote the
medical examination / junta médica once the 30 days have run (`dia > notif + 30`) without a request
for retirement; observations alone do not stop it. -/
def promoveJunta (notif dia : Nat) (r : Resposta) : Bool :=
  notif + prazoNotificacao < dia && r != .requerAposentacao

/-- Source: Lei 68/2019 [decreto] art. 186 n.ºs 6–7 (vigor 1900-01-01). Provisional suspension:
only in the case of n.º 1 and when the incapacity "especialmente a justifique"; no effect on pay. -/
def suspensaoProvisoriaAdmissivel (caso186n1 justifica : Bool) : Bool := caso186n1 && justifica
def suspensaoProvisoriaRemuneracao (remuneracao : Nat) : Nat := remuneracao

theorem observacoes_nao_impedem (notif dia : Nat) (h : notif + 30 < dia) :
    promoveJunta notif dia .observacoes = true ∧ promoveJunta notif dia .requerAposentacao = false := by
  simp [promoveJunta, prazoNotificacao, h]

/-! ## Art. 194 — suspension of functions -/

/-- The causes of 194.º n.º 1. -/
inductive Causa194
  | pronunciaCrime (doloso noExercicio : Bool) (penaMaxMeses : Nat)  -- a)
  | suspPreventivaOuPena                                             -- b)
  | incapacidade186                                                  -- c)
  | inquerito143                                                     -- d)
  deriving DecidableEq, Repr

/-- Outcome of 194.º: automatic suspension, suspension only if the CSMP so deliberates, none. -/
inductive Efeito194 | automatica | dependeCSMP | nenhuma
  deriving DecidableEq, Repr

/-- Source: Lei 68/2019 [decreto] art. 194 n.ºs 1–2 (vigor 1900-01-01). a) automatic for a dolous
crime "praticado no exercício de funções ou punível com pena de prisão superior a três anos"
(> 36 months); n.º 2: other dolous crimes depend on a CSMP deliberation; non-dolous: none. b)–d)
apply on the day of notification. -/
def efeito194 : Causa194 → Efeito194
  | .pronunciaCrime doloso exercicio pena =>
      if doloso && (exercicio || 36 < pena) then .automatica
      else if doloso then .dependeCSMP else .nenhuma
  | _ => .automatica

/-- Source: Lei 68/2019 [decreto] art. 194 n.º 1 (vigor 1900-01-01). The suspension starts "no dia
em que" the magistrate is notified (for a) when the CSMP deliberates under n.º 2, on its
deliberation's notification). -/
def inicioSuspensao (diaNotificacao : Nat) : Nat := diaNotificacao

/-- A prison frame of exactly three years outside functions is not automatic (needs the CSMP). -/
theorem tres_anos_exatos_nao_automatica :
    efeito194 (.pronunciaCrime true false 36) = .dependeCSMP ∧
    efeito194 (.pronunciaCrime true false 37) = .automatica := by decide

theorem nao_doloso_nunca (e : Bool) (p : Nat) : efeito194 (.pronunciaCrime false e p) = .nenhuma := by
  simp [efeito194]

/-! ## Art. 196 — time that counts for seniority -/

/-- The kinds of period listed in 196.º, with the facts their conditions turn on. -/
inductive Periodo
  | cargoPolitico                                     -- a) PR, Representante, Governo
  | suspPreventivaOuPronuncia (arquivOuAbsolvicao : Bool)  -- b)
  | suspensao186                                      -- c)
  | prisaoPreventiva (arquivOuAbsolvicao : Bool)      -- d)
  | faltasDoenca (diasNoAno : Nat)                    -- e)
  | ausencia120 (dentroLimites : Bool)                -- f)
  | licenca124bc                                      -- g) licenças b) e c) do 124.º
  | suspensao194d (confirmada : Bool)                 -- h)
  deriving DecidableEq, Repr

/-- Source: Lei 68/2019 [decreto] art. 196 a)–h) (vigor 1900-01-01). Days of a period that count
for seniority. e): sick absences count up to 180 days in each year (the excess does not count;
"sem prejuízo do disposto em legislação especial" is not modelled); f): absences within the terms
and limits of art. 120.º (input). -/
def contaDias : Periodo → Nat → Nat
  | .cargoPolitico, d => d
  | .suspPreventivaOuPronuncia ok, d => if ok then d else 0
  | .suspensao186, d => d
  | .prisaoPreventiva ok, d => if ok then d else 0
  | .faltasDoenca dAno, d => min d (180 - min dAno 180)
  | .ausencia120 ok, d => if ok then d else 0
  | .licenca124bc, d => d
  | .suspensao194d conf, d => if conf then 0 else d

theorem antiguidade_conditions (d : Nat) :
    contaDias .suspensao186 d = d ∧
    contaDias (.suspPreventivaOuPronuncia false) d = 0 ∧
    contaDias (.suspensao194d true) d = 0 ∧ contaDias (.suspensao194d false) d = d := by
  simp [contaDias]

/-- Sick absences never contribute more than 180 days in a year. -/
theorem doenca_cap (d : Nat) : contaDias (.faltasDoenca 0) d ≤ 180 := by
  simp [contaDias]; omega

/-- The 186.º n.º 6 suspension is neutral both for pay (186.º n.º 7) and for seniority (196.º c)). -/
theorem suspensao186_neutra (rem d : Nat) :
    suspensaoProvisoriaRemuneracao rem = rem ∧ contaDias .suspensao186 d = d := ⟨rfl, rfl⟩

/-! ## Art. 200 — reclamation against the seniority list -/

/-- Source: Lei 68/2019 [decreto] art. 200 n.ºs 1–3 (vigor 1900-01-01). Reclamation within 15 days of
publication; affected magistrates answer within 15 days of their (electronic) notification; the
CSMP decides within 30 days of the answers or of the expiry of their period. -/
def reclamacaoTempestiva (publicacao dia : Nat) : Bool := dia ≤ publicacao + 15
def fimPronuncia (notificacao : Nat) : Nat := notificacao + 15
/-- `ultimaPronuncia = some t` when all answers were in by `t`; otherwise the period runs out. -/
def prazoDeliberacao (notificacao : Nat) (ultimaPronuncia : Option Nat) : Nat :=
  (match ultimaPronuncia with
   | some t => min t (fimPronuncia notificacao)
   | none => fimPronuncia notificacao) + 30

theorem deliberacao_max (n : Nat) (u : Option Nat) : prazoDeliberacao n u ≤ n + 45 := by
  cases u <;> simp [prazoDeliberacao, fimPronuncia] <;> omega

/-! ## Art. 211 — suspension of the prescription -/

/-- Source: Lei 68/2019 [decreto] art. 211 n.º 2 a)–c) (vigor 1900-01-01). Cumulative conditions:
the sindicância / inquiry / other procedure opened within 60 days of the suspicion; the subsequent
procedimento disciplinar within 60 days of the reception of those processes; the right to open the
procedure not yet extinct (caducidade) at either opening. -/
def suspensaoOpera (suspeita instProc rececao instPD : Nat)
    (caducadoEmProc caducadoEmPD : Bool) : Bool :=
  suspeita ≤ instProc && instProc ≤ suspeita + 60 &&
  rececao ≤ instPD && instPD ≤ rececao + 60 &&
  !caducadoEmProc && !caducadoEmPD

/-- Source: Lei 68/2019 [decreto] art. 211 n.ºs 1, 3 (vigor 1900-01-01). Suspension window
`[ini, fim)` in days: from the opening of the other process until the cause ceases, capped at six
months (`cap` days: the length in days of six months is left as a parameter, 180 used below). -/
def janela (instProc fimCausa cap : Nat) : Nat × Nat := (instProc, min fimCausa (instProc + cap))

/-- Days of an interval `[a, b)` that fall in `[c, e)`. -/
def overlap (a b c e : Nat) : Nat := min b e - max a c

/-- Elapsed prescription time of a clock started at `start`, at day `t`, discounting the window. -/
def decorrido (start t : Nat) (w : Nat × Nat) : Nat := (t - start) - overlap start t w.1 w.2

/-- Finding, in the reading where the period is that of art. 210.º n.º 1. Its clock starts with the
instauração of the procedimento disciplinar, which 211.º n.º 2 b) places after the reception of the
other processes, i.e. after the cause of suspension has ceased: the suspension never removes a
single day. -/
theorem art211_literal_inoperative (instProc fimCausa rececao instPD t cap : Nat)
    (hcausa : fimCausa ≤ rececao) (hpd : rececao ≤ instPD) :
    decorrido instPD t (janela instProc fimCausa cap) = t - instPD := by
  simp [decorrido, janela, overlap]; omega

/-- The other reading: the period suspended is the one-year caducidade running from the
infraction (`infr ≤ instProc`); then a sindicância lasting `k ≤ 180` days removes exactly `k` days
from the elapsed time once it has ended. -/
theorem art211_caducidade_reading_effective (infr instProc k t : Nat)
    (h1 : infr ≤ instProc) (hk : k ≤ 180) (ht : instProc + k ≤ t) :
    decorrido infr t (janela instProc (instProc + k) 180) = (t - infr) - k := by
  simp [decorrido, janela, overlap]; omega

/-- Under either reading the suspension removes at most the six-month cap. -/
theorem art211_cap (start t instProc fimCausa cap : Nat) :
    (t - start) - cap ≤ decorrido start t (janela instProc fimCausa cap) := by
  simp [decorrido, janela, overlap]; omega

/-! ## Arts. 236, 237, 239 — transferência and suspensão de exercício -/

/-- Source: Lei 68/2019 [decreto] art. 236 n.º 1 (vigor 1900-01-01). Grave or muito grave infraction
affecting the prestige required and the magistrate's continued presence in that milieu (input). -/
def transferenciaAplicavel (g : Gravidade) (afetaPrestigioMeio : Bool) : Bool :=
  (g == .grave || g == .muitoGrave) && afetaPrestigioMeio

/-- Source: Lei 68/2019 [decreto] art. 236 n.º 2 (vigor 1900-01-01). No return to the former comarca /
TAF / tribunal de competência territorial alargada in the three years after the sanction
(`Law.Prazos.addMonths`, 36 months). -/
def regressoPermitido (aplicacao dia : Date) : Bool :=
  decide (Law.Prazos.addMonths aplicacao 36 ≤ dia)

/-- Source: Lei 68/2019 [decreto] art. 237 n.º 1 (vigor 1900-01-01). Grave or muito grave infraction
revealing lack of interest and manifest discredit (input), or a prison sentence. -/
def suspensaoAplicavel (g : Gravidade) (desinteresse condenadoPrisao : Bool) : Bool :=
  ((g == .grave || g == .muitoGrave) && desinteresse) || condenadoPrisao

/-- Source: Lei 68/2019 [decreto] art. 237 n.º 2 (vigor 1900-01-01). Prison time served is deducted
from the suspension (days). -/
def suspensaoACumprir (diasSancao diasPrisao : Nat) : Nat := diasSancao - diasPrisao

/-- Source: Lei 68/2019 [decreto] art. 239 n.ºs 1–2 (vigor 1900-01-01). Transferência costs 60 days
of seniority; in exceptional, reasoned cases the CSMP may reduce or eliminate it (`reducao`). -/
def perdaAntiguidade (excecional : Bool) (reducao : Nat) : Nat :=
  if excecional then 60 - reducao else 60

/-- 236.º n.º 1 / 237.º n.º 1 agree with the severity frames of 235.º–238.º. -/
theorem frames_consistent (g : Gravidade) (b : Bool) :
    (transferenciaAplicavel g b = true → EMP.aplicavel g .transferencia = true) ∧
    (suspensaoAplicavel g b false = true → EMP.aplicavel g .suspensao = true) := by
  cases g <;> cases b <;> decide

/-- A prison conviction makes suspension applicable even for a leve infraction, outside the frame
of art. 234.º (a note: 237.º n.º 1 last limb is a separate ground). -/
theorem prisao_fora_do_quadro : suspensaoAplicavel .leve false true = true ∧
    EMP.aplicavel .leve .suspensao = false := by decide

theorem perda_le_60 (e : Bool) (r : Nat) : perdaAntiguidade e r ≤ 60 := by
  unfold perdaAntiguidade; split <;> omega

/-- If the prison served reaches the maximum suspension of 231.º n.º 2, nothing remains. -/
theorem prisao_absorve (s p : Nat) (hs : s ≤ EMP.suspMax) (hp : EMP.suspMax ≤ p) :
    suspensaoACumprir s p = 0 := by
  simp [suspensaoACumprir, EMP.suspMax] at *; omega

/-! ## Art. 248 — confidentiality and access -/

/-- Source: Lei 68/2019 [decreto] art. 248 n.ºs 2, 4 (vigor 1900-01-01). Access of the arguido /
defender: always, unless the instructor's reasoned order says access may obstruct the truth; from
the notification of 256.º (accusation) on, always, whatever was ordered before. -/
def acesso (despachoRecusa aposNotificacao256 : Bool) : Bool :=
  aposNotificacao256 || !despachoRecusa

/-- Source: Lei 68/2019 [decreto] art. 248 n.º 3 (vigor 1900-01-01). Request for copies decided by
the instructor within five days at most. -/
def prazoCertidoes (requerimento : Nat) : Nat := requerimento + 5

theorem acesso_apos_acusacao (d : Bool) : acesso d true = true := by cases d <;> rfl

/-! ## Art. 257 — defence -/

/-- Source: Lei 68/2019 [decreto] art. 257 n.ºs 1–2 (vigor 1900-01-01). Witnesses: at most 20
indicated; the instructor may refuse (manifestly dilatory etc.) but must always hear the first five.
`recusadas` is the number the instructor would refuse among those beyond the fifth. -/
def maxTestemunhas : Nat := 20
def ouvidas (indicadas recusadas : Nat) : Nat :=
  let n := min indicadas maxTestemunhas
  min n 5 + ((n - 5) - recusadas)

/-- Source: Lei 68/2019 [decreto] art. 257 n.º 3 (vigor 1900-01-01). Impugnação to the disciplinary
section within 10 days. -/
def impugnacaoTempestiva (despacho dia : Nat) : Bool := dia ≤ despacho + 10

theorem ouvidas_bounds (i r : Nat) : min i 5 ≤ ouvidas i r ∧ ouvidas i r ≤ min i 20 := by
  simp [ouvidas, maxTestemunhas]; omega

/-! ## Art. 262 — start of the sanction's effects -/

/-- Source: Lei 68/2019 [decreto] art. 262 (vigor 1900-01-01). No publication needed; effects from
the day after the notification (art. 260.º), or 15 days after the edital if the whereabouts are
unknown. -/
def inicioEfeitos (paradeiroDesconhecido : Bool) (diaAto : Nat) : Nat :=
  if paradeiroDesconhecido then diaAto + 15 else diaAto + 1

theorem edital_mais_tarde (d : Nat) : inicioEfeitos false d + 14 = inicioEfeitos true d := by
  simp [inicioEfeitos]

/-! ## Art. 263 — nullities -/

/-- Source: Lei 68/2019 [decreto] art. 263 n.ºs 1–2 (vigor 1900-01-01). Insuprível: lack of hearing
with possibility of defence, or omission of steps essential to the truth that could still usefully
be taken or were obligatory (judgment input). Any other vice is cured unless raised in the defence
or, when it arises later, within five days of knowledge. `arguidoNaDefesa`: raised in the defence;
`arguidoEm`: day it was raised after the defence (if at all). -/
def insupravel (faltaAudiencia omissaoEssencial : Bool) : Bool := faltaAudiencia || omissaoEssencial
def sanada (faltaAudiencia omissaoEssencial posteriorDefesa arguidoNaDefesa : Bool)
    (conhecimento : Nat) (arguidoEm : Option Nat) : Bool :=
  if insupravel faltaAudiencia omissaoEssencial then false
  else if posteriorDefesa then
    (match arguidoEm with | some t => conhecimento + 5 < t | none => true)
  else !arguidoNaDefesa

theorem audiencia_insupravel (o p d : Bool) (k : Nat) (a : Option Nat) :
    sanada true o p d k a = false := by simp [sanada, insupravel]

/-! ## Arts. 265, 268, 273 — averiguação, sindicância, revisão -/

inductive PropostaAveriguacao | arquivamento | procedimentoDisciplinar | advertenciaSemRegisto
  deriving DecidableEq, Repr

/-- Source: Lei 68/2019 [decreto] art. 265 (vigor 1900-01-01). The instructor gathers the evidence
within 30 days and proposes one of three outcomes (the third under 246.º n.º 4). -/
def prazoAveriguacao (nomeacao : Nat) : Nat := nomeacao + 30

/-- Source: Lei 68/2019 [decreto] art. 268 n.ºs 3–4 (vigor 1900-01-01). A written complaint must
identify the complainant; within 48 hours of receiving it the sindicante sets the date for hearing.
Hours. -/
def queixaAdmissivel (identificacaoCompleta : Bool) : Bool := identificacaoCompleta
def prazoDesignacaoHoras (rececaoHora : Nat) : Nat := rececaoHora + 48

/-- Source: Lei 68/2019 [decreto] art. 273 n.ºs 1–2 (vigor 1900-01-01). The CSMP decides on the
requirements of the revision within 30 days of receiving the request; if granted, a new instructor
and the defence phase follow. -/
def prazoDecisaoRevisao (rececao : Nat) : Nat := rececao + 30

/-! ## Art. 282 — regulation deadline -/

/-- Source: Lei 68/2019 [decreto] art. 287 (vigor 1900-01-01). Entry into force on 1 January 2020. -/
def entradaEmVigor : Date := ⟨2020, 1, 1⟩

/-- Source: Lei 68/2019 [decreto] art. 282 (vigor 1900-01-01). Regulation of the social-security
regime within six months of entry into force (CC 279 c) via `addMonths`). -/
def prazoRegulamentacao : Date := Law.Prazos.addMonths entradaEmVigor 6

theorem prazoRegulamentacao_eq : prazoRegulamentacao = ⟨2020, 7, 1⟩ := by decide

/-! ## Art. 284 — remuneration ceiling -/

/-- Source: Lei 68/2019 [decreto] art. 284 (vigor 1900-01-01). Gross pay may exceed the limit of
art. 3.º of Lei 102/88 (parameter `limite102`) provided it does not exceed 90 % of the President's
salary plus representation allowance (cents, parameters). -/
def tetoEMP (vencimentoPR representacaoPR : Nat) : Nat := (vencimentoPR + representacaoPR) * 90 / 100
def remuneracaoAdmitida (_limite102 vencimentoPR representacaoPR remuneracao : Nat) : Bool :=
  remuneracao ≤ tetoEMP vencimentoPR representacaoPR

theorem teto_mono (v r v' r' : Nat) (h1 : v ≤ v') (h2 : r ≤ r') :
    tetoEMP v r ≤ tetoEMP v' r' := by
  unfold tetoEMP; exact Nat.div_le_div_right (Nat.mul_le_mul_right _ (Nat.add_le_add h1 h2))

/-! ## Art. 285 — transitional rules -/

/-- Source: Lei 68/2019 [decreto] art. 285 n.º 1 (vigor 1900-01-01). Non-magistrate substitutes
appointed under art. 65.º n.º 3 of Lei 47/86 may continue (and be paid) for at most three years
from the entry into force of the Estatuto (art. 287: 2020-01-01). -/
def fimSubstitutos : Date := Law.Prazos.addMonths entradaEmVigor 36
def substitutoPodeContinuar (nomeadoAoAbrigo47_86 : Bool) (dia : Date) : Bool :=
  nomeadoAoAbrigo47_86 && decide (dia < fimSubstitutos)

theorem fimSubstitutos_eq : fimSubstitutos = ⟨2023, 1, 1⟩ := by decide

/-- Source: Lei 68/2019 [decreto] art. 285 n.º 2 (vigor 1900-01-01). No reduction of any
magistrate's remuneration status: the new pay is at least the old. -/
def remuneracaoTransitoria (antiga nova : Nat) : Nat := max antiga nova

/-- Source: Lei 68/2019 [decreto] art. 285 n.º 3 (vigor 1900-01-01). The seniority list of 199.º is
reformulated with the first procurador-adjunto immediately after the last procurador da República. -/
def listaReformulada {α : Type} (procuradoresRepublica procuradoresAdjuntos : List α) : List α :=
  procuradoresRepublica ++ procuradoresAdjuntos

/-- Source: Lei 68/2019 [decreto] art. 285 n.º 4 (vigor 1900-01-01). Art. 190.º n.º 4 does not apply
to magistrates already jubilados at the entry into force, or meeting the requirements on that date. -/
def aplica190n4 (jubiladoAntes requisitosNaData : Bool) : Bool := !(jubiladoAntes || requisitosNaData)

theorem sem_diminuicao (a n : Nat) : a ≤ remuneracaoTransitoria a n ∧ n ≤ remuneracaoTransitoria a n :=
  ⟨Nat.le_max_left _ _, Nat.le_max_right _ _⟩

theorem lista_adjacente {α : Type} (pr pa : List α) (u f : α) (hu : pr.getLast? = some u)
    (hf : pa.head? = some f) : ∃ i, (listaReformulada pr pa)[i]? = some u ∧
      (listaReformulada pr pa)[i+1]? = some f := by
  refine ⟨pr.length - 1, ?_, ?_⟩
  · have hne : pr ≠ [] := by intro h; simp [h] at hu
    have hl : 0 < pr.length := List.length_pos_iff.mpr hne
    rw [listaReformulada, List.getElem?_append_left (by omega)]
    rw [List.getLast?_eq_getElem?] at hu; exact hu
  · have hne : pr ≠ [] := by intro h; simp [h] at hu
    have hl : 0 < pr.length := List.length_pos_iff.mpr hne
    rw [listaReformulada, List.getElem?_append_right (by omega)]
    have : pr.length - 1 + 1 - pr.length = 0 := by omega
    rw [this]; cases pa with
    | nil => simp at hf
    | cons x xs => simpa using hf

end Law.Acts.Lei_68_2019.P021
