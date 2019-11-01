
DROP PROCEDURE PS_企業食材検索
GO

--CREATE PROCEDURE PS_企業食材検索
--			@apintKigyoCd			NUMERIC(8,0), 						--企業CD
--			@apintTenpoCd			NUMERIC(4,0),						--店舗CD
--			@apintSiireCd			NUMERIC(8,0),						--仕入先CD
--			@apintDaiFrom			NUMERIC(4,0),						--入力大分類CD FROM
--			@apintDaiTo				NUMERIC(4,0),						--入力大分類CD TO
--			@aplngSyoCdFrom			VARCHAR(13),						--入力企業食材CD FROM
--			@aplngSyoCdTo			VARCHAR(13),						--入力企業食材CD TO		
--			@apstrSyoNm				VARCHAR(50),						--入力企業食材名
--			@apstrDate				VARCHAR(10),						--新単価判断日付
--			@apstrShiireDate		VARCHAR(10)							--仕入先判断日付
--AS

/*⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔
//  関数名		: PS_企業食材検索
//  版数		: 001
//  機能概要	: 企業食材の検索
//  引数		: 
//  戻り値		:
//  備考		:
//  更新履歴　	: 2001/02/23 Ver 001 by 山村
//				: 2001/04/23 Ver 002 by 山村 単価の判断日付を仕入日に変更
//				: 2001/05/15 Ver 003 by 山村  食材CDのタイプ変更による修正
//				: 2001/12/13 Rev 1.3.0 by 山村  相場品対応
//				: 2001/02/07 Rev 1.4.0 by 山村  相場品対応
//				: 2003/02/25 Rev 1.4.1 by 山村  バグ修正
//				: 2005/08/09 Rev 5.8.9 by 山村  適用区分,元店舗単価追加
//				: 2006/03/15 Rev 6.3.15 by 山村  廃止
//⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔*/

--/*変更　Ver002　by 山村----s*/
--/*SET @apstrDate = REPLACE(@apstrDate,'/','')*/
--SET @apstrDate = REPLACE(@apstrShiireDate,'/','')
--/*-------------------------e*/
--
--SET @apstrShiireDate = REPLACE(@apstrShiireDate,'/','')
--
--/* VM_企業店舗食材からの抽出を行う */
--
--	SELECT	
--		VM_企業店舗食材.企業食材CD,
--		VM_企業店舗食材.企業食材名称,
--		"業者食材CD" = 
--		CASE
--			WHEN REPLACE(VM_企業店舗食材.新仕入先開始日,'/','') IS NULL OR  
--			     REPLACE(VM_企業店舗食材.新仕入先開始日,'/','') > @apstrShiireDate THEN 
--					VM_企業店舗食材.業者食材CD
--			WHEN REPLACE(VM_企業店舗食材.新仕入先開始日,'/','') <= @apstrShiireDate THEN 
--					VM_企業店舗食材.新業者食材CD
--		END,
--		"店舗単価"	=
--		CASE
--			WHEN REPLACE(VM_企業店舗食材.新仕入先開始日,'/','') IS NULL OR  
--			     REPLACE(VM_企業店舗食材.新仕入先開始日,'/','') > @apstrShiireDate THEN 
--					(CASE
--						WHEN REPLACE(VM_企業店舗食材.新単価開始日,'/','') IS NULL OR  
--						     REPLACE(VM_企業店舗食材.新単価開始日,'/','') > @apstrDate THEN VM_企業店舗食材.店舗旧売価
--						WHEN REPLACE(VM_企業店舗食材.新単価開始日,'/','') <= @apstrDate THEN VM_企業店舗食材.店舗新売価
--						ELSE 0
--					END)
--			WHEN REPLACE(VM_企業店舗食材.新仕入先開始日,'/','') <= @apstrShiireDate THEN 
--					(CASE
--						WHEN REPLACE(VM_企業店舗食材.新新単価開始日,'/','') IS NULL OR  
--						     REPLACE(VM_企業店舗食材.新新単価開始日,'/','') > @apstrDate THEN VM_企業店舗食材.新店舗旧売価
--						WHEN REPLACE(VM_企業店舗食材.新新単価開始日,'/','') <= @apstrDate THEN VM_企業店舗食材.新店舗新売価
--						ELSE 0
--					END)
--			ELSE 0
--		END,
--		"単価" =
--		CASE
--			WHEN REPLACE(VM_企業店舗食材.新仕入先開始日,'/','') IS NULL OR  
--			     REPLACE(VM_企業店舗食材.新仕入先開始日,'/','') > @apstrShiireDate THEN 
--					(CASE
--						WHEN REPLACE(VM_企業店舗食材.新単価開始日,'/','') IS NULL OR  
--						     REPLACE(VM_企業店舗食材.新単価開始日,'/','') > @apstrDate THEN VM_企業店舗食材.本部旧売価
--						WHEN REPLACE(VM_企業店舗食材.新単価開始日,'/','') <= @apstrDate THEN VM_企業店舗食材.本部新売価
--						ELSE 0
--					END)
--			WHEN REPLACE(VM_企業店舗食材.新仕入先開始日,'/','') <= @apstrShiireDate THEN 
--					(CASE
--						WHEN REPLACE(VM_企業店舗食材.新新単価開始日,'/','') IS NULL OR  
--						     REPLACE(VM_企業店舗食材.新新単価開始日,'/','') > @apstrDate THEN VM_企業店舗食材.新本部旧売価
--						WHEN REPLACE(VM_企業店舗食材.新新単価開始日,'/','') <= @apstrDate THEN VM_企業店舗食材.新本部新売価
--						ELSE 0
--					END)
--			ELSE 0
--		END,
--		VM_企業店舗食材.在庫単位名称,
--		VM_企業店舗食材.発注単位名称,
--		"消費税区分" = 
--		CASE
--			WHEN REPLACE(VM_企業店舗食材.新仕入先開始日,'/','') IS NULL OR  
--			     REPLACE(VM_企業店舗食材.新仕入先開始日,'/','') > @apstrShiireDate THEN 
--					VM_企業店舗食材.消費税区分
--			WHEN REPLACE(VM_企業店舗食材.新仕入先開始日,'/','') <= @apstrShiireDate THEN 
--					VM_企業店舗食材.新消費税区分
--		END,
--		"発注入数" = 
--		CASE
--			WHEN REPLACE(VM_企業店舗食材.新仕入先開始日,'/','') IS NULL OR  
--			     REPLACE(VM_企業店舗食材.新仕入先開始日,'/','') > @apstrShiireDate THEN 
--					VM_企業店舗食材.発注入数
--			WHEN REPLACE(VM_企業店舗食材.新仕入先開始日,'/','') <= @apstrShiireDate THEN 
--					VM_企業店舗食材.新発注入数
--		END,
--		"規格" = 
--		CASE
--			WHEN REPLACE(VM_企業店舗食材.新仕入先開始日,'/','') IS NULL OR  
--			     REPLACE(VM_企業店舗食材.新仕入先開始日,'/','') > @apstrShiireDate THEN 
--					VM_企業店舗食材.規格
--			WHEN REPLACE(VM_企業店舗食材.新仕入先開始日,'/','') <= @apstrShiireDate THEN 
--					VM_企業店舗食材.新規格
--		END,
--		"諸口区分" = 
--		CASE
--			WHEN REPLACE(VM_企業店舗食材.新仕入先開始日,'/','') IS NULL OR  
--			     REPLACE(VM_企業店舗食材.新仕入先開始日,'/','') > @apstrShiireDate THEN 
--					VM_企業店舗食材.諸口区分
--			WHEN REPLACE(VM_企業店舗食材.新仕入先開始日,'/','') <= @apstrShiireDate THEN 
--					VM_企業店舗食材.新諸口区分
--		END,
--		"相場品区分" = 
--		CASE
--			WHEN REPLACE(VM_企業店舗食材.新仕入先開始日,'/','') IS NULL OR  
--			     REPLACE(VM_企業店舗食材.新仕入先開始日,'/','') > @apstrShiireDate THEN 
--					VM_企業店舗食材.相場品区分
--			WHEN REPLACE(VM_企業店舗食材.新仕入先開始日,'/','') <= @apstrShiireDate THEN 
--					VM_企業店舗食材.新相場品区分
--		END,
--		"単価適用区分" =
--		CASE
--			WHEN REPLACE(VM_企業店舗食材.新仕入先開始日,'/','') IS NULL OR  
--			     REPLACE(VM_企業店舗食材.新仕入先開始日,'/','') > @apstrShiireDate THEN 
--					(CASE
--						WHEN REPLACE(VM_企業店舗食材.新単価開始日,'/','') IS NULL OR  
--						     REPLACE(VM_企業店舗食材.新単価開始日,'/','') > @apstrDate THEN VM_企業店舗食材.店舗旧単価適用区分
--						WHEN REPLACE(VM_企業店舗食材.新単価開始日,'/','') <= @apstrDate THEN VM_企業店舗食材.店舗新単価適用区分
--						ELSE 0
--					END)
--			WHEN REPLACE(VM_企業店舗食材.新仕入先開始日,'/','') <= @apstrShiireDate THEN 
--					(CASE
--						WHEN REPLACE(VM_企業店舗食材.新新単価開始日,'/','') IS NULL OR  
--						     REPLACE(VM_企業店舗食材.新新単価開始日,'/','') > @apstrDate THEN VM_企業店舗食材.新店舗旧単価適用区分
--						WHEN REPLACE(VM_企業店舗食材.新新単価開始日,'/','') <= @apstrDate THEN VM_企業店舗食材.新店舗新単価適用区分
--						ELSE 0
--					END)
--			ELSE 0
--		END,
--		"元店舗単価"	=
--		CASE
--			WHEN REPLACE(VM_企業店舗食材.新仕入先開始日,'/','') IS NULL OR  
--			     REPLACE(VM_企業店舗食材.新仕入先開始日,'/','') > @apstrShiireDate THEN 
--					(CASE
--						WHEN REPLACE(VM_企業店舗食材.新単価開始日,'/','') IS NULL OR  
--						     REPLACE(VM_企業店舗食材.新単価開始日,'/','') > @apstrDate THEN VM_企業店舗食材.元店舗旧売価
--						WHEN REPLACE(VM_企業店舗食材.新単価開始日,'/','') <= @apstrDate THEN VM_企業店舗食材.元店舗新売価
--						ELSE 0
--					END)
--			WHEN REPLACE(VM_企業店舗食材.新仕入先開始日,'/','') <= @apstrShiireDate THEN 
--					(CASE
--						WHEN REPLACE(VM_企業店舗食材.新新単価開始日,'/','') IS NULL OR  
--						     REPLACE(VM_企業店舗食材.新新単価開始日,'/','') > @apstrDate THEN VM_企業店舗食材.新元店舗旧売価
--						WHEN REPLACE(VM_企業店舗食材.新新単価開始日,'/','') <= @apstrDate THEN VM_企業店舗食材.新元店舗新売価
--						ELSE 0
--					END)
--			ELSE 0
--		END
--
--	FROM (SELECT	M_在庫単位.単位名称 AS 在庫単位名称,
--					M_発注単位.単位名称 AS 発注単位名称,
--					VM_企業店舗食材.*
--					FROM	VM_企業店舗食材 LEFT JOIN M_単位 AS M_在庫単位 ON
--							(CASE
--								WHEN REPLACE(VM_企業店舗食材.新仕入先開始日,'/','') IS NULL OR  
--			     				REPLACE(VM_企業店舗食材.新仕入先開始日,'/','') > @apstrShiireDate THEN	
--								VM_企業店舗食材.単価単位
--			     				WHEN REPLACE(VM_企業店舗食材.新仕入先開始日,'/','') <= @apstrShiireDate THEN	
--								VM_企業店舗食材.新単価単位 END) = M_在庫単位.単位CD
--							LEFT JOIN M_単位 AS M_発注単位 ON
--							(CASE
--								WHEN REPLACE(VM_企業店舗食材.新仕入先開始日,'/','') IS NULL OR  
--			     				REPLACE(VM_企業店舗食材.新仕入先開始日,'/','') > @apstrShiireDate THEN	
--								VM_企業店舗食材.発注単位
--			     				WHEN REPLACE(VM_企業店舗食材.新仕入先開始日,'/','') <= @apstrShiireDate THEN	
--								VM_企業店舗食材.新発注単位 END) = M_発注単位.単位CD
--					WHERE	VM_企業店舗食材.企業CD = @apintKigyoCd
--						AND	VM_企業店舗食材.店舗CD = @apintTenpoCd
--						AND	VM_企業店舗食材.大分類CD BETWEEN @apintDaiFrom AND @apintDaiTo
--						AND	VM_企業店舗食材.企業食材CD <= CASE WHEN @aplngSyoCdTo='' THEN VM_企業店舗食材.企業食材CD ELSE @aplngSyoCdTo END 
--						AND	VM_企業店舗食材.企業食材CD >= @aplngSyoCdFrom
--						AND	(VM_企業店舗食材.企業食材名称 LIKE '%' + @apstrSyoNm + '%' OR VM_企業店舗食材.企業食材名称 IS NULL)
--						AND 
--							(CASE
--								WHEN REPLACE(VM_企業店舗食材.新仕入先開始日,'/','') IS NULL OR  
--								     REPLACE(VM_企業店舗食材.新仕入先開始日,'/','') > @apstrShiireDate THEN REPLACE(VM_企業店舗食材.取扱開始日,'/','')
--			     				WHEN REPLACE(VM_企業店舗食材.新仕入先開始日,'/','') <= @apstrShiireDate THEN REPLACE(VM_企業店舗食材.新取扱開始日,'/','') 
--							END) <= @apstrShiireDate
--						AND
--							(CASE
--								WHEN REPLACE(VM_企業店舗食材.新仕入先開始日,'/','') IS NULL OR  
--								     REPLACE(VM_企業店舗食材.新仕入先開始日,'/','') > @apstrShiireDate THEN REPLACE(VM_企業店舗食材.取扱終了日,'/','')
--			     				WHEN REPLACE(VM_企業店舗食材.新仕入先開始日,'/','') <= @apstrShiireDate THEN REPLACE(VM_企業店舗食材.新取扱終了日,'/','') 
--							END) >= @apstrShiireDate
--						AND
--							(CASE
--								WHEN REPLACE(VM_企業店舗食材.新仕入先開始日,'/','') IS NULL OR  
--								     REPLACE(VM_企業店舗食材.新仕入先開始日,'/','') > @apstrShiireDate THEN VM_企業店舗食材.仕入先CD
--			     				WHEN REPLACE(VM_企業店舗食材.新仕入先開始日,'/','') <= @apstrShiireDate THEN VM_企業店舗食材.新仕入先CD
--							END) = @apintSiireCd) AS  VM_企業店舗食材
--
--	ORDER BY VM_企業店舗食材.企業食材CD 
--
