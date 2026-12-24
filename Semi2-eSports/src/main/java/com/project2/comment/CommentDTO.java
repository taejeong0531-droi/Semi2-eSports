package com.project2.comment;

import java.sql.*;

public class CommentDTO {

	private int commentIdx;
    private int boardIdx;
    private int memberIdx;
    private String content;
    private Date regDate;
    private String writerName;

	public CommentDTO() {

	}

	

	public CommentDTO(int commentIdx, int boardIdx, int memberIdx, String content, Date regDate) {
		super();
		this.commentIdx = commentIdx;
		this.boardIdx = boardIdx;
		this.memberIdx = memberIdx;
		this.content = content;
		this.regDate = regDate;
	}



	public int getCommentIdx() {
		return commentIdx;
	}



	public void setCommentIdx(int commentIdx) {
		this.commentIdx = commentIdx;
	}



	public int getBoardIdx() {
		return boardIdx;
	}



	public void setBoardIdx(int boardIdx) {
		this.boardIdx = boardIdx;
	}



	public int getMemberIdx() {
		return memberIdx;
	}



	public void setMemberIdx(int memberIdx) {
		this.memberIdx = memberIdx;
	}



	public String getContent() {
		return content;
	}



	public void setContent(String content) {
		this.content = content;
	}



	public Date getRegDate() {
		return regDate;
	}



	public void setRegDate(Date regDate) {
		this.regDate = regDate;
	}


	public String getWriterName() {
	    return writerName;
	}

	public void setWriterName(String writerName) {
	    this.writerName = writerName;
	}
	
}