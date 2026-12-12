import Law.Common
import Law.Prazos.Counting
import Law.Fiscal.RGIT

/-!
# RGIT (Lei 15/2001, annex), arts. 116 and 119–129: tax contra-ordenações, conduct by conduct

`Law.Fiscal.RGIT.coimaTable` already lists the amounts of these articles. This file encodes the rules
around them: which conduct falls under which number, the exclusions, the presumptions and the terms.

## Articles formalized
116, 119, 119-A, 119-B, 120, 121, 122, 123, 124, 125, 125-A, 125-B, 126, 127, 128, 129.

## Modelling choices and readings
* Each article is a function from the facts to `Option Moldura`: `none` = not punishable **under that
  article** (another article may still apply), `some m` = the frame written there, in cents.
* Frames are those "cominadas em abstracto no tipo legal". `efetiva` then applies arts. 24 n.º 2 and 26
  (half the maximum for negligence, double for legal persons, 50 € floor, ceilings).
* Days are day numbers (`Date.toDays`). `emFalta`: an act with a term is in default when it was done
  after the last day, or was not done and that day is over.
* Art. 116 n.º 3: the exemption of CIRS art. 58.º concerns "a declaração de rendimentos", so it is read as
  removing the infringement for that return only. The result of art. 58.º is an input.
* Art. 119 n.º 3 is read as a closed definition: a return or communication that is not in its list is not
  covered by n.º 1 (`Suporte.abrangido`).
* Art. 119 n.ºs 4 and 7 do not repeat the proviso "que não constituam fraude fiscal"; they are encoded as
  written. When the fact is also a crime, art. 2 n.º 3 gives precedence to the crime.
* Art. 119 n.º 6: the presumption of slight fault is treated as rebuttable.
* Art. 119-B n.º 5: "antes de decorridos 90 dias a contar do termo do prazo" = up to the 90th day after it.
* Arts. 120 n.º 2 and 121 n.º 2: the term is counted by CC art. 279.º (LGT art. 57.º n.º 3); one that ends
  in August may be met until 31 August (LGT art. 57.º-A n.º 1). Failure leads to the coima of art. 113.º;
  its amounts are given, its own requirement of intent is not applied here.
* Art. 124 n.º 1: "quando obrigatória" is an input; `obrigado19` gives LGT art. 19.º n.ºs 6, 8 and 15.
* "Nos casos em que a lei o exija", "documento fiscalmente relevante", the purpose of a program and
  similar matters are `Bool` inputs.

## Findings
* `cessada_obrigada_sem_coima`: LGT art. 19.º n.º 6 obliges legal persons that cease activity to appoint a
  representative, and n.º 15 keeps that duty even with electronic notifications, but art. 124.º n.º 1 only
  punishes the failure for non-residents and for residents absent for more than six months. A resident
  company that ceased activity breaches the duty without any coima under art. 124.º.
* `numerario_no_limite_exato`: LGT art. 63.º-E n.º 1 forbids cash for amounts "iguais ou superiores" to
  3 000 € (10 000 € in n.º 3), but art. 129.º n.º 3 punishes transactions that "excedam os limites". Read
  literally, exactly 3 000 € (10 000 €) is forbidden and not punished by n.º 3. If "o limite" is read as the
  highest lawful amount there is no gap. For taxpayers bound to use a bank account, n.º 2 covers the
  payment with the same frame (`numerario_com_conta_obrigatoria`).

## Observations (not claimed as errors)
* `omitir_custa_mais_que_nao_entregar`: for every person and degree of fault, an omission in a return has a
  higher maximum coima than not filing the return; without tax due the maximum is still higher.
* `automatica_sem_imposto_minimo_maior`: the reduction to a quarter does not reach the automatic IRS return
  of n.º 5, whose minimum is then above that of an ordinary return.
* `presuncao_so_atua_sem_prova`: exact effect of the presumption of art. 119 n.º 6.
* `fatura_nao_conservada_duas_molduras`: not keeping an invoice fits art. 122 n.º 2 and art. 123 n.º 2,
  with different maxima; art. 123 is the more specific rule.
* `titulos_com_intervencao_sem_prova`: securities bought through a notary or bank fall outside art. 125-A,
  but the holder who cannot prove it falls under art. 125-B.

## Left out
* Gravity (art. 23), except the express rule of art. 121 n.º 3; reductions and waivers (arts. 29–32), in
  `Law.Coimas.Frames` and `Law.Fiscal.RGIT`. Whether art. 116 n.º 4 escapes the ceilings of art. 26: see
  `Law.Fiscal.RGIT`.
* Arts. 11, 17, 18, 28, 37, 39, 43 and 53 of the batch: 2001 reprint of the CPPT (triage file).
-/

namespace Law.Acts.Lei_15_2001.P003
open Law Law.Date Law.Prazos
open Law.Fiscal.RGIT (Person Culpa cap26 dbl floor26)

/-! ## Common pieces -/

/-- Frame of a coima as written in the article, in cents. -/
structure Moldura where
  min : Nat
  max : Nat
  deriving DecidableEq, Repr

/-- A frame given in whole euros. -/
def euros (a b : Nat) : Moldura := ⟨100 * a, 100 * b⟩

/-- A frame with both limits "reduzidos a um quarto". Every frame it is used on divides exactly. -/
def Moldura.quarto (m : Moldura) : Moldura := ⟨m.min / 4, m.max / 4⟩

/-- `some m` when the infringement exists. -/
def pune (infracao : Bool) (m : Moldura) : Option Moldura := if infracao then some m else none

/-- Frame after arts. 24 n.º 2 and 26 of the RGIT: for negligence at most half the maximum; both limits
doubled for legal persons; never under 50 €; maximum within the ceilings. -/
def efetiva (p : Person) (c : Culpa) (m : Moldura) : Moldura :=
  let mx := match c with | .dolo => m.max | .neg => m.max / 2
  ⟨Nat.max (dbl p * m.min) floor26, Nat.min (dbl p * mx) (cap26 p c)⟩

/-- An act due by the end of day `prazo`, done on day `feito` (if at all), is in default seen from
day `hoje`: missing after the term, or done late. -/
def emFalta (prazo : Nat) (feito : Option Nat) (hoje : Nat) : Bool :=
  match feito with
  | none => decide (prazo < hoje)
  | some d => decide (prazo < d)

/-- Documents kept only until day `ate` (`none` = still kept) when the law requires keeping them until
day `fim`. -/
def naoConservado (fim : Nat) (ate : Option Nat) : Bool :=
  match ate with
  | none => false
  | some d => decide (d < fim)

/-- The coima of art. 113.º n.º 1, to which arts. 120 n.º 2 and 121 n.º 2 refer: 375 € to 75 000 €. -/
def coima113 : Moldura := euros 375 75000

/-! ## Art. 116 — missing or late returns -/

inductive Declaracao116
  /-- annual income return, required to determine the taxable matter (n.º 1) -/
  | rendimentos
  /-- any other return required so that the tax authority determines, assesses or proves the taxable
  matter (n.º 1) -/
  | outraMateriaColetavel
  /-- periodic return for statistical or similar purposes (n.º 2) -/
  | estatistica
  /-- return of LGT art. 63.º-A n.ºs 2, 4, 5, 6 and 7 (n.º 4) -/
  | lgt63A
  /-- any other -/
  | outra
  deriving DecidableEq, Repr

/-- Source: Lei 15/2001 [anexo] art. 116 n.ºs 1 a 4 (vigor 2019-10-01). Missing or late return: 150 € to
3 750 €; statistical returns are treated alike; no coima when the taxpayer was exempt from the income
return under CIRS art. 58.º; 3 000 € to 165 000 € for the returns of LGT art. 63.º-A. -/
def coima116 (decl : Declaracao116) (dispensado58 : Bool) (prazo : Nat) (entrega : Option Nat)
    (hoje : Nat) : Option Moldura :=
  if !emFalta prazo entrega hoje then none
  else match decl with
    | .rendimentos => pune (!dispensado58) (euros 150 3750)
    | .outraMateriaColetavel | .estatistica => some (euros 150 3750)
    | .lgt63A => some (euros 3000 165000)
    | .outra => none

/-! ## Art. 119 — omissions and inaccuracies -/

/-- Where the omission or inaccuracy is (n.ºs 1 and 3). -/
inductive Suporte
  /-- return of art. 116 n.º 1 -/
  | declaracao116n1
  /-- return of art. 117 n.º 2 (start, change, end of activity; end of benefits; asset registers) -/
  | declaracao117n2
  /-- communication of art. 117 n.º 9 (invoice and stock communications of DL 198/2012) -/
  | comunicacao117n9
  /-- documents proving the facts, amounts or situations stated in those -/
  | comprovativo
  /-- accounting and bookkeeping books -/
  | contabilidade
  /-- transport documents or their legal substitutes, guides, registers (digital too), other documents
  relevant for tax that must be kept, presented or shown -/
  | outroDocumentoRelevante
  /-- returns and communications outside the definitions of n.º 3 -/
  | outraDeclaracaoOuComunicacao
  deriving DecidableEq, Repr

/-- Covered by n.º 1, read with the definitions of n.º 3. -/
def Suporte.abrangido : Suporte → Bool
  | .outraDeclaracaoOuComunicacao => false
  | _ => true

inductive Objeto119
  /-- n.º 1; `haImposto`: there is tax to be assessed (n.º 2) -/
  | geral (s : Suporte) (haImposto : Bool)
  /-- n.º 4: returns or forms for the taxpayer number of natural persons -/
  | nifSingular
  /-- n.º 5: automatic IRS return, confirmed or converted (CIRS art. 58.º-A n.ºs 2 and 3) -/
  | irsAutomatica
  /-- n.º 7: return of LGT art. 63.º-A n.ºs 2, 4, 5, 6 and 7 -/
  | lgt63A
  deriving DecidableEq, Repr

structure Omissao119 where
  objeto : Objeto119
  /-- the facts are fiscal fraud -/
  fraude : Bool
  /-- the facts are a contra-ordenação of art. 118.º -/
  art118 : Bool
  /-- the default was made good (n.º 6) -/
  regularizada : Bool
  /-- what was proved about slight fault: `some true` / `some false` / nothing (n.º 6) -/
  culpaDiminutaProvada : Option Bool
  /-- the inaccuracy concerns the amount of income reported by the withholding entity (n.º 6) -/
  valorDoSubstituto : Bool
  deriving DecidableEq, Repr

/-- Source: Lei 15/2001 [anexo] art. 119 n.º 6 (vigor 2019-10-01). Slight fault, presumed when the
inaccuracy concerns the amount of income reported by the withholding entity. -/
def culpaDiminuta (o : Omissao119) : Bool := o.culpaDiminutaProvada.getD o.valorDoSubstituto

/-- Source: Lei 15/2001 [anexo] art. 119 n.ºs 1 a 7 (vigor 2019-10-01). Omissions and inaccuracies: 375 €
to 22 500 €, a quarter of it when there is no tax to assess, if neither fraud nor art. 118.º; 35 € to 750 €
in taxpayer-number forms; 150 € to 3 750 € (art. 117 n.º 1) in the automatic IRS return, with no coima
when made good with slight fault; 3 000 € to 165 000 € (art. 116 n.º 4) in the LGT 63.º-A returns. -/
def coima119 (o : Omissao119) : Option Moldura :=
  let residual := !o.fraude && !o.art118
  match o.objeto with
  | .geral s haImposto =>
      pune (residual && s.abrangido)
        (if haImposto then euros 375 22500 else (euros 375 22500).quarto)
  | .nifSingular => some (euros 35 750)
  | .irsAutomatica =>
      pune (residual && !(o.regularizada && culpaDiminuta o)) (euros 150 3750)
  | .lgt63A => some (euros 3000 165000)

/-- The presumption of n.º 6 decides exactly when nothing was proved about the degree of fault: for an
automatic return made good, with the amount reported by the withholding entity, the coima is applied only
if it is proved that the fault was not slight. -/
theorem presuncao_so_atua_sem_prova (o : Omissao119) (h : o.objeto = .irsAutomatica)
    (hf : o.fraude = false) (h8 : o.art118 = false) (hr : o.regularizada = true)
    (hs : o.valorDoSubstituto = true) :
    (coima119 o).isSome = true ↔ o.culpaDiminutaProvada = some false := by
  rcases hc : o.culpaDiminutaProvada with _ | _ | _ <;>
    simp [coima119, culpaDiminuta, pune, h, hf, h8, hr, hs, hc]

/-- For every person and degree of fault, the maximum coima for an omission in a return (art. 119 n.º 1),
even in the version reduced to a quarter, is above the maximum for not filing the return (art. 116 n.º 1). -/
theorem omitir_custa_mais_que_nao_entregar (p : Person) (c : Culpa) :
    (efetiva p c (euros 150 3750)).max < (efetiva p c (euros 375 22500).quarto).max ∧
    (efetiva p c (euros 375 22500).quarto).max < (efetiva p c (euros 375 22500)).max := by
  cases p <;> cases c <;> decide

/-- Without tax to assess, an omission in an ordinary return has a minimum of 93,75 €, but in the automatic
return it stays at 150 €: n.º 2 reduces only "as coimas previstas no número anterior". The order of the
maxima is the opposite (5 625 € and 3 750 €). -/
theorem automatica_sem_imposto_minimo_maior (r sub : Bool) :
    ∃ mOrd mAut,
      coima119 ⟨.geral .declaracao116n1 false, false, false, r, some false, sub⟩ = some mOrd ∧
      coima119 ⟨.irsAutomatica, false, false, r, some false, sub⟩ = some mAut ∧
      mOrd.min < mAut.min ∧ mAut.max < mOrd.max :=
  ⟨(euros 375 22500).quarto, euros 150 3750, by cases r <;> cases sub <;> decide,
    by cases r <;> cases sub <;> decide, by decide, by decide⟩

/-! ## Art. 119-A — binding rulings -/

/-- Source: Lei 15/2001 [anexo] art. 119-A n.ºs 1 e 2 (vigor 2012-01-01). Omissions or inaccuracies about
acts, facts or documents relevant to a request for a binding ruling (LGT art. 68.º): 375 € to 22 500 € when
the ruling is urgent, a quarter of it in the other requests. -/
def coima119A (omissaoRelevante urgente : Bool) : Option Moldura :=
  pune omissaoRelevante (if urgente then euros 375 22500 else (euros 375 22500).quarto)

/-! ## Art. 119-B — automatic exchange of information -/

inductive Reportante
  | instituicaoFinanceira | operadorPlataforma | prestadorCriptoativos | prestadorPagamentos
  deriving DecidableEq, Repr

inductive Regime119B
  /-- DL 61/2013 -/
  | dl61_2013
  /-- compulsory communication of art. 10.º-A of DL 64/2016 -/
  | dl64_2016
  /-- financial-information regime approved by art. 239.º of Lei 82-B/2014 -/
  | lei82B_2014
  /-- compulsory communication of CIRS art. 124.º-A -/
  | cirs124A
  /-- Lei 81/2023 -/
  | lei81_2023
  deriving DecidableEq, Repr

inductive Falta119B
  /-- omission or inaccuracy in the information communicated -/
  | informacao
  /-- due-diligence procedures, or registration and keeping of the documents that prove them -/
  | diligencia
  /-- duty to keep the records of Lei 81/2023 -/
  | registosLei81
  deriving DecidableEq, Repr

/-- The number of art. 119-B that applies. -/
def numero119B (q : Reportante) (g : Regime119B) (f : Falta119B) : Option Nat :=
  match q, g, f with
  | .prestadorPagamentos, .lei81_2023, .informacao => some 3
  | .prestadorPagamentos, .lei81_2023, .registosLei81 => some 4
  | .prestadorPagamentos, _, _ => none
  | _, .lei81_2023, .registosLei81 => some 4
  | _, .lei81_2023, _ => none
  | _, _, .informacao => some 1
  | _, _, .diligencia => some 2
  | _, _, .registosLei81 => none

/-- Source: Lei 15/2001 [anexo] art. 119-B n.ºs 1 a 4 (vigor 2026-06-08). Wrong information from reporting
financial institutions, platform operators or crypto-asset providers: 500 € to 11 250 €; breach of due
diligence and record keeping: 1 000 € to 22 500 €; wrong information from payment providers, or records of
Lei 81/2023 not kept: 250 € to 11 250 €. -/
def coima119B (q : Reportante) (g : Regime119B) (f : Falta119B) : Option Moldura :=
  match numero119B q g f with
  | some 1 => some (euros 500 11250)
  | some 2 => some (euros 1000 22500)
  | some 3 | some 4 => some (euros 250 11250)
  | _ => none

/-- Source: Lei 15/2001 [anexo] art. 119-B n.º 5 (vigor 2026-06-08). Waiver of the coima under art. 29 n.ºs 1
and 2 (`regime29` = its conditions are met): for the infringements of n.ºs 1 and 2 it is open only if the
omission was made good before 90 days had passed since the end of the term `t`; n.ºs 3 and 4 have no such
limit. -/
def dispensa119B (numero : Nat) (t : Nat) (regularizacao : Option Nat) (regime29 : Bool) : Bool :=
  regime29 && (if numero = 1 ∨ numero = 2 then
    match regularizacao with | none => false | some r => decide (r ≤ t + 90)
  else true)

/-! ## Arts. 120 and 121 — accounting that is missing, irregular or late -/

/-- Last day of a term of `p` days counted from the notification on day `notif`. -/
def ultimoDia (C : Cal) (notif p : Nat) : Nat :=
  let e := ccEnd C notif p
  if (ofDays e).m = 8 then toDays ⟨(ofDays e).y, 8, 31⟩ else e

/-- Failure to comply with a notification to put the accounts in order: the term set cannot exceed 30
days; once it has passed without compliance, the coima of art. 113.º. -/
def cominacao113 (C : Cal) (notif prazo : Nat) (cumprido : Option Nat) (hoje : Nat) : Option Moldura :=
  pune (decide (prazo ≤ 30) && emFalta (ultimoDia C notif prazo) cumprido hoje) coima113

/-- What is missing in art. 120 n.º 1, each where the law makes it compulsory. -/
structure Inexistencia where
  contabilidadeOrganizada : Bool
  livros : Bool
  modeloExportacao : Bool
  registosOuDocumentos : Bool
  deriving DecidableEq, Repr

/-- Source: Lei 15/2001 [anexo] art. 120 n.º 1 (vigor 2017-01-01). No organized accounts, books, file-export
model, or related registers and documents, where compulsory: 225 € to 22 500 €. -/
def coima120 (f : Inexistencia) : Option Moldura :=
  pune (f.contabilidadeOrganizada || f.livros || f.modeloExportacao || f.registosOuDocumentos)
    (euros 225 22500)

/-- Source: Lei 15/2001 [anexo] art. 120 n.º 2 (vigor 2017-01-01). Independently of the coima of n.º 1, the
taxpayer without accounts is notified to organize them within a term of at most 30 days; failing that,
the coima of art. 113.º. -/
def cominacao120 (C : Cal) (semEscrita : Bool) (notif prazo : Nat) (organizada : Option Nat)
    (hoje : Nat) : Option Moldura :=
  if semEscrita then cominacao113 C notif prazo organizada hoje else none

structure Irregularidade121 where
  /-- accounts not organized according to the accounting standards -/
  foraDaNormalizacao : Bool
  /-- days of delay in the accounts, books, other elements or registers -/
  diasAtraso : Nat
  /-- delay allowed by the tax law -/
  atrasoPermitido : Nat
  /-- punished as a crime or as a more serious contra-ordenação -/
  punidoMaisGravemente : Bool
  deriving DecidableEq, Repr

/-- The delay exceeds what the tax law allows. -/
def Irregularidade121.atrasada (f : Irregularidade121) : Bool := decide (f.atrasoPermitido < f.diasAtraso)

/-- Source: Lei 15/2001 [anexo] art. 121 n.º 1 (vigor 1900-01-01). Accounts not following the accounting
standards, or late beyond the period in the tax law, if not a crime or a more serious contra-ordenação:
200 € to 10 000 €. -/
def coima121 (f : Irregularidade121) : Option Moldura :=
  pune ((f.foraDaNormalizacao || f.atrasada) && !f.punidoMaisGravemente) (euros 200 10000)

/-- Source: Lei 15/2001 [anexo] art. 121 n.º 2 (vigor 1900-01-01). When there is delay, the taxpayer is
notified to bring the accounts up to date within at most 30 days; failing that, the coima of art. 113.º. -/
def cominacao121 (C : Cal) (f : Irregularidade121) (notif prazo : Nat) (regularizada : Option Nat)
    (hoje : Nat) : Option Moldura :=
  if f.atrasada then cominacao113 C notif prazo regularizada hoje else none

/-- Source: Lei 15/2001 [anexo] art. 121 n.º 3 (vigor 1900-01-01). The infringement of n.º 1 is grave by
express rule; otherwise art. 23 n.ºs 2 and 3 looks at whether the maximum exceeds 15 000 €. -/
def grave (doArt121n1 : Bool) (m : Moldura) : Bool := doArt121n1 || decide (1500000 < m.max)

/-! ## Arts. 122 and 123 — books, receipts and invoices -/

/-- Source: Lei 15/2001 [anexo] art. 122 n.º 1 (vigor 1900-01-01). Books, registers or other documents
related to the accounts or required by law, not presented within the legal term and before being used:
75 € to 750 €. -/
def coima122n1 (prazo : Nat) (apresentacao : Option Nat) (usadoAntesDeApresentar : Bool) (hoje : Nat) :
    Option Moldura :=
  pune (emFalta prazo apresentacao hoje || usadoAntesDeApresentar) (euros 75 750)

/-- Source: Lei 15/2001 [anexo] art. 122 n.º 2 (vigor 1900-01-01). The same coima when those documents are not
kept for the period set in the tax law (until day `fim`). -/
def coima122n2 (fim : Nat) (ate : Option Nat) : Option Moldura :=
  pune (naoConservado fim ate) (euros 75 750)

/-- Source: Lei 15/2001 [anexo] art. 123 n.º 1 (vigor 1900-01-01). Receipt or invoice required by law, not
issued or issued after the legal term: 150 € to 3 750 €. -/
def coima123n1 (exigida : Bool) (prazo : Nat) (emissao : Option Nat) (hoje : Nat) : Option Moldura :=
  pune (exigida && emFalta prazo emissao hoje) (euros 150 3750)

/-- Source: Lei 15/2001 [anexo] art. 123 n.º 2 (vigor 1900-01-01). Not demanding an invoice or receipt where
the law requires demanding it, or not keeping it for the legal period: 75 € to 2 000 €. -/
def coima123n2 (deviaExigir exigiu : Bool) (fim : Nat) (ate : Option Nat) : Option Moldura :=
  pune ((deviaExigir && !exigiu) || naoConservado fim ate) (euros 75 2000)

/-- An invoice (a document related to the accounts) thrown away before the end of the period fits both
art. 122 n.º 2 and art. 123 n.º 2: same minimum, maximum of 750 € or of 2 000 €. -/
theorem fatura_nao_conservada_duas_molduras (deviaExigir exigiu : Bool) (fim d : Nat) (h : d < fim) :
    coima122n2 fim (some d) = some (euros 75 750) ∧
    coima123n2 deviaExigir exigiu fim (some d) = some (euros 75 2000) := by
  simp [coima122n2, coima123n2, naoConservado, pune, h]

/-! ## Art. 124 — tax representative -/

/-- Absence from the territory for more than six months, from day `saida` to day `fim` (return, or
today if not yet back). -/
def ausenteMais6Meses (saida fim : Date) : Bool := decide ((addMonths saida 6).toDays < fim.toDays)

structure Representado where
  residente : Bool
  /-- resident absent for more than six months (`ausenteMais6Meses`) -/
  ausente : Bool
  /-- legal person or equivalent entity that ceased its activity -/
  coletivaCessou : Bool
  /-- resident in, or absent to, the EU or an EEA State with equivalent cooperation (LGT 19 n.º 8) -/
  ueOuEEE : Bool
  /-- joined one of the electronic notification systems of LGT 19 n.º 15 -/
  notificacoesEletronicas : Bool
  deriving DecidableEq, Repr

inductive Designacao
  | nenhuma
  /-- designation that omits the express acceptance by the representative -/
  | semAceitacao
  | aceite
  deriving DecidableEq, Repr

/-- Source: Lei 15/2001 [anexo] art. 124 n.º 1 (vigor 2017-07-01). A non-resident, or a resident absent for
more than six months, with no representative in the territory where one is compulsory, or with a
designation lacking express acceptance: 75 € to 7 500 €. -/
def coima124n1 (r : Representado) (obrigatoria : Bool) (d : Designacao) : Option Moldura :=
  pune ((!r.residente || r.ausente) && obrigatoria && decide (d ≠ .aceite)) (euros 75 7500)

/-- Source: Lei 15/2001 [anexo] art. 124 n.º 2 (vigor 2017-07-01). The representative of the non-resident, if a
different person from the manager of the assets or rights, who when asked does not obtain or does not present
the manager's identification: 75 € to 3 750 €. -/
def coima124n2 (eOGestor solicitado obteve apresentou : Bool) : Option Moldura :=
  pune (!eOGestor && solicitado && !(obteve && apresentou)) (euros 75 3750)

/-- Duty to appoint a representative under LGT (DL 398/1998) art. 19.º n.ºs 6, 8 and 15: non-residents and
residents absent for more than six months, except to the EU/EEA or with electronic notifications; and legal
persons that cease activity, whom n.º 15 excludes from the electronic alternative. -/
def obrigado19 (r : Representado) : Bool :=
  let fora := !r.residente || r.ausente
  !(fora && r.ueOuEEE) && ((fora && !r.notificacoesEletronicas) || r.coletivaCessou)

/-- **Finding.** A resident entity that is not absent has the duty of LGT art. 19.º n.º 6 exactly when it is a
legal person that ceased activity, and whatever it does art. 124.º n.º 1 does not punish it. Depends on
the words "entidades não residentes neste território, bem como as que, embora residentes, se ausentem". -/
theorem cessada_obrigada_sem_coima (r : Representado) (hr : r.residente = true)
    (ha : r.ausente = false) (d : Designacao) :
    (obrigado19 r = true ↔ r.coletivaCessou = true) ∧ coima124n1 r (obrigado19 r) d = none := by
  simp [obrigado19, coima124n1, pune, hr, ha]

/-! ## Arts. 125, 125-A, 125-B and 126 — payment of income -/

/-- Source: Lei 15/2001 [anexo] art. 125 n.º 1 (vigor 1900-01-01). Paying or making available income subject to
withholding to a holder who has not proved the taxpayer number: 35 € to 750 €. -/
def coima125n1 (pagou sujeitoARetencao provouNIF : Bool) : Option Moldura :=
  pune (pagou && sujeitoARetencao && !provouNIF) (euros 35 750)

/-- Source: Lei 15/2001 [anexo] art. 125 n.º 2 (vigor 1900-01-01). No withholding (full or partial) on income
subject to it when the conditions for the waiver existed but the proof was not presented within the legal
term: 375 € to 3 750 €. Without those conditions the case is one of tax not delivered (art. 114.º). -/
def coima125n2 (sujeitoARetencao reteve pressupostosDispensa : Bool) (prazo : Nat) (prova : Option Nat)
    (hoje : Nat) : Option Moldura :=
  pune (sujeitoARetencao && !reteve && pressupostosDispensa && emFalta prazo prova hoje) (euros 375 3750)

/-- Source: Lei 15/2001 [anexo] art. 125-A (vigor 1900-01-01). Paying or making available income or gains of
securities acquired without the entities of CIRS arts. 123.º and 124.º, without prior proof that the return
of CIRS art. 138.º was presented: 375 € to 37 500 €. -/
def coima125A (pagou aquisicaoComIntervencao provaDeclaracao : Bool) : Option Moldura :=
  pune (pagou && !aquisicaoComIntervencao && !provaDeclaracao) (euros 375 37500)

/-- Source: Lei 15/2001 [anexo] art. 125-B (vigor 1900-01-01). No proof, before the entities of CIRS art. 138.º
n.º 3, either that the return was presented or that the acquisition had the intervention of the entities of
CIRS arts. 123.º and 124.º: 375 € to 37 500 €. `provaDevida`: a right is being exercised for which CIRS
art. 138.º n.º 3 requires the proof. -/
def coima125B (provaDevida provaDeclaracao provaIntervencao : Bool) : Option Moldura :=
  pune (provaDevida && !provaDeclaracao && !provaIntervencao) (euros 375 37500)

/-- Securities acquired through one of those entities: paying their income is never punished by art. 125-A,
but the holder bound to prove it who proves nothing is punished by art. 125-B. -/
theorem titulos_com_intervencao_sem_prova (pagou prova : Bool) :
    coima125A pagou true prova = none ∧ coima125B true false false = some (euros 375 37500) := by
  cases pagou <;> cases prova <;> decide

/-- Source: Lei 15/2001 [anexo] art. 126 (vigor 1900-01-01). Transfer abroad of taxable income obtained in
Portugal by a non-resident, with the tax due neither paid nor secured: 375 € to 37 500 €. -/
def coima126 (transferiuParaEstrangeiro sujeitoAImposto obtidoEmPortugal naoResidente : Bool)
    (impostoPago impostoAssegurado : Bool) : Option Moldura :=
  pune (transferiuParaEstrangeiro && sujeitoAImposto && obtidoEmPortugal && naoResidente &&
    !(impostoPago || impostoAssegurado)) (euros 375 37500)

/-! ## Art. 127 — printing of tax documents -/

inductive Conduta127
  /-- printing by a person who may or may not be authorized -/
  | impressao
  /-- acquisition of documents printed by a person who may or may not be authorized -/
  | aquisicaoDoImpresso
  /-- supply by an authorized person -/
  | fornecimento
  /-- acquisition or use of documents supplied by an authorized person -/
  | aquisicaoOuUtilizacaoDoFornecido
  deriving DecidableEq, Repr

/-- Source: Lei 15/2001 [anexo] art. 127 n.ºs 1 e 2 (vigor 1900-01-01). Printing of documents relevant for tax
by unauthorized persons, where the law requires authorization, and their acquisition (n.º 1); supply by
authorized persons without the legal formalities, and the acquisition or use of such documents (n.º 2):
750 € to 37 500 €. -/
def coima127 (c : Conduta127) (leiExigeAutorizacao autorizado formalidades : Bool) : Option Moldura :=
  match c with
  | .impressao | .aquisicaoDoImpresso => pune (leiExigeAutorizacao && !autorizado) (euros 750 37500)
  | .fornecimento | .aquisicaoOuUtilizacaoDoFornecido =>
      pune (autorizado && !formalidades) (euros 750 37500)

/-! ## Art. 128 — software -/

inductive Conduta128
  /-- creating, transferring or trading a program; `paraImpedirOuAlterar`: designed to prevent or alter the
  assessment of the taxpayer's situation (n.º 1) -/
  | criarCederTransacionar (paraImpedirOuAlterar crime : Bool)
  /-- invoicing without certified programs or equipment; `exigido`: the law requires them (n.º 2) -/
  | semCertificado (exigido : Bool)
  /-- trading or using invoicing or accounting programs or equipment (n.º 3) -/
  | transacionarOuUtilizar (cumpreRequisitosLegais : Bool)
  deriving DecidableEq, Repr

/-- Source: Lei 15/2001 [anexo] art. 128 n.ºs 1 a 3 (vigor 2021-02-27). Programs designed to prevent or alter the
assessment, when not a crime: 3 750 € to 37 500 €; no certified invoicing software where required, or trading
or using software that does not meet the legal requirements: 1 500 € to 18 750 €. -/
def coima128 : Conduta128 → Option Moldura
  | .criarCederTransacionar fim crime => pune (fim && !crime) (euros 3750 37500)
  | .semCertificado exigido => pune exigido (euros 1500 18750)
  | .transacionarOuUtilizar cumpre => pune (!cumpre) (euros 1500 18750)

/-! ## Art. 129 — bank accounts and cash -/

/-- Source: Lei 15/2001 [anexo] art. 129 n.º 1 (vigor 2020-09-01). No bank account where the law requires one:
270 € to 27 000 €. -/
def coima129n1 (contaObrigatoria temConta : Bool) : Option Moldura :=
  pune (contaObrigatoria && !temConta) (euros 270 27000)

/-- Source: Lei 15/2001 [anexo] art. 129 n.º 2 (vigor 2020-09-01). A movement not made through a bank account
where the law requires it: 180 € to 4 500 €. -/
def coima129n2 (movimentoPorContaObrigatorio porConta : Bool) : Option Moldura :=
  pune (movimentoPorContaObrigatorio && !porConta) (euros 180 4500)

/-- Source: Lei 15/2001 [anexo] art. 129 n.º 3 (vigor 2020-09-01). Cash transaction of `valor` cents exceeding
the legal limit `limite`: 180 € to 4 500 €, unless it is a contra-ordenação of an obliged entity under the
money-laundering legislation. -/
def coima129n3 (limite valor : Nat) (contraordenacaoBCFT : Bool) : Option Moldura :=
  pune (decide (limite < valor) && !contraordenacaoBCFT) (euros 180 4500)

/-- Limit of LGT (DL 398/1998) art. 63.º-E n.ºs 1 and 3, in cents: 3 000 €, or 10 000 € when the payer is a
non-resident natural person not acting as entrepreneur or trader. -/
def limite63E (singularNaoResidente : Bool) : Nat := if singularNaoResidente then 1000000 else 300000

/-- LGT art. 63.º-E n.ºs 1 and 3: cash is forbidden for amounts "iguais ou superiores" to the limit (the
exceptions of n.º 6 are not modelled). -/
def proibido63E (singularNaoResidente : Bool) (valor : Nat) : Bool :=
  decide (limite63E singularNaoResidente ≤ valor)

/-- **Finding.** A cash payment is forbidden by LGT art. 63.º-E n.ºs 1 or 3 and yet not punished by art. 129.º
n.º 3 exactly when its amount is equal to the limit (3 000 € or 10 000 €). Depends on reading "excedam os
limites" literally, with the limit being the figure in art. 63.º-E, which n.º 3 itself calls "o limite". -/
theorem numerario_no_limite_exato (nr : Bool) (v : Nat) :
    (proibido63E nr v = true ∧ coima129n3 (limite63E nr) v false = none) ↔ v = limite63E nr := by
  by_cases h : limite63E nr < v
  · simp [proibido63E, coima129n3, pune, h]; omega
  · simp [proibido63E, coima129n3, pune, h]; omega

/-- For those bound to make the movement through a bank account (LGT art. 63.º-C) the gap is closed: a cash
payment of exactly the limit escapes n.º 3 but falls under n.º 2, with the same frame. -/
theorem numerario_com_conta_obrigatoria (limite : Nat) :
    coima129n3 limite limite false = none ∧
    coima129n2 true false = coima129n3 limite (limite + 1) false := by
  simp [coima129n2, coima129n3, pune]

end Law.Acts.Lei_15_2001.P003
