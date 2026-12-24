# Run with Rscript m3/checks-2.R. No extra packages or input files.
# Blocks marked BEGIN and END appear in the notes. All data are invented.
# Compare unrounded quantities, then check the displayed rounding.
same <- function(a, b, tol=1e-9) {
  if (!isTRUE(all.equal(as.numeric(a), as.numeric(b), tolerance=tol)))
    stop("Mismatch: ",paste(a,collapse=" "), " vs ",paste(b,collapse=" "))
}
# Independent checks on quantiles by integrating the relevant density.
check_cut <- function(q, density, p, ...) {
  same(integrate(density,q,Inf,...,rel.tol=1e-11)$value,p)
}
# Direct sums, including an independent calculation of sample variance.
stats_check <- function(x) {
  n <- length(x)
  u <- sum(x)/n
  v <- (sum(x*x)-n*u^2)/(n-1)
  mid <- sort(x)[c(floor((n+1)/2),ceiling((n+1)/2))]
  same(c(mean(x),var(x),sd(x),median(x)),c(u,v,sqrt(v),sum(mid)/2))
}
sim_check <- function(x, threshold, h) {
  stats_check(x)
  same(mean(x>=threshold),length(which(x>=threshold))/length(x))
  same(h$counts,tabulate(cut(x,h$breaks,include.lowest=TRUE,labels=FALSE),
                         nbins=length(h$breaks)-1))
  same(sum(h$counts),length(x))
  print(sum(x>=threshold))
}
# confidence-intervals.md, formulas and example 1
# BEGIN
x <- c(32, 33, 28, 31, 34, 29, 30, 32, 33)
se <- 3/sqrt(length(x))
ci <- mean(x) + c(-1, 1)*qnorm(.975)*se
print(round(c(mean(x), se, ci, (mean(x)-29.5)/se, qnorm(.95)), 3))
# END
stats_check(x)
same(c(length(x),sum(x),se),c(9,282,1))
same(ci,qnorm(c(.025,.975),sum(x)/9,1))
same((mean(x)-29.5)/se,(sum(x)-9*29.5)/(3*sqrt(9)))
check_cut(qnorm(.975),dnorm,.025)
check_cut(qnorm(.95),dnorm,.05)
stopifnot(ci[1]<29.5,(mean(x)-29.5)/se>qnorm(.95))
same(1-.95,2*.025)
same(c(1-2*.005,1-.99,.95),c(.99,.01,1-.05))
same(qnorm(.975),-qnorm(.025))
same(round(qnorm(1-c(.10,.05,.04,.02,.01)/2),3),c(1.645,1.960,2.054,2.326,2.576))
# confidence-intervals.md, example 2: t interval and pooled comparison
# BEGIN
x <- c(19, 22, 21, 25, 23, 20, 24, 22)
y <- c(17, 21, 18, 20, 19, 18, 20)
one <- t.test(x, mu = 23.5, conf.level = .99)
two <- t.test(x, y, alternative = "greater", var.equal = TRUE)
print(round(c(mean(x), sd(x), one$conf.int, unname(one$statistic)), 3))
print(round(c(mean(y), var(y), unname(two$statistic), two$p.value), 4))
# END
stats_check(x); stats_check(y)
n <- length(x); m <- length(y); v <- n+m-2
sp <- sqrt(((n-1)*var(x)+(m-1)*var(y))/v)
t0 <- (mean(x)-23.5)*sqrt(n)/sd(x)
same(one$conf.int,mean(x)+c(-1,1)*qt(.995,n-1)*sd(x)/sqrt(n))
same(t0,one$statistic)
same(t.test(x,mu=23.5,alternative="less")$p.value,pt(t0,n-1))
same(two$statistic,(mean(x)-mean(y))/(sp*sqrt(1/n+1/m)))
same(two$p.value,pt(two$statistic,v,lower.tail=FALSE))
same(c(n,m,v),c(8,7,two$parameter))
check_cut(qt(.995,n-1),dt,.005,df=n-1)
check_cut(qt(.95,n-1),dt,.05,df=n-1)
check_cut(qt(.95,v),dt,.05,df=v)
print(c(n,m,v,var(x),qt(.995,n-1),qt(.95,n-1),sp,qt(.95,v)))
# confidence-intervals.md, example 3: one variance and ratio of variances
# BEGIN
x <- c(42, 45, 41, 43, 46, 44, 43, 40, 43)
y <- c(39, 48, 41, 44, 50, 40, 43)
v <- length(x)-1
a <- v*var(x)
bounds <- a/qchisq(c(.995, .005), v)
f <- var.test(x, y, alternative = "less")
print(round(c(var(x), bounds, a/2, qchisq(.95, v)), 3))
print(round(c(var(y), unname(f$statistic), f$p.value), 4))
# END
stats_check(x); stats_check(y)
same(a,sum((x-mean(x))^2))
same(bounds,rev(a/qgamma(c(.005,.995),shape=v/2,scale=2)))
same(a/2,sum((x-mean(x))^2/2))
same(f$statistic,var(x)/var(y))
same(f$parameter,c(v,length(y)-1))
same(f$p.value,pf(var(x)/var(y),8,6))
check_cut(qchisq(.995,v),dchisq,.005,df=v)
check_cut(qchisq(.005,v),dchisq,.995,df=v)
check_cut(qchisq(.95,v),dchisq,.05,df=v)
check_cut(qf(.05,8,6),df,.95,df1=8,df2=6)
print(c(v,a,qchisq(c(.995,.005),v),qf(.05,8,6)))
# confidence-intervals.md, example 4: grouped sample, large-sample tests
# BEGIN
x <- rep(c(12, 14, 16, 18, 20), c(4, 12, 20, 10, 4))
n <- length(x)
ci <- mean(x) + c(-1, 1)*qnorm(.975)*sd(x)/sqrt(n)
z <- (14.4-mean(x))/sqrt(16/45 + var(x)/n)
print(round(c(n, mean(x), var(x), ci, 16/var(x),
              qf(c(.025, .975), 44, n-1), z), 3))
# END
stats_check(x)
values <- seq(12,20,2); freq <- c(4,12,20,10,4)
xb <- weighted.mean(values,freq)
s2 <- sum(freq*(values-xb)^2)/(sum(freq)-1)
same(c(n,mean(x),var(x)),c(sum(freq),xb,s2))
same(ci,qnorm(c(.025,.975),xb,sqrt(s2/n)))
same(z,(14.4-xb)*sqrt(n*45/(16*n+45*s2)))
same(16/var(x),1/(s2/16))
same(qf(c(.025,.975),44,n-1),1/qf(c(.975,.025),n-1,44))
print(c(sum(x),sum((x-xb)^2),45-1,n-1))
# confidence-intervals.md, example 5: proportion, test, sample sizes
# BEGIN
p <- 54/225
ci <- p + c(-1, 1)*qnorm(.975)*sqrt(p*(1-p)/225)
z <- (p-.19)/sqrt(.19*.81/225)
need <- qnorm(.975)^2*c(p*(1-p), .25)/.03^2
print(round(c(p, ci, z, qnorm(.99), need), 4))
print(ceiling(need))
# END
same(p,mean(rep(c(1,0),c(54,171))))
same(ci,qnorm(c(.025,.975),p,sqrt(54*171/225^3)))
same(z,(54-225*.19)/sqrt(225*.19*.81))
same(z^2,prop.test(54,225,p=.19,correct=FALSE)$statistic)
check_cut(qnorm(.99),dnorm,.01)
same(c(.06/2,225-54,1-.19,1-p),c(.03,171,.81,.76))
same(.5*(1-.5),.25)
for (i in 1:2) {
  width <- function(n) 2*qnorm(.975)*sqrt(c(.24*.76,.25)[i]/n)
  stopifnot(width(ceiling(need[i]))<=.06,width(ceiling(need[i])-1)>.06)
}
# confidence-intervals.md, practical in R: geometric trials
# BEGIN
set.seed(624)
g <- rgeom(180, prob = .2) + 1
print(summary(g))
hist(g, breaks = seq(.5, max(g)+.5, 1))
fit <- t.test(g, mu = 6)
print(round(c(fit$conf.int, fit$p.value), 4))
# END
stats_check(g)
same(180-1,179)
same(1/.2,sum((1:500)*dgeom(0:499,.2)))
same(fit$conf.int,mean(g)+c(-1,1)*qt(.975,179)*sd(g)/sqrt(180))
same(fit$p.value,2*pt(-abs(mean(g)-6)*sqrt(180)/sd(g),179))
same(summary(g)[c(1,2,3,5,6)],quantile(g,c(0,.25,.5,.75,1)))
# confidence-intervals.md, Check yourself: reverse interval and NB
same(c((14+18)/2,2*16-14,16-14),c(16,18,2))
same(2*sqrt(81)/qnorm(.975),uniroot(function(s) qnorm(.975)*s/9-2,
                                    c(0,50))$root)
print(2*sqrt(81)/qnorm(.975))
x <- rep(2:6,c(15,14,11,6,4))
stats_check(x)
p <- 2/mean(x)
same(p,optimize(function(p) -sum(dnbinom(x-2,2,p,log=TRUE)),
                c(.001,.999),tol=1e-12)$minimum,1e-6)
same(length(x),50)
same(2*length(x)/sum(x),p)
print(c(sum(x),mean(x),p))

same(c(sum(x),mean(x),2*length(x)),c(170,3.4,100))
same(mean(x)+c(-1,1)*qnorm(.975)*sd(x)/sqrt(50),
     qnorm(c(.025,.975),3.4,sqrt(var(x)/50)))
same((mean(x)-3.8)*sqrt(50)/sd(x),t.test(x,mu=3.8)$statistic)
print(c(sd(x),mean(x)+c(-1,1)*qnorm(.975)*sd(x)/sqrt(50),
        (mean(x)-3.8)*sqrt(50)/sd(x)))
# regression.md, example 1: predict X given Y
# BEGIN
b1 <- .625*8/5
b0 <- 48-b1*30
print(c(b1, b0, b0+b1*37))
# END
same(c(b1,b0+b1*37),c(.625*8*5/5^2,48+.625*8*((37-30)/5)))
same(b0+30*b1,48)
# Construct a sample with exactly these summaries and refit by least squares.
u <- as.numeric(scale(1:5)); w <- as.numeric(scale((1:5-3)^2))
y <- 30+5*u; x <- 48+8*(.625*u+sqrt(1-.625^2)*w)
same(c(mean(x),mean(y),sd(x),sd(y),cor(x,y)),c(48,30,8,5,.625))
same(coef(lm(x~y)),c(b0,b1))
same(predict(lm(x~y),data.frame(y=37)),b0+37*b1)

# regression.md, example 2: paired measurements and residuals
# BEGIN
x <- c(2, 4, 6, 8, 10, 12)
y <- c(33, 28, 29, 23, 20, 17)
fit <- lm(y ~ x)
plot(x, y)
abline(fit)
print(round(c(cor(x,y), unname(coef(fit)),
              unname(predict(fit, data.frame(x = 9))),
              unname(resid(fit)[3])), 4))
# END
stats_check(x); stats_check(y)
xx <- sum((x-mean(x))^2); yy <- sum((y-mean(y))^2)
xy <- sum((x-mean(x))*(y-mean(y)))
same(c(xx,yy,xy),c(sum(x*x)-sum(x)^2/6,sum(y*y)-sum(y)^2/6,
                   sum(x*y)-sum(x)*sum(y)/6))
b <- xy/xx; a <- mean(y)-b*mean(x)
same(c(x[1]-mean(x),y[1]-mean(y),(x[1]-mean(x))*(y[1]-mean(y))),
     c(-5,8,-40))
same(b,-11/7)
same(cor(x,y),xy/sqrt(xx*yy))
same(c(a,b),coef(fit))
same(predict(fit,data.frame(x=9)),a+b*9)
same(resid(fit),y-a-b*x)
same(c(sum(resid(fit)),sum(x*resid(fit))),c(0,0))
print(c(mean(x),mean(y),xx,yy,xy,a+b*6))
# regression.md, example 3: joint probabilities
# BEGIN
p <- rbind(c(.16, .24, .10), c(.04, .21, .25))
ex <- sum((0:2)*colSums(p))
ey <- sum((0:1)*rowSums(p))
dx <- sum((0:2)^2*colSums(p))-ex^2
dy <- ey*(1-ey)
exy <- sum(p*outer(0:1, 0:2))
cv <- exy-ex*ey
print(round(c(ex, ey, dx, dy, exy, cv, cv/sqrt(dx*dy)), 4))
# END
same(sum(p),1)
i <- rep(1:6,round(100*p))
x <- rep(0:2,each=2)[i]; y <- rep(0:1,3)[i]
same(c(ex,ey,dx,dy,exy,cv,cv/sqrt(dx*dy)),
     c(mean(x),mean(y),mean((x-ex)^2),mean((y-ey)^2),mean(x*y),
       mean((x-ex)*(y-ey)),cor(x,y)))
same(colSums(p),c(.2,.45,.35))
same(rowSums(p),c(.5,.5))
print(sum((0:2)^2*colSums(p)))
# regression.md, example 4: overlapping counts and a complementary count
# BEGIN
bits <- expand.grid(a = 0:1, b = 0:1, c = 0:1, d = 0:1)
x <- bits$a + bits$b
y <- rowSums(bits)
print(table(y, x))
print(round(c(cor(x,y), cor(x,4-y)), 4))
# END
joint <- outer(0:4,0:2,function(y,x) dbinom(x,2,.5)*dbinom(y-x,2,.5))
same(joint,table(y,x)/16)
same(colSums(joint),dbinom(0:2,2,.5))
same(colSums(joint),c(1/4,1/2,1/4))
same(c(nrow(bits),sum(joint)),c(2^4,1))
same(c(mean(x),mean(y),mean((x-1)^2),mean((y-2)^2),
       mean(x*y)-mean(x)*mean(y)),c(1,2,.5,1,.5))
same(c(cor(x,y),cor(x,4-y)),c(1,-1)*sqrt(2/4))
same(table(4-y,x),joint[5:1,]*16)
same(joint[4,2],.5*.25)
same(joint[4,2],2/16)
same(cor(x,bits$a+bits$b+bits$c),sqrt(2/3))
same(cor(x,3-bits$a-bits$b-bits$c),-sqrt(2/3))
# regression.md, Check yourself
same(c(cor(x,8-3*x),cor(x,3*x+8)),c(-1,1))
same(cor(x,10*y),cor(x,y))
same(coef(lm(I(10*y)~x))[2],10*coef(lm(y~x))[2])

# working-with-r.md, example 1: sampling designs
# BEGIN
set.seed(341)
ids <- 21:32
print(sample(ids, 5, replace = FALSE))
print(sample(ids, 5, replace = TRUE))
# END
set.seed(341)
pool <- ids
draw <- numeric(5)
for(j in 1:5) {
  k <- sample.int(length(pool),1)
  draw[j] <- pool[k]
  pool[k] <- pool[length(pool)]
  pool <- pool[-length(pool)]
}
again <- ids[sample.int(length(ids),5,replace=TRUE)]
set.seed(341)
same(draw,sample(ids,5,replace=FALSE))
same(again,sample(ids,5,replace=TRUE))
same(length(unique(draw)),5)
same(length(ids),12)
# working-with-r.md, example 1: balls with unequal chances
# BEGIN
set.seed(206)
b <- sample(1:3, 100, replace = TRUE, prob = c(.2, .5, .3))
print(table(b))
print(mean(b == 2))
hist(b, breaks = seq(.5, 3.5, 1))
# END
same(sum(c(.2,.5,.3)),1)
same(mean(b==2),table(b)[["2"]]/length(b))
# working-with-r.md, example 2: course quartiles and fences
# BEGIN
x <- c(14, 11, 16, 10, 27, 13, 11, 18, 12, 15, 13, 12)
q <- unname(quantile(x, c(.25,.5,.75), type = 2))
fence <- q[c(1,3)] + c(-1,1)*1.5*IQR(x, type = 2)
print(sort(x))
print(c(sum(x), sum(x^2)))
print(table(x))
print(round(c(mean(x), median(x), sd(x), q, fence), 3))
print(x[x < fence[1] | x > fence[2]])
boxplot(x)
# END
stats_check(x)
s <- sort(x)
same(q,(s[c(3,6,9)]+s[c(4,7,10)])/2)
same(length(x)*c(.25,.5,.75),c(3,6,9))
same(IQR(x,type=2),q[3]-q[1])
same(fence,c(q[1]-1.5*(q[3]-q[1]),q[3]+1.5*(q[3]-q[1])))
same(boxplot.stats(x)$out,x[x<fence[1] | x>fence[2]])
print(c(sum(x),sum((x-mean(x))^2),var(x),diff(range(x)),IQR(x,type=2)))
same(quantile(x,c(.25,.75)),c(.25*s[3]+.75*s[4],.75*s[9]+.25*s[10]))
same(sum(x),172)
same(sum(x^2),2698)
same((sum(x^2)-sum(x)^2/12)/11,var(x))
same(names(which(table(x)==max(table(x)))),c(11,12,13))
same(max(x)-min(x),17)
same(length(x)-1,11)
print(quantile(x,c(.25,.75)))
# working-with-r.md, example 3: hypergeometric count
# BEGIN
set.seed(403)
x <- rhyper(850, m = 18, n = 54, k = 13)
h <- hist(x, breaks = seq(-.5, max(x)+.5, by = 1), col = "skyblue")
print(h$counts)
print(round(c(mean(x >= 5), 1-phyper(4, 18, 54, 13),
              mean(x), sd(x), median(x)), 4))
# END
sim_check(x,5,h)
same(72-18,54)
same(1-phyper(4,18,54,13),sum(choose(18,5:13)*choose(54,13-5:13))/choose(72,13))
same(mean(x>=5),sum(h$counts[6:length(h$counts)])/850)
same(13*18/72,sum((0:13)*dhyper(0:13,18,54,13)))
print(13*18/72)
# working-with-r.md, example 4: exponential gap
# BEGIN
set.seed(917)
x <- rexp(1200, rate = 1/8)
h <- hist(x, breaks = 20, col = "skyblue")
print(round(c(mean(x >= 11), 1-pexp(11, rate = 1/8),
              mean(x), sd(x), median(x)), 4))
# END
sim_check(x,11,h)
same(1-pexp(11,rate=1/8),exp(-11/8))
same(1/8,.125)
same(8*log(2),qexp(.5,1/8))
same(integrate(function(t) t*dexp(t,1/8),0,Inf,rel.tol=1e-10)$value,8)
same(integrate(function(t) (t-8)^2*dexp(t,1/8),0,Inf,rel.tol=1e-10)$value,8^2)
print(8*log(2))
# working-with-r.md, Check yourself
same(18/72,.25)
same(1-phyper(3,18,54,13),sum(dhyper(4:13,18,54,13)))
same(quantile(1:9,.75,type=2),ceiling(9*.75))
same(9*.75,6.75)
cat("All checks passed.\n")
