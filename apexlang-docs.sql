-- Run once as the data owner to prepare the optional document search exercise.
-- Fictional, shared excerpts for the workshop.
CREATE VIEW lab_doc_common_v (title, version_label, section_no, section_title, excerpt) AS
SELECT '月次点検規程', '1.0', 1, '集計条件', '当月と前年同月で、対象店舗と集計対象の日付をそろえる。' FROM dual
UNION ALL
SELECT '月次点検規程', '1.0', 2, '部数が減ったときの確認', '休止日と訂正伝票を確認し、部数が減った理由を点検記録に残す。' FROM dual
UNION ALL
SELECT '月次点検規程', '1.0', 3, '点検記録の保存', '対象月、担当者、確認した資料の名前を点検記録に記入する。' FROM dual
WITH READ ONLY;
