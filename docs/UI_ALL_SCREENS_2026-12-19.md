# Green and white on every page (19 Dec 2026)

The owner asked (19 Dec): use the Mobiles, Sales and Repairs look on every
screen at once, and before changing a screen, write down what it does and
which buttons it has, then compare with the new look.

## What changed (colours only)

- **One theme for every page.** `GreenWhitePage`
  (`lib/ui/theme/form_look.dart`) is the Buy phone, Repair and Sale form
  colours plus a white top bar with black words. The shell
  (`lib/ui/shell/app_shell.dart`) always wears it. The pages
  outside the shell (sign in, new shop, cannot reach, the label scan page,
  the customer's rating page) get it in `lib/app/router.dart`.
- **The search row on 11 list pages** (`NavySearchBlock` in
  `lib/ui/widgets/shop_ui.dart`): a round white box with a thin line, and the
  scan button a green circle, like Mobiles.
- **Colours written into pages:** dark forest became green (fills) or deep
  green (words and icons), lime became white on green, and the pale tints
  became the pale green. The pages: More, Settings, print designs, sticker
  editor, Attendance and its settings, Customers, Products, Enquiries, Staff,
  Reports, cash book, and the record pages of a repair, sale, phone, product and
  enquiry. Shared parts (detail page top, info box, empty-state picture, tab
  chips) take their colours from the page, so they match wherever they are used.
- **Page slide:** the ground a page slides in on is now a Material, not a
  plain box, so a row's tap ripple shows (a test caught the white box hiding
  it on the Printing and Language settings).
- **Sign in:** the top band is green with a white logo tile.
- **Home** (owner, the same day: "we need it in new style"): the dark top is
  now white like Mobiles, with grey round buttons, a lined search box and a
  green scan button; its cards are white with a thin line. Today's sales sits in a
  black box so it stands out (owner's pick C).
- **Preview only:** the practice web build turns on semantics
  (`lib/main.dart`, only with `SAMPLE_HOME`), so the preview's picker can
  select one row or button.
- **Not changed:** the bottom bar and
  the + (already green and white), the swipe-to-call colours (the approved
  house pattern).

## The compare: functions and buttons before and after

`tools/ui_inventory/inventory.py` lists, for every file in `lib/ui/screens`,
`lib/ui/shell` and `lib/ui/widgets`: every button key, how many tap and change
handlers it has, every page it opens, every sheet or dialog it opens, every
save or load call, every tooltip and every word it shows. It was run before
the change and after. **The two lists are the same, line for line**: no
button, action, route, save or word was added, removed or moved.

Run it again at any time:

    python3 -I tools/ui_inventory/inventory.py > before.txt
    ... change the look ...
    python3 -I tools/ui_inventory/inventory.py > after.txt
    diff before.txt after.txt

## Changed after the compare, because the owner asked

These are the only differences from the lists below:

- **Home's search works on Home.** Typing in the box shows the results under
  it; the close button or the phone's Back brings Home again. The Search page
  is still there and shares the same results (`SearchResults`).
- **Every scan button opens a full-screen camera at once** (owner's pick B,
  `lib/ui/widgets/scan_camera.dart`): green corners, torch, 1x / 2x, a code
  from a gallery photo, and a box to type the number. Home, Products and the
  list pages look the code up on the scanner's page afterwards. The IMEI and
  serial scans keep their boxes and Done under the picture.
- **Home's sales numbers count up** once on each visit, and a green light runs
  round the "Get your shop ready" box.
- **Still to try on a phone:** reading a real sticker, the torch, the gallery,
  and whether 2x is the right nearness.

## Every screen: what it has

(The list below is the inventory's output on 19 Dec, after the change. It is
the same as before the change.)

### lib/ui/screens/attendance/attendance_screens.dart
  keys: att-add-punch, att-day-${day.day}, att-day-status, att-leave-needs-pay, att-leave-toggle, att-member-${m.uid}, att-request-${r.id}, att-request-left-${r.id}, att-tap-for-calendar, byhand-save, loc-help-title, loc-open-settings, loc-send-owner, loc-try-again, month-next, month-prev, month-whose, payslips-all, payslips-month-${m.year}-${m.month}, punch-button, punch-card, punch-forgot, punch-gap-${g.name}, punch-loading, punch-not-ready, punch-setup, punch-worked, request-kind-${_kind.name}, request-note, request-send, void-confirm, void-reason
  callbacks: onChanged x1, onPressed x14, onRetry x1, onTap x7
  routes: push /attendance/${m.uid}
  opens: openPage x2
  data calls: repo.addByOwner, repo.decide, repo.punchesIn, repo.request, repo.voidPunch
  tooltips: attNextMonth, attPrevMonth
### lib/ui/screens/attendance/attendance_settings.dart
  keys: att-late-rule, att-location-check, att-radius, att-set-spot, att-use
  callbacks: onChanged x2, onPressed x2, onSubmitted x1, onTap x2, onToggle x1
  data calls: repo.saveRules
### lib/ui/screens/attendance/month_calendar.dart
  keys: cal-day-${day.day}, cal-mark-absent-${day.day}, cal-mark-half-${day.day}, cal-mark-leave-${day.day}, cal-mark-present-${day.day}, month-calendar
  callbacks: onTap x2
### lib/ui/screens/attendance/pay_terms_fields.dart
  keys: pay-halfday, salary-basis, salary-basis-help, salary-overtime, salary-rate, salary-rate-save
  callbacks: onChanged x3, onPressed x3
  tooltips: payUseShopTime
### lib/ui/screens/attendance/salary_card.dart
  keys: advance-amount, advance-save, line-amount, line-label, line-save, salary-advance-remove-${a.id}, salary-advance-remove-confirm, salary-card, salary-error, salary-error-retry, salary-mark-paid, salary-more, salary-not-over, salary-outside, salary-paid, salary-pay-confirm, salary-rate-line, salary-reopen-confirm, salary-set-rate
  callbacks: onChanged x2, onPressed x10, onTap x5
  opens: confirmSheet x2
  data calls: repo.addAdvance, repo.markPaid, repo.removeAdvance, repo.reopenMonth, repo.saveMonth, repo.setRate
  tooltips: salRemoveAdvanceOf
### lib/ui/screens/customers/customer_detail_screen.dart
  keys: customer-actions, customer-id-on-file, customer-more, customer-summary, history-enquiry-${e.id}, history-order-${o.id}, history-sale-${s.id}, wallet-amount, wallet-apply, wallet-balance, wallet-how, wallet-how-$m, wallet-reason
  callbacks: onChanged x2, onPressed x2, onTap x8
  opens: openCustomerSheet x1, openPage x4, openSaleSheet x1
  data calls: repo.byId, repo.moveWallet, repo.save, repo.walletHistory
### lib/ui/screens/customers/customer_form_sheet.dart
  keys: customer, customer-$key, customer-$rule, customer-id, form-close
  callbacks: onChanged x1, onPressed x2
  opens: openCustomerSheet x1
  data calls: repo.save
  tooltips: discardThisDraft
### lib/ui/screens/customers/customer_list_screen.dart
  keys: customer-search, customers-new
  callbacks: onChanged x1, onPressed x2, onRetry x1, onTap x1
  routes: go /customers/${customer.id}
  opens: openCustomerSheet x2
### lib/ui/screens/customers/import_contacts_screen.dart
  keys: import-${c.phone}, import-add, import-from-clipboard, import-from-file, import-from-phone, import-paste, import-read, import-tick-all
  callbacks: onChanged x2, onPressed x7
  data calls: repo.save
### lib/ui/screens/dashboard/dashboard_screen.dart
  keys: home-all-callbacks, home-all-ready, home-all-repairs, home-callback-${e.id}, home-callbacks, home-dues, home-empty-new-repair, home-enquiries, home-header, home-hide-money, home-job-${order.id}, home-job-tech-${order.id}, home-owed-sellers, home-owed-suppliers, home-queue, home-ready, home-ready-${o.id}, home-scan, home-search, home-tile-${tile.name}, home-today, home-today-daybook, home-today-front, page-tour, today-repairs, today-spent
  callbacks: onPressed x1, onTap x21
  routes: go /more, go /service
  opens: openEnquirySheet x1, openPage x13, openPurchaseSheet x1, openSaleSheet x1, openServiceSheet x1
  tooltips: tabMore, tourThisPage
### lib/ui/screens/dashboard/setup_card.dart
  keys: home-setup, home-setup-${s.step.name}, home-setup-hide, home-setup-more, home-setup-progress
  callbacks: onTap x4
### lib/ui/screens/dashboard/swipe_contact_row.dart
  callbacks: onTap x1
### lib/ui/screens/enquiries/enquiry_detail_screen.dart
  keys: enquiry-actions, enquiry-more, enquiry-status-$s, enquiry-status-confirm, enquiry-summary, outcome-ref, outcome-save
  callbacks: onChanged x1, onPressed x2, onTap x4
  opens: confirmSheet x1, openEnquirySheet x1, openSaleSheet x1, openServiceSheet x1
  data calls: repo.byId, repo.fetchById, repo.setFollowUp, repo.setStatus
### lib/ui/screens/enquiries/enquiry_form_sheet.dart
  keys: about-$a, enquiry, enquiry-$key, enquiry-about, enquiry-add-model, enquiry-followUpAt, enquiry-handledBy, enquiry-more-$m, form-close
  callbacks: onPressed x3
  opens: openEnquirySheet x1
  data calls: repo.save
  tooltips: discardThisDraft
### lib/ui/screens/enquiries/enquiry_list_screen.dart
  keys: enquiries-new, enquiry-search
  callbacks: onChanged x1, onPressed x1, onRetry x1, onTap x2
  routes: go /enquiries/${enquiry.id}
  opens: openEnquirySheet x1
### lib/ui/screens/enquiries/enquiry_won.dart
  data calls: repo.setStatus
### lib/ui/screens/expenses/expense_form_sheet.dart
  keys: expense, expense-again-$i, expense-amount, expense-calc, expense-day, expense-delete, expense-delete-confirm, expense-kind, expense-kind-$k, expense-kind-new, expense-locked, expense-method-$m, expense-note, expense-save, form-close
  callbacks: onPressed x5, onTap x1
  opens: confirmSheet x1, openExpenseSheet x1
  data calls: repo.delete, repo.newId, repo.save
  tooltips: calcOpen, taskDelete
### lib/ui/screens/expenses/expense_labels.dart
### lib/ui/screens/expenses/expense_list_screen.dart
  keys: expense-${e.id}, expense-no-match, expense-search, expenses-new, expenses-totals
  callbacks: onChanged x1, onPressed x1, onRetry x1, onTap x1
  opens: openExpenseSheet x2
### lib/ui/screens/labels/label_registry_screen.dart
  keys: label-search, open-${entry.number}, reprint-${entry.number}
  callbacks: onChanged x1, onPressed x3
  opens: openPage x1
  data calls: repo.fetch, repo.markReprinted, repo.resolve
  tooltips: openTheRecord, printThisLabelAgain
### lib/ui/screens/labels/public_scan_screen.dart
  data calls: repo.fetch, repo.resolve
### lib/ui/screens/login_screen.dart
  keys: login-$k, login-email, login-forgot, login-google, login-name, login-password, login-password-show, login-submit, login-toggle
  callbacks: onChanged x2, onPressed x6, onSubmitted x1
### lib/ui/screens/products/product_detail_screen.dart
  keys: ask-supplier, ask-supplier-card, move-confirm, move-cost, move-method, move-method-$m, move-paid, move-quantity, move-reason, product-actions, product-hero, product-more, product-summary, stocktake-confirm, stocktake-counted
  callbacks: onChanged x4, onPressed x5, onTap x6
  opens: openProductSheet x1
  data calls: repo.byId, repo.history, repo.move, repo.save, repo.stockTake
### lib/ui/screens/products/product_form_sheet.dart
  keys: category-$c, form-close, new-category, product, product-$key, product-$rule, product-category, product-compatibleModels, product-supplierPhone
  callbacks: onPressed x2
  opens: openProductSheet x1
  data calls: repo.move, repo.save
  tooltips: discardThisDraft
### lib/ui/screens/products/product_list_screen.dart
  keys: message-${o.supplier}, product-search, products-new, products-tab-${tab.name}, send-order-list, supplier-messages, supplier-row-${o.supplier}
  callbacks: onChanged x1, onPressed x3, onRetry x1, onScan x1, onTap x2
  routes: go /products/${product.id}, go /scanner
  opens: openProductSheet x1
  tooltips: messageSupplierName, sendOrderList
### lib/ui/screens/ratings/rate_screen.dart
  keys: rate-comment, rate-done, rate-send, star-$i
  callbacks: onPressed x3
### lib/ui/screens/ratings/rating_button.dart
  keys: ask-rating, rate-here, rate-link, rating-received
  callbacks: onPressed x2, onTap x2
  data calls: repo.forOrder, repo.requestFor
### lib/ui/screens/ratings/ratings_screen.dart
  keys: rating-no-match, rating-search, rating-stars-${rating.stars}, ratings-average, ratings-by-technician, ratings-showing-for, tech-all
  callbacks: onChanged x1, onPressed x1, onTap x2
### lib/ui/screens/reports/cash_book_cards.dart
  keys: cashbook-check, cashbook-day-${d.day.day}-${d.day.month}, cashbook-days-more, cashbook-entries, cashbook-entries-check, cashbook-entries-open, cashbook-entry-$i, cashbook-filter, cashbook-filter-${f.name}, cashbook-in, cashbook-method-${m.method}, cashbook-net, cashbook-none, cashbook-out, cost-help, report-cash-book, report-not-settled, settle-nothing
  callbacks: onTap x2
### lib/ui/screens/reports/report_parts.dart
  keys: report-after-expenses, report-cash-left, report-day-bars, report-day-picked, report-explain, report-headline, report-how-paid, report-money-out, report-owed-sellers
  callbacks: onPressed x1
  tooltips: reportWhatTheyMean
### lib/ui/screens/reports/reports_screen.dart
  keys: export-bills, export-csv, export-expenses, export-ledger, export-repairs, export-save, export-send, export-stock, report-periods, share-report
  callbacks: onPressed x2, onTap x7
### lib/ui/screens/sales/due_payments_screen.dart
  keys: due-no-match, due-repairs-heading, due-search, remind-${account.customerPhone}, remind-repair-${account.customerPhone}, repair-due-${account.key}, repair-due-row-${o.id}
  callbacks: onChanged x1, onPressed x3, onTap x2
  opens: openPage x3
  tooltips: contactRemind
### lib/ui/screens/sales/sale_detail_screen.dart
  keys: bill-actions, bill-actions-${sale.status.name}, bill-more, bill-payments, cancel-confirm, cancel-reason, cancel-refund, cancel-refund-amount, collect-amount, collect-confirm, collect-method-$m, refund-$m, sale-customer-address, sale-summary
  callbacks: onChanged x3, onPressed x4, onTap x5
  opens: openSaleSheet x1
  data calls: repo.byId, repo.cancelSale, repo.collect, repo.fetchById
### lib/ui/screens/sales/sale_form_sheet.dart
  keys: discard-bill-confirm, discount-type-$t, items, line-below-cost, line-description, line-discount, line-edit-discount, line-edit-price, line-edit-save, line-price, line-quantity, pick-${d.id}, pick-brand-${b.isEmpty ? , pick-category-${c.isEmpty ? , pick-product-${p.id}, pick-product-search, pick-stock-search, sale, sale-add-line, sale-add-product, sale-add-stock, sale-bar-total, sale-bill-discount, sale-bill-discount-line, sale-bill-discount-remove, sale-complete, sale-discount-type, sale-down-$m, sale-down-method, sale-fill-exact, sale-finance-ref, sale-financed, sale-inter-state, sale-items, sale-keep-draft, sale-lines, sale-method, sale-method-$m, sale-next, sale-owed-yes, sale-paid, sale-points, sale-product-quantity, sale-quantity-add, sale-scan, sale-scan-row, sale-sold-by, sale-split, sale-split-$m, sale-step-$_step, sale-step-title-$_step, sale-summary, sale-wallet, saved-open
  callbacks: onChanged x7, onPressed x16, onTap x8
  routes: go /sales/${outcome.sale!.id}
  opens: confirmSheet x2, openSaleSheet x1
  data calls: repo.saveDraft
  tooltips: billDiscountRemove, changePrice, removeLine
### lib/ui/screens/sales/sale_list_screen.dart
  keys: sale-search, sales-owed, sales-tabs
  callbacks: onChanged x1, onRetry x1, onTap x3
  routes: go /sales/${sale.id}
  opens: openPage x1
### lib/ui/screens/scanner/scanner_screen.dart
  keys: scan-camera, scan-code, scan-go, scan-intake-purchase, scan-intake-service, scan-open
  callbacks: onPressed x6, onSubmitted x1
  routes: go /admin/labels, go /inventory/second-hand$_query, go /service$_query
  data calls: repo.byNumber, repo.fetch
### lib/ui/screens/search/search_screen.dart
  keys: $prefix-${hit.kind.name}-${hit.id}, global-search, page-$route, recent-clear, recent-list
  callbacks: onChanged x1, onPressed x2, onTap x2
  opens: openPage x2
  tooltips: clear
### lib/ui/screens/second_hand/locked_phone.dart
  keys: locked-again, locked-card, locked-card-again, locked-carry-on, locked-dont-buy, locked-see, locked-sheet
  callbacks: onPressed x5
### lib/ui/screens/second_hand/owed_to_sellers_screen.dart
  keys: owed-phone-${d.id}, owed-seller-${due.key}, owed-sellers-no-match, owed-sellers-none, owed-sellers-search, owed-sellers-total
  callbacks: onChanged x1, onTap x1
  routes: push /inventory/second-hand/${d.id}
### lib/ui/screens/second_hand/purchase_drafts.dart
  opens: openPurchaseSheet x1
### lib/ui/screens/second_hand/second_hand_detail_screen.dart
  keys: batch-${d.id}, batch-add, batch-card, bench-card, declaration-card, declaration-signature, device-hero, device-summary, owed-to-seller, pay-seller-amount, pay-seller-save, phone-actions, phone-more, repair-done-cost, repair-done-cost-now, repair-done-from-job, repair-done-price, repair-done-profit, repair-done-save, repair-done-what, sold-before, sold-how, sold-how-$m, sold-price
  callbacks: onChanged x4, onPressed x7, onTap x12
  routes: go /service/${job.id}
  opens: openPage x2, openPurchaseSheet x2, openSaleSheet x1
  data calls: repo.addSellerPayment, repo.byId, repo.fetchById, repo.markSold, repo.save, repo.setRepairing
### lib/ui/screens/second_hand/second_hand_form_sheet.dart
  keys: $field-not-sure, $prefix-${keys[i]}, $prefix-${keys[i]}-remove, $prefix-${keys[i]}-retake, $prefix-${keys[i]}-uploading, $prefix-batch, add-customer, add-extra-id, change-seller, check-${item.key}-${passed ? , cost-add, cost-amount, cost-list, cost-total, cost-what, customer-${c.id}, customer-${matches[i].id}, declaration-agreed, declaration-id-checked, declaration-more, edit-seller, extra-id-$i-$t, extra-id-remove-$i, extra-id-type-$i, grade-$g, idcard-from-earlier, idcard-front, laptop-says-$key, more-$step, name, new-customer-name, new-customer-phone, new-customer-save, photo-front, photos, price-history, purchase-$fieldKey, purchase-$key, purchase-$rule, purchase-${widget.fieldKey}, purchase-add-cost, purchase-add-repair, purchase-balance, purchase-batch-banner, purchase-cameIn, purchase-date, purchase-grade, purchase-laptop-fills, purchase-pay-method, purchase-profit, purchase-resumed, purchase-save-another, purchase-sellerSearch, purchase-start-fresh, repair-add, repair-amount, repair-description, repairs, saved-open, second_hand, seller-card, seller-sold-before, sellerIdVerified, signature-pad, step-body-$_step, switch-note, wizard-next
  callbacks: onChanged x20, onPressed x23, onSave x1, onSelected x1, onTap x12, onToggle x5
  routes: go /inventory/second-hand/${stored.id}
  opens: openCustomerSheet x1, openPurchaseSheet x1
  data calls: repo.save
  tooltips: cancel, remove
### lib/ui/screens/second_hand/second_hand_list_screen.dart
  keys: mobiles-search, mobiles-summary, mobiles-tabs, stock-grade-${device.id}, stock-tab-${t.name}, stock-thumb-${device.id}
  callbacks: onChanged x1, onRetry x1, onTap x3
  routes: go /inventory/second-hand/${device.id}
  opens: openPurchaseSheet x1
### lib/ui/screens/second_hand/send_stock_to_repair.dart
  callbacks: onPressed x1
  routes: go /service/${job.id}
### lib/ui/screens/second_hand/send_to_repair_sheet.dart
  keys: stock-send, stock-technician
  callbacks: onChanged x1, onPressed x1
### lib/ui/screens/service/hand_over_page.dart
  keys: form-close, handover-${e.key}, handover-change-$m, handover-change-method, handover-confirm, handover-count, handover-credit, handover-discount, handover-discount-line, handover-discount-money, handover-discount-remove, handover-give-back, handover-left-due, handover-method, handover-outside, handover-paid-now, handover-pay-$m, handover-price, handover-profit, handover-raw, handover-tick-all, handover-to-collect, handover-wallet, handover-wallet-money
  callbacks: onChanged x8, onPressed x5
  data calls: repo.byId, repo.complete, repo.setCheck, repo.setCosts, repo.setFinalPrice
  tooltips: handOverDiscountRemove
### lib/ui/screens/service/intake_parts.dart
  keys: earlier-again-${o.id}, earlier-job-${o.id}, earlier-repairs, earlier-repairs-see, intake-$c, intake-change, intake-picked-$c, repair-fold-$name
  callbacks: onPressed x3, onSelected x1, onTap x3
### lib/ui/screens/service/laptop_check.dart
  keys: intake-who, intake-who-change, laptop-again, laptop-carry-on, laptop-close, laptop-code, laptop-sheet-${stage.name}, laptop-skip, laptop-strip-asking, laptop-strip-checking, laptop-strip-code, laptop-strip-expired, laptop-strip-not-read, laptop-strip-read, still-keep, still-type, still-wait
  callbacks: onPressed x11
### lib/ui/screens/service/missing_details.dart
  keys: add-fault, fault-price, fault-save, fill-code, fill-imei, fill-model, fill-pattern, fill-save, found-after, missing-details, missing-details-add, ready-anyway, ready-laptop, ready-type-in
  callbacks: onPressed x10, onToggle x1
  data calls: repo.save
### lib/ui/screens/service/outside_labour_screen.dart
  keys: outside-job-${order.id}, outside-none, outside-older-failed, outside-pay-${order.id}, outside-pay-all-${balance.name}, outside-person-${balance.name}, outside-total
  callbacks: onPressed x2, onTap x1
  routes: push /service/${order.id}
  data calls: repo.fetchOutsideLabourJobs, repo.payOutsideLabour
### lib/ui/screens/service/repair_drafts.dart
  opens: openServiceSheet x1
### lib/ui/screens/service/service_detail_screen.dart
  keys: buy-phone-open-stock, charge-amount, collect-due-$m, collect-due-amount, collect-due-method, collect-due-save, costs-outside, costs-raw, costs-save, handover-card, lock-card, lock-pattern, lock-show, lock-value, open-stock-phone-card, outside-pay-amount, outside-pay-method, outside-pay-method-$m, outside-pay-save, outside-person-picked, part-${p.id}, part-category-${c.isEmpty ? , part-search, pay-$m, remove-part-$i, remove-part-confirm, repair-actions, repair-customer-address, repair-edit-costs, repair-hero, repair-history, repair-money, repair-more, repair-pay-outside, repair-status, repair-summary, return-advance, return-confirm, return-reason, return-refund-$m, return-refund-method, stock-phone-card, technician-card, technician-change, track-$step, visit-${o.id}, visit-add, visit-card
  callbacks: onChanged x8, onPressed x14, onTap x25
  routes: push /inventory/second-hand/${inStock.id}
  opens: confirmSheet x1, openPage x4, openPurchaseSheet x1, openServiceSheet x2
  data calls: repo.byId, repo.collectDue, repo.fetchById, repo.markReturned, repo.payOutsideLabour, repo.removePart, repo.save, repo.setCosts, repo.setFinalPrice
### lib/ui/screens/service/service_form_sheet.dart
  keys: advance-$m, complaints, costs, intake-untested, laptop-says-$key, model-not-sure, old-photos-keep, old-photos-line, old-photos-replace, pattern-open, promise-$n, receivedAt, repair-again-banner, repair-next, repair-step-$_step, repair-step-title-$_step, saved-open, service, service-$key, service-complaintFind, service-condition, service-leftToPay, service-lockType, service-profit, service-save, service-save-another, service-save-print, service-technician, service-visit-banner, warranty-hit
  callbacks: onChanged x3, onPressed x10, onTap x1, onToggle x5
  routes: go /service/${stored.id}
  opens: openServiceSheet x1
  data calls: repo.save, repo.setCosts
### lib/ui/screens/service/service_list_screen.dart
  keys: order-${order.id}, order-grip-${order.id}, order-late-${order.id}, repairs-summary, repairs-tabs, repairs-tabs-help, service-search, service-tab-$tab
  callbacks: onChanged x1, onRetry x1, onTap x2
  routes: go /service/${order.id}
  opens: openServiceSheet x1
### lib/ui/screens/service/technician_picker.dart
### lib/ui/screens/settings/print_designs.dart
  keys: design-colour-${rgb.toRadixString(16)}, design-margin-${m.name}, design-pick-$i, design-preview, design-reset, design-sample, design-top-${h.name}, design-zoom-$i, paper-${d.name}
  callbacks: onChanged x1, onPressed x4, onTap x3
  tooltips: previewButton
### lib/ui/screens/settings/print_details_section.dart
  keys: print-$key, print-$key-standard, print-logo-camera, print-logo-gallery, print-logo-preview, print-logo-remove, print-preview, print-save, print-watermark-on
  callbacks: onChanged x1, onPressed x6
  data calls: _repo.loadLogo, _repo.setLogo, _repo.setPrintDetails
### lib/ui/screens/settings/settings_screen.dart
  keys: ${widget.fieldKey}-go, checklist-${values[i]}, checklist-down-${values[i]}, checklist-remove-${values[i]}, checklist-up-${values[i]}, choose-printer, discount-${e.key}, discount-add, discount-name, discount-percent, discount-save, gst-$r, label-gap, label-print-language, notif-allow, notif-exact, notif-open-settings, notif-test-alarm, notif-test-now, notification-check, option-${widget.kindKey}-$v, print-test-label, public-web-address, push-check, push-phone, push-server, reminders-alarms, reminders-at-$m, reminders-on, reminders-time, remove-${widget.kindKey}-$v, rename-${widget.kindKey}-$v, rename-field, rename-save, reward-every, reward-example, reward-points, reward-save, reward-value, save-public-web-address, search-${widget.kindKey}, settings-${page.name}, settings-build, settings-search, settings-search-clear, settings-search-none, settings-setup, settings-tour, shop-$key, shop-save, sounds-on, staff-see-costs, warranty-$d
  callbacks: onChanged x14, onPressed x23, onRetry x3, onSubmitted x2, onTap x7
  routes: go /admin/settings/${page.name}, go /admin/settings/models/${Uri.encodeComponent(b)}, go /dashboard
  opens: confirmSheet x1
  data calls: repo.addModel, repo.addOption, repo.moveChecklistItem, repo.removeModel, repo.removeOption, repo.setChecklist, repo.setDiscountTypes, repo.setLanguage, repo.setPublicWebAddress
  tooltips: moveDown, moveUp, remove, setRename
### lib/ui/screens/settings/sticker_editor.dart
  keys: $keyPrefix-$n, stk-add, stk-add-$key, stk-bar, stk-bigger, stk-bold, stk-canvas, stk-center, stk-copy, stk-delete, stk-details, stk-edit-words, stk-gestures, stk-h, stk-layers, stk-left, stk-line-${across ? , stk-redo, stk-right, stk-save, stk-scroll, stk-show-${i.id}, stk-size-${_mm(s.$1)}x${_mm(s.$2)}, stk-size-other, stk-smaller, stk-test, stk-undo, stk-undo-all, stk-unsaved, stk-w, stk-words
  callbacks: onChanged x1, onPressed x12, onTap x9
  routes: push /admin/settings/printing
  opens: confirmSheet x2
  tooltips: stkRedo, stkUndo
### lib/ui/screens/settings/sticker_kinds.dart
  keys: stk-kind-${use.name}, stk-kinds
  callbacks: onTap x1
### lib/ui/screens/shops/cannot_reach_screen.dart
  keys: cannot-reach-retry, cannot-reach-signout, cannot-reach-title
  callbacks: onPressed x2
### lib/ui/screens/shops/create_shop_screen.dart
  keys: setup-delete-account, shop-$rule, shop-create, shop-gstin, shop-name, shop-phone
  callbacks: onChanged x4, onPressed x3
  opens: openDeleteAccountSheet x1
### lib/ui/screens/shops/staff_screen.dart
  keys: former-${f.uid}, former-staff-title, invite-pay-title, invite-role-help, invite-save, invite-sub-${invite.email}, member-actions-${member.uid}, member-pay, member-pay-${member.uid}, member-remove, member-role-${role.name}, staff-invite, staff-no-match, staff-roles-card, staff-search, withdraw-confirm
  callbacks: onChanged x3, onPressed x5, onTap x4
  routes: push /attendance/${f.uid}
  opens: confirmSheet x3
  data calls: repo.load
  tooltips: memberActionsFor, withdraw
### lib/ui/screens/suppliers/supplier_detail_screen.dart
  keys: supplier-new-purchase, supplier-numbers, supplier-purchase-no-match, supplier-purchase-search, supplier-purchases, supplier-summary
  callbacks: onChanged x1, onPressed x1, onTap x1
  opens: openPage x1
### lib/ui/screens/suppliers/suppliers_screen.dart
  keys: pay-amount, pay-method, pay-method-$m, pay-save, purchase-${p.id}, purchase-amount, purchase-invoice, purchase-method, purchase-method-$m, purchase-paid, purchase-pay, purchase-product-picked, purchase-quantity, purchase-save, purchase-selling, purchase-supplier-picked, supplier-${balance.name}, supplier-no-match, supplier-open-${balance.name}, supplier-search, suppliers-new, suppliers-none, suppliers-total
  callbacks: onChanged x6, onPressed x5, onTap x3
  data calls: repo.add, repo.byId, repo.newId, repo.pay
### lib/ui/screens/tasks/task_form_sheet.dart
  keys: form-close, task, task-assign, task-assign-$uid, task-delete, task-delete-confirm, task-description, task-due, task-frequency-${f.name}, task-priority-${p.name}, task-save, task-title
  callbacks: onChanged x1, onPressed x4
  opens: confirmSheet x1, openTaskSheet x1
  data calls: repo.delete, repo.newId, repo.save
  tooltips: taskDelete
### lib/ui/screens/tasks/task_list_screen.dart
  keys: task-${task.id}, task-done-${task.id}, task-search, task-staff-${uid ?? , task-staff-filter, task-tab-${t.name}, task-undo-${task.id}, tasks-new
  callbacks: onChanged x2, onPressed x4, onSelected x1, onTap x1
  opens: openTaskSheet x2
  data calls: repo.tick, repo.untick
### lib/ui/shell/action_dial.dart
  keys: dock-plus-${direct.name}, home-actions, mobiles-buy, repairs-new, sales-new
  callbacks: onTap x6
  opens: openEnquirySheet x1
  tooltips: homeCloseMenu, homeStartNew
### lib/ui/shell/app_shell.dart
  keys: ask-name, ask-name-save, nav-${dest.path}, nav-bar, nav-more, offline-banner, page-tour, status-bar-strip
  callbacks: onChanged x1, onPressed x4, onTap x2
  routes: go /dashboard
  tooltips: tabMore, tourThisPage
### lib/ui/shell/app_shortcuts.dart
  routes: go /inventory/second-hand, go /sales, go /scanner, go /service
  opens: openPurchaseSheet x1, openSaleSheet x1, openServiceSheet x1
### lib/ui/shell/bar_hider.dart
  keys: side-tab
  callbacks: onTap x1
### lib/ui/shell/keyboard_release.dart
  callbacks: onTap x1
### lib/ui/shell/more_screen.dart
  keys: delete-account, delete-account-confirm, delete-account-google, delete-account-password, delete-alone-warning, logout-confirm, more-${item.path}, more-logout, more-tours
  callbacks: onChanged x1, onPressed x3, onTap x4
  opens: confirmSheet x1, openDeleteAccountSheet x2, openPage x1
### lib/ui/shell/page_intro.dart
  keys: page-intro-${widget.location}, page-intro-close, page-intro-open
  callbacks: onPressed x2
  tooltips: setWhatIsThis
### lib/ui/shell/phone_read_notice.dart
  keys: phone-read-notice, phone-read-open
  callbacks: onPressed x1
### lib/ui/shell/reminder_scheduler.dart
### lib/ui/shell/shop_widget_sync.dart
### lib/ui/widgets/address_fields.dart
  keys: $k-city, $k-line, $k-pincode
  callbacks: onChanged x3
### lib/ui/widgets/barcode_scan.dart
  callbacks: onPressed x2
  tooltips: cancel, scanTorch
### lib/ui/widgets/busy.dart
  keys: busy, busy-cancel
  callbacks: onPressed x1
### lib/ui/widgets/busy_button.dart
  callbacks: onPressed x3
### lib/ui/widgets/contact_buttons.dart
  keys: contact-call, contact-whatsapp, swipe-${widget.id}, thank-you-send
  callbacks: onPressed x4
### lib/ui/widgets/customer_picker.dart
  keys: $k-add-customer, $k-customer-card, $k-customer-change, $k-customer-edit, $k-customer-more, $k-customerName, $k-customerPhone, $k-customerSearch, $k-new-cancel, $k-new-name, $k-new-phone, $k-new-save, customer-${c.id}
  callbacks: onPressed x6, onSave x1, onSelected x1, onTap x1
  opens: openCustomerSheet x1
  tooltips: cancel
### lib/ui/widgets/customer_search_field.dart
  keys: customer-${c.id}
  callbacks: onSelected x1
### lib/ui/widgets/date_sheet.dart
  keys: $fieldKey-clear, $fieldKey-day, $fieldKey-time, date-$key, date-calendar, date-done, date-words, time-$h, time-done, time-error, time-now, time-wheel, time-words
  callbacks: onPressed x5, onTap x3
### lib/ui/widgets/detail_layout.dart
  callbacks: onTap x2
### lib/ui/widgets/discard_guard.dart
  keys: discard-confirm, leave-confirm
  opens: confirmSheet x2
### lib/ui/widgets/discount_sheet.dart
  keys: bill-discount-${p ? , bill-discount-amount, bill-discount-kind, bill-discount-new-total, bill-discount-save, bill-discount-why
  callbacks: onChanged x2, onPressed x1
### lib/ui/widgets/empty_state.dart
  callbacks: onPressed x1
### lib/ui/widgets/fading_scroll.dart
  keys: fading-scroll-hint
### lib/ui/widgets/field_help.dart
  callbacks: onPressed x1, onTap x2
  tooltips: helpWhatIsThis
### lib/ui/widgets/form_steps.dart
  keys: form-close, form-grab-bar, step-$i
  callbacks: onPressed x1, onTap x2
### lib/ui/widgets/id_details_editor.dart
  keys: $k-id-detail-$i, $k-id-details, $k-id-details-remove, $k-id-details-saved-to
  callbacks: onChanged x1, onPressed x1
  tooltips: idDetailsRemove
### lib/ui/widgets/id_proof_field.dart
  keys: $k-scan, $k-scan-$key, $k-scan-cancel, $k-scan-number, $k-scan-saved-to, $k-scan-use, $k-type-$t, ${widget.keyPrefix}-scan-discard, ${widget.keyPrefix}-scan-go, ${widget.keyPrefix}-scan-skip
  callbacks: onChanged x1, onPressed x5
  opens: confirmSheet x1
### lib/ui/widgets/imei_scan.dart
  keys: imei-choice-$c, imei-scan, imei-slot-1, imei-slot-2, imei-torch, read-text, serial-choice-$c, serial-scan
  callbacks: onPressed x11
  tooltips: cancel, imeiScanTitle, scanTorch, serialScanTitle
### lib/ui/widgets/imei_scan_card.dart
  keys: imei-scan-top, imei-top-card, imei-top-digit, imei-top-number, imei-top-result, imei-top-use
  callbacks: onPressed x2
### lib/ui/widgets/input_sheet.dart
  keys: confirm-no, confirm-yes, message-ok, message-sheet, sheet-close
  callbacks: onPressed x4, onTap x2
  opens: confirmSheet x1
### lib/ui/widgets/issue_picker.dart
  keys: ${widget.keyPrefix}-find
  callbacks: onChanged x1, onToggle x1
### lib/ui/widgets/kept_drafts.dart
  keys: ${kind.name}-draft-$index, ${kind.name}-draft-laptop-$index, ${kind.name}-drafts, ${kind.name}-drafts-back, ${kind.name}-drafts-page, confirm-no, discard-confirm, draft-keep
  callbacks: onPressed x4, onTap x3
### lib/ui/widgets/language_picker.dart
  keys: language-${codeOf(language)}
  callbacks: onChanged x1
### lib/ui/widgets/loading.dart
  keys: loading
### lib/ui/widgets/money_calculator.dart
  keys: calc-back, calc-clear, calc-key-${_keyName(k)}, calc-sum, calc-total, calc-use
  callbacks: onPressed x5
### lib/ui/widgets/money_ledger.dart
  keys: ledger-$title, ledger-remaining-$title, ledger-total-$title
### lib/ui/widgets/more_sheet.dart
  keys: page-more
  callbacks: onPressed x4, onTap x1
### lib/ui/widgets/new_option.dart
  keys: new-value, new-value-save, similar-add-new, similar-cancel, similar-title, similar-use-$c
  callbacks: onPressed x4, onSubmitted x1
### lib/ui/widgets/pattern_lock.dart
  keys: pattern-clear, pattern-done, pattern-lock, pattern-order
  callbacks: onChanged x1, onPressed x2
### lib/ui/widgets/photo_progress.dart
  keys: photo-percent
### lib/ui/widgets/photo_strip.dart
  keys: ${(widget.key as ValueKey<String>?)?.value}-remove, ${widget.keyPrefix}-$i, ${widget.keyPrefix}-${n.name}, ${widget.keyPrefix}-${n.name}-empty, ${widget.keyPrefix}-empty-$i, ${widget.keyPrefix}-strip, ${widget.keyPrefix}-uploading, photo-batch, photo-choose, photo-take
  callbacks: onPressed x2, onTap x5
### lib/ui/widgets/photo_viewer.dart
  keys: photo-close, photo-details, photo-details-toggle, photo-viewer, photo-zoom
  callbacks: onPressed x2
  tooltips: photoDetails
### lib/ui/widgets/print_errors.dart
### lib/ui/widgets/remove_record.dart
  keys: record-remove-confirm
  callbacks: onTap x2
  opens: confirmSheet x1
### lib/ui/widgets/root_messenger.dart
### lib/ui/widgets/save_guard.dart
### lib/ui/widgets/shop_picture.dart
  keys: picture-${widget.picture.name}
### lib/ui/widgets/shop_ui.dart
  keys: create-$prefix, new-$prefix, option-$prefix-$v, search-clear
  callbacks: onChanged x1, onPressed x8, onSelected x3, onTap x5
### lib/ui/widgets/shots_camera.dart
  keys: guide-$_at, shots-close, shots-failed, shots-guide-words, shots-next, shots-skip, shots-skipped, shots-take, shots-taken
  callbacks: onPressed x2, onTap x1
### lib/ui/widgets/signature_pad.dart
  keys: signature-clear, signature-done, signature-full-pad, signature-fullscreen, signature-pad
  callbacks: onPressed x4, onTap x1
### lib/ui/widgets/smart_autocomplete.dart
  keys: create-${widget.fieldKey}
  callbacks: onTap x4
### lib/ui/widgets/supplier_message.dart
  keys: supplier-number, supplier-number-save
  callbacks: onChanged x1, onPressed x1, onSubmitted x1
### lib/ui/widgets/tab_header.dart
  keys: nav-more, page-tour, search-clear, tab-scan
  callbacks: onChanged x1, onPressed x1, onTap x5
  routes: go /scanner
  tooltips: tabMore, tourThisPage
