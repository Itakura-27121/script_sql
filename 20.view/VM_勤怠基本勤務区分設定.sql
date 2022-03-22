if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[VM_勤怠基本勤務区分設定]') and OBJECTPROPERTY(id, N'IsView') = 1)
drop view [dbo].[VM_勤怠基本勤務区分設定]
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
--*************************************************************
--****** オブジェクト : ビュー [VM_勤怠基本勤務区分設定]
--****** 更新履歴     : Rev 11.12.19 新規作成 by 鈴木
--****** 更新履歴     : Rev 22.3.22  No.243 勤怠シフトアプリの開発 by 松尾
--*************************************************************

CREATE VIEW VM_勤怠基本勤務区分設定

AS

SELECT M_店舗.企業CD
     , M_店舗.店舗CD
     , M_勤怠基本勤務区分設定.区分
     , M_勤怠基本勤務区分設定.名称
     , M_勤怠基本勤務区分設定.種別
     , M_勤怠基本勤務区分設定.略称
  FROM M_店舗
     , M_勤怠基本勤務区分設定
 WHERE M_勤怠基本勤務区分設定.区分 <= 6
 UNION ALL
SELECT M_店舗.企業CD
     , M_店舗.店舗CD
     , M_勤怠基本勤務区分設定.区分
     , M_勤怠基本勤務区分設定.名称
     , M_勤怠基本勤務区分設定.種別
     , M_勤怠基本勤務区分設定.略称
  FROM M_店舗
  LEFT JOIN
       M_企業修正
    ON M_店舗.FCｵｰﾅｰ企業CD = M_企業修正.企業CD
   AND M_企業修正.FC店舗設定 = 1
 INNER JOIN
       M_勤怠基本勤務区分設定
    ON IsNull(M_企業修正.企業CD, M_店舗.企業CD) = M_勤怠基本勤務区分設定.企業CD
   AND M_勤怠基本勤務区分設定.区分 >= 7

 GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO