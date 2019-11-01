if exists (select * from dbo.sysobjects where id = object_id(N'[PG_食材入出庫一覧取得]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
DROP PROCEDURE PG_食材入出庫一覧取得
GO

SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO

CREATE PROCEDURE PG_食材入出庫一覧取得
    @SQL1							varchar(8000)  		/* SQL */
   ,@SQL2							varchar(8000)		/* SQL */

AS
/*⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔
//  関数名　: PG_食材入出庫一覧取得
//  版数　　: 001
//  機能概要: 在庫Fより該当データを抽出する
//  引数　　: @SQL1					varchar(8000)  		/* SQL */ 		
//  　　　　: @SQL2					varchar(8000)  		/* SQL */ 		
//  戻り値　:
//  備考　　:
//  更新履歴: 2002/03/26    Rev 1.0.0 by 中本
//⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔*/

SET NoCount ON

/*------------------*/
/*       定義       */
/*------------------*/
DECLARE @SQL_insert		varchar(1000)

/*------------------*/
/*       処理       */
/*------------------*/

SET @SQL1 = REPLACE(@SQL1,'$','''')
SET @SQL2 = REPLACE(@SQL2,'$','''')

SET @SQL_insert = 'INSERT INTO WG_食材入出庫一覧 (' + 
				  'SESSIONID,作成日時,店舗CD,店舗名称,部門CD,部門名称,大分類CD,大分類名称,中分類CD,中分類名称,企業食材CD,企業食材名称,' + 
				  '単位名称,出庫単価,前月残数量,前月残金額,仕入入庫数,仕入入庫金額,移動入庫数,移動入庫金額,' + 
				  '売上出庫数,売上出庫金額,入力出庫数,入力出庫金額,移動出庫数,移動出庫金額,廃棄出庫数,廃棄出庫金額,' + 
				  '棚卸出庫数,当月残数量,当月残金額) '

EXECUTE(@SQL_insert + @SQL1 + @SQL2) 

IF @@error <> 0 RETURN @@error

RETURN 0
