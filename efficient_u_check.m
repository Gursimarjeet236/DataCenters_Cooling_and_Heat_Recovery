mu_test = 0.1:0.05:2.0;

for k=1:length(mu_test)
    F(k)=separator_residual(mu_test(k),10e6,40+273.15,3.9695e6);
end

plot(mu_test,F)
grid on