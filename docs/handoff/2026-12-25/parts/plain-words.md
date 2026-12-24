# Plain words review (English labels)

Source: `lib/l10n/app_en.arb` on main 5ab2911 (3,626 keys). Read-only review, nothing changed.
"Enquiries" / "Enquiry" left as they are (owner's choice).

Good news first: the bottom bar is already plain (Home, Mobiles, Repairs, Sales, Settings, More), and most long lines are already written in simple sentences. The hard words sit mostly in the **More page row names**, **Settings**, **statuses** and a few **repair/bill words** (advance, estimate, technician, declaration, grade, bench, punch).

## 1. More page / Settings / page names

| Key(s) | Now | Simple word | Where it shows |
|---|---|---|---|
| navExpenses, navDialExpense | Expenses / Expense | Money spent / Spend | More > Money row, page title, + button |
| navSuppliers, supplier, fieldSupplier | Suppliers / Supplier | Where we buy / Seller shop | More > Money row, product form, stock receive |
| navDuePayments | Due Payments | Money to collect | More > Money row, page title |
| outsideLabour | Outside labour | Work by outside people | More > Money row, repair page |
| outsideLabourPayButton | Pay outside labour | Pay outside worker | Outside work page button |
| navReports | Reports | Shop numbers | More > Money row |
| navDashboard | Dashboard | Home | Drawer / More search (bottom bar already says Home) |
| navSecondHand | Second-Hand | Old phones | More search, page title (tab already says Mobiles) |
| navProducts | Products | Items for sale | More > Stock row |
| navLabels | Labels | Stickers | More > Stock row |
| labelPrinter | Label printer | Sticker printer | More > Stock row, Settings |
| navScanner | Scanner | Scan | More > Stock row (tab already says Scan) |
| navAttendance | Attendance | Who came in | More > People row |
| navImportContacts, importTitle | Import contacts | Add from phone contacts | More > People row |
| navRatings | Ratings | Customer stars | More > Work row |
| navMyWallet | My wallet | My points | More > Work row (staff) |
| navLogout | Logout | Sign out | More page bottom |
| settingsRepairAlarms | Repair alarms | Repair alerts (ring) | Settings row |
| setPapers / setPapersSub | Paper designs | Bill look | Settings > Printing |
| setLabelDesign | Sticker label design | Sticker look | Settings > Printing |
| preDeliveryChecklist | Pre-delivery checklist | Checks before giving back | Settings > Repairs |
| setRewards | Wallet points | Customer points | Settings > Money |
| ratingRewardsTitle | Rating rewards | Gift for good stars | Settings > Staff & money |
| setRatingAnswers | Ready answers | Quick answers | Settings |
| publicWebAddressTitle, publicWebAddress | Customer links / Public web address | Link for customers | Settings > Online |
| lpDarkness | Darkness | Print dark / light | Settings > Label printer |
| lpLanguage, lpLangTspl | Printer language / TSPL label printer | Printer type / Sticker printer (TSPL) | Settings > Label printer |
| notifExactButton | Allow exact alarms | Ring on time | Settings > notifications check |
| shopGstin | GSTIN | GST number | Settings > Your shop |
| openTheRegistry, registryCouldNotLoad, labelNotInRegistry | Open the registry / ...label registry... / not in the registry | Open sticker list / sticker list did not open / not in sticker list | Labels page, scan result |

## 2. Buttons

| Key(s) | Now | Simple word | Where it shows |
|---|---|---|---|
| repairsTakeAdvance | Take advance | Take money now | Repair form |
| salGiveAdvance | Give an advance | Give money early | Staff pay page |
| assignAndPrintLabel | Assign and print a label | Give sticker and print | Phone / product page |
| printDeclaration, printDeclarationTitle | Print declaration / Purchase declaration | Print seller form | Buy phone flow, phone page |
| sendToTheBench, movedToTheBench | Send to the bench / Moved to the bench | Send to repair / Sent to repair | Repair form, Home |
| takeInAHandset, buyThisHandset, scanModePurchase | Take in a handset / Buy this handset / Buy a handset | Take in a phone / Buy this phone / Buy a phone | Home, scan, Mobiles |
| collectDueButton, collectDueTitle | Collect {amount} due / Collect a due payment | Get {amount} / Get money owed | Customer page, Due page |
| billDiscountButton, discountAdd | Discount on the whole bill / Add discount | Less on the whole bill / Give less price | Bill form |
| changePrice | Change price or discount | Change price | Bill line |
| attPunchIn, attPunchOut, attAddPunch | Punch in / Punch out / Add a punch by hand | I came / I am going / Add time by hand | Attendance, My day |
| editPurchase | Edit purchase | Change buy details | Phone page |
| apply | Apply | Use / OK | Filters, discounts |
| idScanDiscardYes, idScanDiscardTitle | Discard / Discard the scanned details? | Throw away / Throw away the scan? | ID card scan |
| inviteSomebody, invite | Invite somebody / Invite | Add a person / Add | Staff page |

## 3. Statuses

| Key(s) | Now | Simple word | Where it shows |
|---|---|---|---|
| statusReceived | Received | Phone came in | Repair list, repair page chip |
| statusInProgress | In progress | Repairing | Repair status |
| statusPartsAwaiting | Parts awaiting | Waiting for parts | Repair status |
| statusAwaitingApproval | Awaiting customer approval | Waiting for customer OK | Repair status |
| statusCompleted | Completed | Done | Repair status |
| statusReady | Ready for pickup | Ready to give | Repair status |
| returnedUnrepaired, historyReturned | Returned unrepaired | Given back, not fixed | Repair status / history |
| stateBeingRepaired | Being repaired | In repair | Old phone status |
| tilePendingOrders, tilePendingBills, homeRowPendingBills | Pending Orders / Pending Bills | Repairs not done / Bills not paid | Home tiles |
| tileOverdue, tabOverdue, lifeOverdue, overdueServiceOrders | Overdue / Overdue service orders | Late / Late repairs | Home, repair tabs |
| homeDueCustomers, homeNoCredit | {n} customers pending / No pending credit | {n} people owe money / Nobody owes money | Home |
| supplierSettled, notSettledTitle, notSettledNothing | Settled / Not settled yet / Everything is settled. | Paid off / Not paid yet / All paid | Supplier page, Reports |
| draftStatus | Draft | Not finished | Bills |
| notGraded, gradeNamed, storedGrade | not graded / Grade {g} / Stored grade | no grade yet / Grade {g} (A best) / Saved grade | Phone page |

## 4. Lines and errors with hard words

| Key(s) | Now | Simple words | Where it shows |
|---|---|---|---|
| technician, benchNoTechnician, technicianChanged | Technician / No technician yet | Repair person / Nobody fixing it yet | Repair page, Home bench |
| estimateQuoted, useEstimateAmount, profitAtEstimate, estimateAndSchedule | Estimate quoted / Estimate {amount} / Profit at the estimate / Estimate & schedule | Price told / Told price {amount} / Profit at told price / Price and date | Repair form & page |
| advancePaid, repairAdvancePaid, advanceWhatHappened, advanceHowBack | Advance paid ... | Paid before / What happened to the {amount} paid before | Repair page, hand-over |
| declarationTitle, tileDeclaration, wizDeclaration, sellerSigned | Seller's declaration / Seller has signed the declaration | Seller's promise form / Seller has signed | Buy phone flow |
| condition, wizConditionTitle, describeCondition, conditionAndGrade | Condition / What condition is it in? | How is the phone? / Phone looks | Buy phone flow |
| criticalCapsGrade | Critical — caps the grade | Big problem — grade goes down | Phone check |
| warrantyExpiry, warrantyUntil, warrantyEnded, repairWarranty | Warranty ends on / Under warranty until | Free fix ends on / Free fix till {date} | Phone, repair bill |
| accessoriesIncluded, optionAccessories | Accessories included | Charger, box, cover given | Buy / repair form |
| device, deviceCameIn, leftWithTheDevice | Device / Device came in / Left with the device | Phone / Phone came in / Left with the phone | Repair form |
| handOverCard, tourRepair15T | Before hand-over | Before giving back | Repair page |
| quantity | Quantity | How many | Product / bill |
| category, notCategorised | Category / no category | Type / no type | Products |
| gross, widgetNet | Gross / Net {amount} | Total / Left after spend {amount} | Reports, widget |
| howMarginMadeUp, figMargin | How the handset margin is made up / Second-hand margin | How profit came / Old phone profit | Reports |
| attOvertime, attOvertimeTitle, salOvertime | Overtime | Extra hours | Attendance, pay |
| salDeduction, salAddLine | Deduction (−) / Bonus or deduction | Cut (−) / Add or cut | Staff pay |
| purchaseResumed | Carried on from an unfinished purchase | Started again from last time | Buy phone form |
| checklistEmpty | ...nothing to verify... | ...nothing to check... | Settings > checklist |
| idScanSavesCustomer, goesOnTheRecord, returnNeedReason | ...customer's record / Goes on the record | ...saved with this customer / Saved for later | Forms |
| offlineBanner | Offline — work is saved on this phone and uploads... | No internet — saved on this phone, sends later | Top of every page |
| enterValidNumber | Enter a valid mobile number | Type a correct 10-digit number | Customer forms |

## "Nobody" labels

| Key | Now | Where it shows | Note |
|---|---|---|---|
| myDayNobodyIn | Nobody is in yet | **More page, My day card** (who is in today; tapping opens Attendance) | This is the one the owner saw. Simpler: "No staff came yet" |
| ratingsNobody | Nobody named | Ratings page, rating with no staff picked | "No staff picked" |
| taskTabUnassigned | Nobody yet | Tasks tab name + task form | "Not given" |
| nobodyYet | nobody yet | Repair form / repair page (who is fixing) | "not given yet" |
| nobodyInBookYet | Nobody in the book yet | Customers page empty | "No customers yet" |
| nobodyWaitingToJoin | Nobody is waiting to join | Staff page | "No new staff waiting" |
| customerSearchNobody, nobodyOnThatNumber(Bill) | Nobody found / Nobody in the book on that number | Customer search, bill/repair form | "No customer with this number" |
| (not in arb) | 'Nobody is on this job yet' (domain/service/order_validation.dart:166), 'Nobody recorded as having taken this' (domain/enquiries/enquiry.dart:348) | Form warnings | Hard-coded English, not translated at all |

"Book" for the customer list ("in the book") is also a hard idea; "customer list" is plainer.

## Tamil / Hindi

- `app_ta.arb` and `app_hi.arb` both exist with the **same 3,626 keys** as English (0 missing either way).
- Keys in the tables above: **about 120 keys** (54 table rows). Each would need its Tamil and Hindi line checked to stay in step = ~120 Tamil + ~120 Hindi.
- Many Tamil/Hindi lines are **already plain** (Dashboard -> முகப்பு / होम, Second-Hand -> பழைய மொபைல்கள் / पुराने मोबाइल, Pending Bills -> முடிக்காத பில்கள் / अधूरे बिल), so for those only English changes; the translations just need a look, not a rewrite.
- The 2 hard-coded "Nobody..." warnings are English-only in every language today.
