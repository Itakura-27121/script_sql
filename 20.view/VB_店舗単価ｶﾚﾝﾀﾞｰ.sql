--*************************************************************
--****** オブジェクト : ビュー [toho].[VB_店舗単価ｶﾚﾝﾀﾞｰ]
--****** 更新履歴 　　: Revision 1.0.0 2002/02/13 新規作成 Tashiro.
--*************************************************************
if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[VB_店舗単価ｶﾚﾝﾀﾞｰ]') and OBJECTPROPERTY(id, N'IsView') = 1)
drop view [dbo].[VB_店舗単価ｶﾚﾝﾀﾞｰ]
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE VIEW VB_店舗単価ｶﾚﾝﾀﾞｰ

AS


SELECT
     B_単価ｶﾚﾝﾀﾞｰa.企業CD
    ,B_単価ｶﾚﾝﾀﾞｰa.業態CD
    ,B_単価ｶﾚﾝﾀﾞｰa.年月日
    ,B_単価ｶﾚﾝﾀﾞｰa.店舗CD
    ,B_単価ｶﾚﾝﾀﾞｰa.ﾊﾟﾀｰﾝCD
FROM
    (SELECT B_単価ｶﾚﾝﾀﾞｰ.企業CD,B_単価ｶﾚﾝﾀﾞｰ.業態CD
     ,B_単価ｶﾚﾝﾀﾞｰ.年月日,M_店舗.店舗CD,B_単価ｶﾚﾝﾀﾞｰ.ﾊﾟﾀｰﾝCD
     FROM B_単価ｶﾚﾝﾀﾞｰ INNER JOIN M_店舗
     ON (B_単価ｶﾚﾝﾀﾞｰ.企業CD = M_店舗.企業CD
     AND B_単価ｶﾚﾝﾀﾞｰ.業態CD = M_店舗.業態CD)
     WHERE B_単価ｶﾚﾝﾀﾞｰ.店舗CD = 0) AS B_単価ｶﾚﾝﾀﾞｰa
    LEFT JOIN B_単価ｶﾚﾝﾀﾞｰ AS B_単価ｶﾚﾝﾀﾞｰb
    ON (B_単価ｶﾚﾝﾀﾞｰa.企業CD = B_単価ｶﾚﾝﾀﾞｰb.企業CD
    AND B_単価ｶﾚﾝﾀﾞｰa.業態CD = B_単価ｶﾚﾝﾀﾞｰb.業態CD
    AND B_単価ｶﾚﾝﾀﾞｰa.年月日 = B_単価ｶﾚﾝﾀﾞｰb.年月日
    AND B_単価ｶﾚﾝﾀﾞｰa.店舗CD = B_単価ｶﾚﾝﾀﾞｰb.店舗CD)
WHERE
    B_単価ｶﾚﾝﾀﾞｰb.企業CD IS NULL

UNION

SELECT
     企業CD
    ,業態CD
    ,年月日
    ,店舗CD
    ,ﾊﾟﾀｰﾝCD
FROM
    B_単価ｶﾚﾝﾀﾞｰ

