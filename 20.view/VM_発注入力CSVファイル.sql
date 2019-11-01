--*************************************************************
--****** オブジェクト : ビュー [VM_発注入力CSVファイル]
--****** 更新履歴     : Rev 12.05.25 新規作成 by 田坂
--****** 更新履歴     : Rev 12.07.02 未来の新単価は見ないように修正 by 田坂
--****** 更新履歴     : Rev 12.07.12 レスポンス改善(取扱開始日を条件から外す) by 田坂
--*************************************************************
if exists (select * from sysobjects where id = object_id('VM_発注入力CSVファイル') and sysstat & 0xf = 2)
	drop view VM_発注入力CSVファイル
GO

CREATE VIEW [dbo].[VM_発注入力CSVファイル] AS
SELECT
      M_業態ｵｰﾀﾞﾌﾞｯｸ.企業CD
    , M_店舗.店舗CD
    , ISNULL(M_部門.部門CD, 0) AS 部門CD
    , 0                        AS 科目CD
    , '[' + M_業態ｵｰﾀﾞﾌﾞｯｸ.食材CD + ']' AS 食材CD
    , ''                       AS 発注数量
    , ''                       AS 納品日
    , VM_店舗使用食材単価一覧.企業食材名称 + CASE VM_店舗使用食材単価一覧.規格 
        WHEN '' THEN '' 
        ELSE '【' + VM_店舗使用食材単価一覧.規格 + '】' 
        END                    AS 食材名称
    , TMP_発注単位.単位名称 AS 発注単位
    , VM_店舗使用食材単価一覧.発注入数
    , VM_店舗使用食材単価一覧.店舗売価
    , TMP_単価単位.単位名称 AS 単価単位
    , M_業態ｵｰﾀﾞﾌﾞｯｸ.発注分類CD
    , M_業態ｵｰﾀﾞﾌﾞｯｸ.優先順位
    , VM_店舗使用食材単価一覧.大分類CD
    , 0 AS 発注分類区分 
FROM
    M_業態ｵｰﾀﾞﾌﾞｯｸ 
    LEFT JOIN M_店舗 
        ON M_業態ｵｰﾀﾞﾌﾞｯｸ.企業CD = M_店舗.企業CD 
        AND M_業態ｵｰﾀﾞﾌﾞｯｸ.業態CD = M_店舗.業態CD 
    LEFT JOIN M_部門 
        ON M_店舗.企業CD = M_部門.企業CD 
        AND M_店舗.店舗CD = M_部門.店舗CD 
    INNER JOIN VM_店舗使用食材単価一覧 
        ON M_業態ｵｰﾀﾞﾌﾞｯｸ.企業CD = VM_店舗使用食材単価一覧.企業CD 
        AND M_店舗.店舗CD = VM_店舗使用食材単価一覧.店舗CD 
        AND M_業態ｵｰﾀﾞﾌﾞｯｸ.食材CD = VM_店舗使用食材単価一覧.企業食材CD 
        AND VM_店舗使用食材単価一覧.開始日 <= CONVERT(VARCHAR, GETDATE(), 111) 
        AND VM_店舗使用食材単価一覧.終了日 > CONVERT(VARCHAR, GETDATE(), 111)
--        AND VM_店舗使用食材単価一覧.取扱開始日 <= CONVERT(VARCHAR, GETDATE(), 111) 
        AND VM_店舗使用食材単価一覧.取扱終了日 >= CONVERT(VARCHAR, GETDATE(), 111)
    LEFT JOIN M_単位 AS TMP_発注単位
        ON VM_店舗使用食材単価一覧.発注単位 = TMP_発注単位.単位CD
    LEFT JOIN M_単位 AS TMP_単価単位
        ON VM_店舗使用食材単価一覧.単価単位 = TMP_単価単位.単位CD
UNION
SELECT
      M_ｵｰﾀﾞﾌﾞｯｸ.企業CD
    , M_店舗.店舗CD
    , ISNULL(M_部門.部門CD, 0) AS 部門CD
    , 0                        AS 科目CD
    , '[' + M_ｵｰﾀﾞﾌﾞｯｸ.食材CD + ']' AS 食材CD
    , ''                       AS 発注数量
    , ''                       AS 納品日
    , VM_店舗使用食材単価一覧.企業食材名称 + CASE VM_店舗使用食材単価一覧.規格 
        WHEN '' THEN '' 
        ELSE '【' + VM_店舗使用食材単価一覧.規格 + '】' 
        END                    AS 食材名称
    , TMP_発注単位.単位名称 AS 発注単位 
    , VM_店舗使用食材単価一覧.発注入数
    , VM_店舗使用食材単価一覧.店舗売価
    , TMP_単価単位.単位名称 AS 単価単位
    , M_ｵｰﾀﾞﾌﾞｯｸ.発注分類CD
    , M_ｵｰﾀﾞﾌﾞｯｸ.優先順位
    , VM_店舗使用食材単価一覧.大分類CD
    , 1 AS 発注分類区分 
FROM
    M_ｵｰﾀﾞﾌﾞｯｸ 
    LEFT JOIN M_店舗 
        ON M_ｵｰﾀﾞﾌﾞｯｸ.企業CD = M_店舗.企業CD 
        AND M_ｵｰﾀﾞﾌﾞｯｸ.店舗CD = M_店舗.店舗CD 
    LEFT JOIN M_部門 
        ON M_店舗.企業CD = M_部門.企業CD 
        AND M_店舗.店舗CD = M_部門.店舗CD 
    INNER JOIN VM_店舗使用食材単価一覧 
        ON M_ｵｰﾀﾞﾌﾞｯｸ.企業CD = VM_店舗使用食材単価一覧.企業CD 
        AND M_店舗.店舗CD = VM_店舗使用食材単価一覧.店舗CD 
        AND M_ｵｰﾀﾞﾌﾞｯｸ.食材CD = VM_店舗使用食材単価一覧.企業食材CD 
        AND VM_店舗使用食材単価一覧.開始日 <= CONVERT(VARCHAR, GETDATE(), 111) 
        AND VM_店舗使用食材単価一覧.終了日 > CONVERT(VARCHAR, GETDATE(), 111)
--        AND VM_店舗使用食材単価一覧.取扱開始日 <= CONVERT(VARCHAR, GETDATE(), 111) 
        AND VM_店舗使用食材単価一覧.取扱終了日 >= CONVERT(VARCHAR, GETDATE(), 111)
    LEFT JOIN M_単位 AS TMP_発注単位
        ON VM_店舗使用食材単価一覧.発注単位 = TMP_発注単位.単位CD
    LEFT JOIN M_単位 AS TMP_単価単位
        ON VM_店舗使用食材単価一覧.単価単位 = TMP_単価単位.単位CD

GO


