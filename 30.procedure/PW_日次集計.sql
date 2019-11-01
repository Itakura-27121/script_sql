SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO

DROP  PROCEDURE PW_日次集計
GO

--CREATE  PROCEDURE PW_日次集計
--			@retmsg varchar(8000) output
--AS
/*
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
■	関数名		:	PW_日次集計
■	版数			:	5.2.9
■	機能概要	:	日次集計を行う
■	引数			:
■	戻り値		:@retmsg(IN)	エラーメッセージ
■	備考			:
■	更新履歴	: 2001/04/12 	新規作成 by 山口
■						: 2001/05/16 	店舗仕入実績金額追加 by 藤田
■						: 2001/05/21 	仕入日次実績用・仕入月次実績用カーソル定義に
■								「伝票区分=1の時はマイナス処理」を追加 	by 田中
■						: 2001/05/21 	仕入月次実績用カーソル定義に
■								「締日を過ぎた場合は翌月集計」を追加	by 田中
■						: 2001/08/17 	売上・ﾁｹｯﾄ売上・時間売上・ﾒﾆｭｰ・売上予算・客層集計を追加 by 大谷
■						: 2001/09/06 	実働時間集計を追加 by 山村
■						: 2002/01/10 	外部結合による金額の不具合修正　By J.Y
■						: 2002/04/25 	Rev 1.1.1	仕入実績の分解。及びエラーの出力変更 By J.Yamaguchi
■						: 2003/01/16 	Rev 1.2.1	売上支払明細の月次集計追加 By Fujita
■						: 2003/06/09 	Rev 3.6.9	時間別ﾒﾆｭｰの月次集計追加 By 山村
■						: 2004/12/02 	Rev 4.12.2	仕入実績の分離(ｺﾒﾝﾄｱｳﾄ) By 山村
■						: 2005/02/09 	Rev 5.2.9	値引明細の集計追加 By 山村
■						: 2006/03/24 	Rev 6.3.24	廃止 By 山村
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
*/

--SET NoCount ON
--
--/*------------------*/
--/*		定		義			*/
--/*------------------*/
--DECLARE @agstrQuery		varchar(1000)			--SQL文字列
--
--DECLARE @numKigyoCd		numeric(8,0)			--企業CD
--DECLARE @numTenpoCd		numeric(4,0)			--店舗CD
--DECLARE @numBumonCd		numeric(4,0)			--部門CD
--DECLARE @varSiirebi			varchar(10)			--仕入日
--DECLARE @numSiireCd		numeric(8,0)			--仕入先CD
--DECLARE @varSyokuCd		varchar(13)			--企業食材CD
--DECLARE @monSiireSu		money				--仕入数量
--DECLARE @numSiireKin		numeric(11,0)			--仕入金額
--DECLARE @numSiireKint		numeric(11,0)			--店舗仕入金額
--DECLARE @monSaiteiTnk		money				--最低単価
--DECLARE @monSaikoTnk		money				--最高単価
--
--DECLARE @monCount		money				--レコード件数
--DECLARE @monSaiteiTnk2		money				--レコード件数
--DECLARE @monSaikoTnk2		money				--レコード件数
--
--DECLARE @varZenkaiTime		varchar(19)			--前回更新日時
--DECLARE @varKonkaiTime		varchar(19)			--今回集計日時
--
--DECLARE @ret		int
--DECLARE @msg		varchar(8000)
--
----今回集計日時
--	set @varKonkaiTime = REPLACE(CONVERT(varchar,GETDATE(),120),'-','/')
----前回更新日時取得
--	SELECT @varZenkaiTime = 前回集計日時
--	FROM M_ｺﾝﾄﾛｰﾙ
--	WHERE ID = 1
--
--	--仕入実績集計
----	execute @ret = PW_仕入実績集計 @varZenkaiTime,@varKonkaiTime,@msg output
----	if @ret <> 0 GOTO Error_RollBack
--
--	--売上集計（2001/08/17 追加 Otani ）
--	execute @ret = PW_売上集計 @varZenkaiTime,@varKonkaiTime,@msg output
--	if @ret <> 0 GOTO Error_RollBack
--
--	--売上支払明細集計（2003/01/16 追加 Fujita ）
--	execute @ret = PW_売上支払明細集計 @varZenkaiTime,@varKonkaiTime,@msg output
--	if @ret <> 0 GOTO Error_RollBack
--
--	--値引細集計（2005/02/09 追加 Yamamura ）
--	execute @ret = PW_値引明細集計 @varZenkaiTime,@varKonkaiTime,@msg output
--	if @ret <> 0 GOTO Error_RollBack
--
--	--ﾁｹｯﾄ売上集計/08/17 追加 Otani ）
--	execute @ret = PW_ﾁｹｯﾄ売上集計 @varZenkaiTime,@varKonkaiTime,@msg output
--	if @ret <> 0 GOTO Error_RollBack
--
--	--時間売上集計（2001/08/17 追加 Otani ）
--	execute @ret = PW_時間売上集計 @varZenkaiTime,@varKonkaiTime,@msg output
--	if @ret <> 0 GOTO Error_RollBack
--
--	--ﾒﾆｭｰ集計（2001/08/17 追加 Otani ）
--	execute @ret = PW_ﾒﾆｭｰ集計 @varZenkaiTime,@varKonkaiTime,@msg output
--	if @ret <> 0 GOTO Error_RollBack
--
--	--売上予算集計（2001/08/17 追加 Otani ）
----	execute @ret = PW_売上予算集計 @varZenkaiTime
----	if @ret <> 0 GOTO Error_RollBack
--
--	--客層集計（2001/08/17 追加 Otani ）
--	execute @ret = PW_客層集計 @varZenkaiTime,@varKonkaiTime,@msg output
--	if @ret <> 0 GOTO Error_RollBack
--
--	--時間別ﾒﾆｭｰ集計（2003/06/09 追加 Yamamura ）
--	execute @ret = PW_時間別ﾒﾆｭｰ集計 @varZenkaiTime,@varKonkaiTime,@msg output
--	if @ret <> 0 GOTO Error_RollBack
--
--	--実働時間集計（2001/09/06 追加 Yamamura ）
--	execute @ret = PW_実働時間集計 @varZenkaiTime,@varKonkaiTime,@msg output
--	if @ret <> 0 GOTO Error_RollBack
--
--	--人件費集計（2002/04/30 追加 Nakamoto ）
--	execute @ret = PW_時間別人件費集計 @varZenkaiTime,@varKonkaiTime,@msg output
--	if @ret <> 0 GOTO Error_RollBack
--
--	UPDATE M_ｺﾝﾄﾛｰﾙ SET
--		前回集計日時 = @varKonkaiTime
--	WHERE ID = 1
--	
--	set @retmsg = '正常終了'
--
--RETURN 0
--
--/* エラー時処理 */
--Error_RollBack:
--	set @retmsg = @msg
--	RETURN 1
--GO
--
--SET QUOTED_IDENTIFIER OFF 
--GO
--
--SET ANSI_NULLS ON 
--GO
--
